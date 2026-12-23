/*
 * SPDX-FileCopyrightText: 2026 The SCOURGE Project contributors
 * SPDX-License-Identifier: AGPL-3.0-only
 */
/*
 * battery_daemon — battery preconditioning control for Ioniq 5 Gen5W (260128)
 *
 * The head unit's can0 is I-CAN.  The daemon reads the I-CAN frames it can
 * actually see and sends M-CAN commands through the micom D-Bus service.
 *
 * I-CAN (can0):
 *   0x2FC  RX  SoC byte7/2, battery min temp in byte 2 (signed)
 *   0x326  RX  charge connector, (byte3 >> 2) & 3 != 0 or (byte4 & 3) != 0
 *   0x25D  RX  BMS_04: EV_BatteryConditioning in (data[5] >> 6) & 3
 *   0x036  RX  VCU gear (raw frame kept; byte offset differs between factory
 *              binaries — AppHomeScreen reads data[3]&3, TmsRemoteApp data[4]&0xF)
 *
 * M-CAN (via com.lge.car.micom /Can SetCANMicomRecv), sequence fully mimics
 * the WiCAN "i-precondition" firmware (L1Z3/wicant-i-precondition):
 *   0x0C7  TX  BMU control start/stop burst (3+3 frames, 40 ms apart)
 *   0x4ED  TX  nav-precondition status override while requested (5 Hz)
 *   0x4E8  TX  optional cluster distance/flag countdown display
 *   0x4CC  TX  cluster icon request, data[0] = 0x02
 *   0x4A2  TX  charge door open (factory TmsRemoteApp frames: all-FF, then DF)
 *   0x4A2  TX  charge door close (factory TmsRemoteApp frames: all-FF, then EF)
 *
 * M-CAN status frames (0x036 gear, 0x038 READY, 0x152 temperature, 0x2AD
 * precondition state, 0x25D battery conditioning, 0x2AE utility, 0x326
 * charge connector, 0x3AA charge door) are not reliably broadcast on can0.
 * The daemon polls cached copies with AskCANMMCANMicomReq so its state ages
 * are bounded; the QML still reads READY/gear from AppPHEVModel /
 * AppNModeModel.  It decodes the frames when they appear.
 *
 * Logging: daemon.log/status.json live in /rw_data/battery.  The live console
 * reads GET /logs, and --dump-logs / POST /logs/dump writes a timestamped
 * battery_logs_<UTC>/ bundle to the USB stick (manual + error-triggered, with
 * a persisted 10-minute error-dump limit).
 *
 * This is research tooling for a rooted head unit.  It does not flash
 * firmware and does not touch the updater or bootloader.
 */

#define _GNU_SOURCE
#include <arpa/inet.h>
#include <ctype.h>
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <linux/can.h>
#include <linux/can/raw.h>
#include <math.h>
#include <net/if.h>
#include <poll.h>
#include <signal.h>
#include <stdarg.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <sys/xattr.h>
#include <time.h>
#include <unistd.h>

#include "battery_stats.h"

#define BATTERY_DAEMON_VERSION "2026-12-20.6"

#define IFACE_DEFAULT "can0"
#define HTTP_PORT 8088
#define STATUS_PATH "/rw_data/battery/status.json"

#define ID_BMU 0x0C7
#define ID_NAV 0x4ED            /* nav preconditioning status override */
#define ID_CLUSTER 0x4E8        /* cluster distance/flag display */
#define ID_CLUSTER_ICON 0x4CC   /* cluster icon request, data[0] = 0x02 */
#define ID_BATT_COND 0x25D
#define ID_SOC 0x2FC
#define ID_PRECOND 0x2AD
#define ID_POWER 0x038
#define ID_UTIL 0x2AE
#define ID_GEAR 0x036
#define ID_CHARGE 0x326
#define ID_CHARGEDOOR 0x3AA
#define ID_CHARGE_POWER 0x30E
/* v39 journal de bord (decodes valides SCOURGE doc 35, Ioniq 5 Gen5W_L) :
 *   vitesse I-CAN 0x1AB can0 10 Hz, traction 0x253 ~5 Hz, T° ext 0x226 */
#define ID_SPEED 0x1AB
#define ID_DRIVE_PWR 0x253
#define ID_OUT_TEMP 0x226

/* WiCAN cluster display encoding for 0x4E8:
 *   data[0] = (distance_tenths & 0xF) << 4 | (unit & 0xF)
 *   data[4] = distance_int & 0xFF
 *   data[5] = (distance_int >> 8) & 0xFF
 *   data[6] = flag & 0xF
 * units: 0 m, 1 km, 2 mi, 3 ft, 4 yd; flags: 0 destination, 1..4 blue, F none */
#define DIST_UNIT_M 0x0
#define DIST_UNIT_KM 0x1
#define DIST_UNIT_MI 0x2
#define DIST_UNIT_FT 0x3
#define DIST_UNIT_YD 0x4
#define FLAG_DESTINATION 0x0
#define FLAG_BLUE_1 0x1
#define FLAG_BLUE_4 0x4
#define FLAG_NONE 0xF

#define DOOR_ID_OPEN 0x4A2
#define DOOR_STATE_UNKNOWN 0
#define DOOR_STATE_OPEN 1
#define DOOR_STATE_CLOSED 2
#define DOOR_SIGNAL_STALE_MS 2000
#define DOOR_CMD_TIMEOUT_MS 2000
#define DOOR_CMD_ATTEMPTS 2
#define DOOR_CMD_COOLDOWN_MS 500
#define DOOR_DBUS_TIMEOUT_MS 1500

#define SOC_CUTOFF_PCT 20
#define TEMP_CUTOFF_C 21
#define START_PHASE1 3
#define START_PHASE2 3
#define STOP_PHASE1 3
#define STOP_PHASE2 3
#define MODE_ENABLE_PHASE1 3
#define MODE_ENABLE_PHASE2 3
#define BURST_TICKS (START_PHASE1 + START_PHASE2)
#define MODE_ENABLE_TICKS (MODE_ENABLE_PHASE1 + MODE_ENABLE_PHASE2)
#define BURST_INTERVAL_MS 40          /* WiCAN: one frame per 40 ms tick */
#define MODE_CONFIRM_TIMEOUT_MS 2000  /* WiCAN conditioning-mode fallback */
#define MODE_SETTLE_MS 3000           /* WiCAN post-enable settle */
#define NAV_INTERVAL_MS 200           /* WiCAN 0x4ED injection period */
#define CACHE_POLL_INTERVAL_MS 300    /* micom cached-frame refresh period */
#define CACHE_CHILD_TIMEOUT_MS 2000   /* kill a hung cached-frame child */
#define START_RETRY_MS 70000          /* wait the full countdown before retrying */
#define STARTED_TIMEOUT_MS 70000      /* WiCAN started timeout (Ioniq 5) */
#define STOP_RETRY_MS 10000
#define MAX_RETRIES 4
#define DISPLAY_INTERVAL_MS 100       /* cluster display injection period */
#define VEHICLE_IDLE_DEBOUNCE_MS 2000
#define TEMP_STALE_MS 15000
#define SOC_STALE_MS 15000

typedef enum {
    ST_IDLE = 0,
    ST_ENABLING,
    ST_STARTING,
    ST_PREPARING,
    ST_ACTIVE,
    ST_STOPPING,
    ST_TIMEOUT
} state_t;

typedef enum {
    BURST_NONE = 0,
    BURST_MODE_ENABLE,
    BURST_START,
    BURST_STOP
} burst_t;

static volatile sig_atomic_t g_stop = 0;
static int g_can_fd = -1;
static const char *g_iface = IFACE_DEFAULT;

static state_t g_state = ST_IDLE;
static burst_t g_burst = BURST_NONE;
static int g_burst_tick = 0;
static int64_t g_burst_next_ms = 0;
static int64_t g_attempt_ms = 0;
static int g_retries = 0;
static int64_t g_last_rx_precond_ms = 0;
static int64_t g_last_idle_ms = 0;
static int64_t g_timeout_idle_ms = 0;
static bool g_timeout_origin = false;

static int g_precond_raw = 0;
static bool g_precond_known = false;
static int g_batt_cond = 0;          /* EV_BatteryConditioning, 0x25D */
static bool g_batt_cond_known = false;
static int64_t g_batt_cond_ms = 0;
static uint8_t g_gear_frame[8];
static bool g_gear_frame_valid = false;
static int g_batt_min_c = 0;
static bool g_batt_valid = false;
static int64_t g_batt_ms = 0;
static const char *g_temp_source = "none";
/* 0x2FC carries the min cell temperature in byte 2 on Gen3High and in
 * byte 4 on Gen2.  The daemon defaults to byte 2 (factory Gen3High) and can
 * be switched with --temp-byte 4.  A transient 0 in the selected byte is
 * held at the last non-zero value for --temp-hold-ms. */
static int g_temp_b2 = 0;
static int g_temp_b4 = 0;
static int g_temp_byte = 2;
static int g_temp_hold = 0;
static bool g_temp_hold_valid = false;
static int64_t g_temp_hold_ms = 0;
static int64_t g_temp_hold_opt_ms = 60000;
static uint8_t g_soc_frame[8];
static bool g_soc_frame_valid = false;
static int g_soc_raw = 0;
static bool g_soc_valid = false;
static int64_t g_soc_ms = 0;
static bool g_ready = false;
static bool g_utility = false;
static bool g_factory_nav = false;
static int64_t g_factory_nav_ms = 0;

/* Manual "Show preheat countdown" toggle: idle-only standalone test. */
static bool g_dash_override = false;
static int64_t g_display_next_ms = 0;

/* WiCAN MITM-equivalent: 0x4ED is the head unit's nav-preconditioning
 * status.  While a preheat request is active we inject the override frame
 * with data[5..7] = 10 A0 00, because the head unit's own frame says "no
 * nav preconditioning" and the BMS refuses the 0x0C7 start otherwise. */
static bool g_nav_override = false;
static int64_t g_nav_next_ms = 0;

/* Conditioning-mode enable/settle.  The car reports 0x25D = 1 when the
 * latched mode is off; a start command sent in that state is refused. */
static int64_t g_mode_wait_ms = 0;
static int64_t g_mode_confirmed_ms = 0;

/* One cached-frame request at a time: the micom replays the requested
 * frame onto the virtual CAN interface, and the normal RX path consumes it. */
static pid_t g_cache_pid = -1;
static int64_t g_cache_next_ms = 0;
static int64_t g_cache_started_ms = 0;
static unsigned g_cache_idx = 0;

/* Children we deliberately killed (a timed-out cache probe or the session
 * monitor) must never be counted as a failed micom send when reaped. */
#define IGNORE_PID_SLOTS 8
static pid_t g_ignore_pids[IGNORE_PID_SLOTS];
static int g_ignore_pid_n;

static void ignore_child_pid(pid_t pid)
{
    if (pid <= 0) return;
    if (g_ignore_pid_n >= IGNORE_PID_SLOTS) {
        memmove(&g_ignore_pids[0], &g_ignore_pids[1],
                sizeof(g_ignore_pids[0]) * (IGNORE_PID_SLOTS - 1));
        g_ignore_pid_n = IGNORE_PID_SLOTS - 1;
    }
    g_ignore_pids[g_ignore_pid_n++] = pid;
}

static bool take_ignored_pid(pid_t pid)
{
    for (int i = 0; i < g_ignore_pid_n; i++) {
        if (g_ignore_pids[i] != pid) continue;
        memmove(&g_ignore_pids[i], &g_ignore_pids[i + 1],
                sizeof(g_ignore_pids[0]) * (g_ignore_pid_n - i - 1));
        g_ignore_pid_n--;
        return true;
    }
    return false;
}

/* Cleanup stop: start retries exhausted -> one stop burst, no stop retries
 * (the WiCAN "retries exhausted in once mode" path). */
static bool g_stop_cleanup = false;

/* Cluster display state (WiCAN mimicry). */
static uint8_t g_display_last[8];   /* our last 0x4E8 payload */

/* Test seams for the retry/timeout pacing (bench tests only). */
static int64_t g_started_timeout_ms = STARTED_TIMEOUT_MS;
static int64_t g_start_retry_ms = START_RETRY_MS;
static int64_t g_stop_retry_ms = STOP_RETRY_MS;

/* micom send health: every dbus-send child is reaped; non-zero exits are
 * logged and counted so the UI can tell a failed send from a sent frame. */
static volatile int g_send_oks = 0;
static volatile int g_send_fails = 0;
static char g_last_send_cmd[20] = "";
static volatile int g_last_send_status = -1;

/* Charge door state (0x036 park, 0x326 cable, 0x3AA door). */
static int g_gear = -1;
static bool g_park = false;
static bool g_park_known = false;
static int64_t g_gear_ms = 0;
static bool g_cable = false;
static bool g_cable_known = false;
static bool g_charging = false;
static int64_t g_cable_ms = 0;
static bool g_charge_kw_valid = false;
static double g_charge_kw = 0.0;
static int64_t g_charge_kw_ms = 0;
static bool g_env_ambient_valid = false;
static double g_env_ambient_c = 0.0;
static bool g_env_heat_valid = false;
static double g_env_heat_w = 0.0;
static int64_t g_env_ms = 0;
/* v39 journal de bord : vitesse, puissance de traction (moteur, signee :
 * + = motorisation / - = regen) et T° exterieure lues directement sur le
 * bus — independantes de la page (session route loggee UI fermee). */
static double g_speed_kph = 0.0;
static bool g_speed_valid = false;
static int64_t g_speed_ms = 0;
static double g_drive_kw = 0.0;
static bool g_drive_kw_valid = false;
static int64_t g_drive_kw_ms = 0;
static double g_out_temp_c = 0.0;
static bool g_out_temp_valid = false;
static int64_t g_out_temp_ms = 0;
static int g_stats_fd = -1;
static const char *g_stats_iface = "can1";
static const char *g_stats_dir = "/rw_data/battery/stats";
static const char *g_curve_dir = "/log_data/scourge/battery";
static int g_door_state = DOOR_STATE_UNKNOWN;
static bool g_door_known = false;
static int g_door_warn = 0;
static int g_door_opt = 0;
static int64_t g_door_ms = 0;
static bool g_door_assumed = false;
static int64_t g_door_assumed_ms = 0;
static bool g_door_busy = false;
static int g_door_target = DOOR_STATE_UNKNOWN;
static int g_door_attempts = 0;
static int64_t g_door_deadline_ms = 0;
static int64_t g_door_last_ms = 0;
static char g_door_msg[64] = "unknown";
/* The micom only accepts CAN-send calls from a small set of process names
 * (see docs/MICOM_WHITELIST.md).  The installer ships this helper as
 * "CANService"; it stays alive briefly so the micom's /proc/<pid>/exe check
 * can resolve it. */
static const char *g_micom_send =
    "/app/share/scourge/packages/battery/bin/micom-send";
static const char *g_micom_bin =
    "/app/share/scourge/packages/battery/bin/CANService";
static char g_micom_name[64] = "CANService";
/* The charge-door feedback tracks the exit status of its OWN micom helper
 * child.  A single shared status would be clobbered by the burst and dash
 * sends (the dash forks a child every 500 ms), masking a failed door
 * command as a success. */
static pid_t g_door_send_pid = -1;
static volatile int g_door_dbus_status = -1;
/* Every child forked for a charge-door sequence, so a failed arm or command
 * frame is attributed to the right CAN ID instead of whichever send happened
 * last. */
#define DOOR_PID_SLOTS 8
static pid_t g_door_pids[DOOR_PID_SLOTS];
static uint16_t g_door_pid_cmd[DOOR_PID_SLOTS];
static int g_door_pid_n = 0;
static char g_last_tx[64] = "";
static bool g_sniff = false;
static int g_sniff_seconds = 10;

/* ---------------- session-bus Home/Star monitor ----------------
 *
 * The steering-wheel Home/Star key never reaches QML as a key event.  The
 * app manager delivers it over the session bus (address written by
 * Dbuslaunch.sh to /tmp/session_appmgr):
 *
 *   - Home request: method call NotifyRequestHomeScreen on
 *     com.lge.hkmc.avn.appfunc.appInterface, destination AppHomeScreen.
 *   - Star/custom key: signal custom_key_value(int) on
 *     com.lge.avn.appmanager.info.
 *
 * The daemon tails dbus-monitor for those two members and bumps home_seq so
 * the QML overlay can close itself.  If the bus or the monitor is missing it
 * retries every 5 s and reports home_monitor=false. */

static const char *g_session_bus_file = "/tmp/session_appmgr";
static const char *g_dbus_monitor = "/usr/bin/dbus-monitor";
static pid_t g_mon_pid = -1;
static int g_mon_fd = -1;
static int64_t g_mon_retry_ms = 0;
static int g_home_seq = 0;
static char g_home_source[12] = "none";
static int g_last_app_key = -1;
static bool g_home_monitor = false;
static char g_mon_line[512];
static size_t g_mon_line_len = 0;
static char g_mon_member[48] = "";

static char g_message[160] = "idle";
static const char *g_status_path = STATUS_PATH;

/* SMACK diagnostics.  The installer stamps SMACK64EXEC on the daemon and its
 * helpers with its own label (normally the floor label "_"), and writes the
 * expected value next to the status file.  The daemon reports both so the QML
 * and the USB diagnostic can prove the privileged side really runs in the
 * installer context. */
static char g_smack[64] = "unknown";
static char g_smack_expected[64] = "";
static bool g_smack_ok = true;
static char g_smack_send[64] = "unknown";
static char g_smack_monitor[64] = "unknown";

/* Log dumps to the USB stick (manual + error-triggered; see the dump module
 * below).  The state is exposed in /status and the QML console/footer. */
static char g_dump_state[16] = "idle";
static char g_dump_message[192] = "";
static char g_dump_dir[512] = "";
static pid_t g_dump_pid = -1;
static int64_t g_last_error_dump_ms = 0;

static char g_stats_export_state[16] = "idle";
static char g_stats_export_message[192] = "";
static char g_stats_export_dir[512] = "";
static char g_stats_export_usb[512] = "";
static char g_stats_export_result[600] = "";
/* ---- DC session recorder state (defined here, used by build_status and
 * the ses_* section further down) ---- */

/* ---- DC session recorder state (used by build_status and
 * the ses_* section further down) ---- */
#define SES_SAMPLE_MS (30LL * 1000)
#define SES_MAX_BYTES (8LL * 1024 * 1024)
#define SES_RESUME_MS (30LL * 60 * 1000)
#define SES_KW_STALE_MS (120LL * 1000)
/* v40.2 : le bit de charge flicker ~20 s au retour du contact — la perte
 * doit tenuer 30 s avant la cloture (sinon la borne se scinde en deux) */
#define SES_CHARGE_LOST_MS (30LL * 1000)
/* v41 : retour du contact — le bit OFF doit tenir 30 s avant la decision
 * de fermeture propre (le flicker du 23/12 tenait 17 s) */
#define SES_REC_SETTLE_MS (30LL * 1000)
/* v41 : reprise d'une session DC — la fenetre passe a 24 h mais l'arbitre
 * reel est le SOC : contact coupe = voiture immobile = le SOC ne peut que
 * monter (ca charge) ou tenir (c'est fini).  Un dejeuner de 2 h a la borne
 * reste une seule session ; un SOC plus bas = on a roule = nouvelle
 * session.  Les trajets (route) gardent la regle des 30 min du
 * proprietaire (DRV_RESUME_MS plus bas). */
#define SES_CHG_RESUME_MS (24LL * 60 * 60 * 1000)
/* v41 : garde anti-kw-menteur — un kW sous ce seuil n'est pas cru si le
 * SOC grimpe (le 23/12 : 0.0 kW "valide" pendant que le SOC montait a
 * ~87 kW equivalents ; le 20/12 : -1.0 pareil) — on reconstruit par dSOC */
#define SES_KW_TRUST_MIN 5.0
/* v41 : capacite utile du pack (proprietaire, miroir BattMon.capacityKwh
 * 72.5) — reconstruction dSOC des kW muets et bridge d'energie des trous */
#define SES_PACK_KWH 72.5
#define SES_KEEP_DEFAULT 10
#define SES_NAME_MAX 96
#define SES_LIST_MAX 64

static const char *g_ses_dir = "/voicememo/battmon";
/* v4 : prix du kWh pousse par la page (molette), archive dans chaque session */
static double g_price_eur_kwh = 0.59;
static int g_ses_keep = SES_KEEP_DEFAULT;
static int g_ses_fd = -1;
static char g_ses_file[SES_NAME_MAX] = "";
static bool g_ses_active = false;
static bool g_ses_capped = false;
static int64_t g_ses_start_wall = 0;
static int64_t g_ses_last_wall = 0;
static int64_t g_ses_last_flush_mono = 0;
static int64_t g_ses_last_kw_mono = 0;
static int64_t g_ses_charge_lost_ms = 0;   /* v40.2 : debut de perte du bit */
static int64_t g_ses_bytes = 0;
/* v41 : dernier SOC valide logue (garde dSOC + reprise) ; debut de
 * l'attente du SOC pour une decision d'ouverture ; debut de la sequence
 * bit-OFF au retour du contact (fermeture propre) */
static double g_ses_last_soc = -1.0;
static int64_t g_ses_open_wait_ms = 0;
static int64_t g_ses_rec_seen_ms = 0;

static pid_t g_stats_export_pid = -1;

static void request_error_dump(const char *reason);
static void request_dump(const char *reason, bool manual);
static bool dump_logs_to_usb(const char *usb_override, const char *reason);
static void dump_child_reaped(int status);
static void stats_export_child_reaped(int status);
static bool write_atomic_file(const char *path, const char *data, size_t len,
                              bool sync);

static int64_t now_ms(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (int64_t)ts.tv_sec * 1000 + ts.tv_nsec / 1000000;
}

static void trim_label(char *s)
{
    char *p = s;
    while (*p == ' ' || *p == '\t' || *p == '\r' || *p == '\n') p++;
    if (p != s) memmove(s, p, strlen(p) + 1);
    size_t n = strlen(s);
    while (n > 0 && (s[n-1] == ' ' || s[n-1] == '\t' ||
                     s[n-1] == '\r' || s[n-1] == '\n'))
        s[--n] = '\0';
}

static void read_label(const char *path, char *out, size_t sz, const char *fallback)
{
    out[0] = '\0';
    int fd = open(path, O_RDONLY);
    if (fd >= 0) {
        ssize_t n = read(fd, out, sz - 1);
        close(fd);
        if (n > 0) {
            out[n] = '\0';
            trim_label(out);
        }
    }
    if (out[0] == '\0')
        snprintf(out, sz, "%s", fallback ? fallback : "unknown");
}

static void helper_label(const char *path, char *out, size_t sz)
{
    char val[128];
    ssize_t n = getxattr(path, "security.SMACK64EXEC", val, sizeof(val) - 1);
    if (n > 0) {
        val[n] = '\0';
        trim_label(val);
        if (val[0]) {
            size_t len = strlen(val);
            if (len >= sz) len = sz - 1;
            memcpy(out, val, len);
            out[len] = '\0';
            return;
        }
    }
    /* No exec label: the helper inherits the daemon's label. */
    snprintf(out, sz, "inherited");
}

static void init_smack_diag(void)
{
    read_label("/proc/self/attr/current", g_smack, sizeof(g_smack), "unknown");

    char path[256];
    path[0] = '\0';
    const char *slash = strrchr(g_status_path, '/');
    if (slash)
        snprintf(path, sizeof(path), "%.*s/smack_expected",
                 (int)(slash - g_status_path), g_status_path);
    if (path[0])
        read_label(path, g_smack_expected, sizeof(g_smack_expected), "");
    g_smack_ok = (g_smack_expected[0] == '\0' ||
                  strcmp(g_smack, g_smack_expected) == 0);

    helper_label(g_micom_bin, g_smack_send, sizeof(g_smack_send));
    helper_label(g_dbus_monitor, g_smack_monitor, sizeof(g_smack_monitor));
    const char *mslash = strrchr(g_micom_bin, '/');
    snprintf(g_micom_name, sizeof(g_micom_name), "%s",
             mslash ? mslash + 1 : g_micom_bin);

    fprintf(stderr,
            "battery_daemon: smack=%s expected=%s ok=%s "
            "helper_send=%s helper_monitor=%s\n",
            g_smack,
            g_smack_expected[0] ? g_smack_expected : "(none)",
            g_smack_ok ? "true" : "false",
            g_smack_send, g_smack_monitor);
    fflush(stderr);
}

static void on_signal(int sig)
{
    (void)sig;
    g_stop = 1;
}

static void set_message(const char *m)
{
    snprintf(g_message, sizeof(g_message), "%s", m);
}

/* ---------------- CAN ---------------- */

static int can_open(const char *iface, bool filtered)
{
    int fd = socket(PF_CAN, SOCK_RAW, CAN_RAW);
    if (fd < 0) {
        perror("socket(PF_CAN)");
        return -1;
    }
    fcntl(fd, F_SETFD, FD_CLOEXEC);
    fcntl(fd, F_SETFD, FD_CLOEXEC);

    struct ifreq ifr;
    memset(&ifr, 0, sizeof(ifr));
    snprintf(ifr.ifr_name, sizeof(ifr.ifr_name), "%s", iface);
    if (ioctl(fd, SIOCGIFINDEX, &ifr) < 0) {
        perror("ioctl(SIOCGIFINDEX)");
        close(fd);
        return -1;
    }

    struct sockaddr_can addr;
    memset(&addr, 0, sizeof(addr));
    addr.can_family = AF_CAN;
    addr.can_ifindex = ifr.ifr_ifindex;
    if (bind(fd, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        perror("bind(AF_CAN)");
        close(fd);
        return -1;
    }

    struct can_filter filter[12];
    filter[0].can_id = ID_BATT_COND; filter[0].can_mask = CAN_SFF_MASK;
    filter[1].can_id = ID_SOC;       filter[1].can_mask = CAN_SFF_MASK;
    filter[2].can_id = ID_PRECOND;   filter[2].can_mask = CAN_SFF_MASK;
    filter[3].can_id = ID_POWER;     filter[3].can_mask = CAN_SFF_MASK;
    filter[4].can_id = ID_UTIL;      filter[4].can_mask = CAN_SFF_MASK;
    filter[5].can_id = ID_CLUSTER;   filter[5].can_mask = CAN_SFF_MASK;
    filter[6].can_id = ID_GEAR;      filter[6].can_mask = CAN_SFF_MASK;
    filter[7].can_id = ID_CHARGE;    filter[7].can_mask = CAN_SFF_MASK;
    filter[8].can_id = ID_CHARGEDOOR;filter[8].can_mask = CAN_SFF_MASK;
    filter[9].can_id = ID_CHARGE_POWER; filter[9].can_mask = CAN_SFF_MASK;
    /* v39 journal de bord : vitesse et traction — sur can1 en vrai
     * (v39.1, mesure a bord), laisses ici aussi : sans effet si la trame
     * n'y passe pas.  v39.2 : ID_OUT_TEMP RETIRE du filtre — le 0x226 de
     * cette voiture est une copie homonyme (51 C lus a 11 C reels,
     * mesure 23/12) ; la T ext reste poussee par la page (POST /env). */
    filter[10].can_id = ID_SPEED;    filter[10].can_mask = CAN_SFF_MASK;
    filter[11].can_id = ID_DRIVE_PWR;filter[11].can_mask = CAN_SFF_MASK;
    if (filtered &&
        setsockopt(fd, SOL_CAN_RAW, CAN_RAW_FILTER, filter, sizeof(filter)) < 0) {
        perror("setsockopt(CAN_RAW_FILTER)");
        close(fd);
        return -1;
    }

    /* Non-blocking so the poll loop can drain frames and still serve HTTP. */
    int flags = fcntl(fd, F_GETFL, 0);
    if (flags >= 0) fcntl(fd, F_SETFL, flags | O_NONBLOCK);

    return fd;
}

/* Send an 8-byte M-CAN frame through the factory micom service.  The micom
 * array is [CAN ID hi, CAN ID lo, DLC, data0..data7].  Returns the child pid
 * (>= 0) so callers that need the exit status can track it. */
static int send_micom_frame(uint16_t can_id, const uint8_t data[8])
{
    char arg[200];
    int n = snprintf(arg, sizeof(arg),
                     "array:byte:0x%02x,0x%02x,0x08,0x%02x,0x%02x,0x%02x,"
                     "0x%02x,0x%02x,0x%02x,0x%02x,0x%02x",
                     (can_id >> 8) & 0xFF, can_id & 0xFF,
                     data[0], data[1], data[2], data[3],
                     data[4], data[5], data[6], data[7]);
    if (n < 0 || (size_t)n >= sizeof(arg)) return -1;

    snprintf(g_last_tx, sizeof(g_last_tx),
             "%03X %02X %02X %02X %02X %02X %02X %02X %02X",
             can_id, data[0], data[1], data[2], data[3],
             data[4], data[5], data[6], data[7]);
    snprintf(g_last_send_cmd, sizeof(g_last_send_cmd), "%03X",
             can_id);
    if (can_id != ID_CLUSTER && can_id != ID_CLUSTER_ICON &&
        can_id != ID_NAV) {
        fprintf(stderr, "battery_daemon: tx %s\n", g_last_tx);
        fflush(stderr);
    }

    pid_t pid = fork();
    if (pid < 0) return -1;
    if (pid == 0) {
        execl(g_micom_send, "CANService", arg, (char *)NULL);
        _exit(127);
    }
    return (int)pid;
}

static void send_bmu(uint8_t b3, uint8_t b4)
{
    uint8_t d[8] = {0, 0, 0, b3, b4, 0, 0, 0};
    if (send_micom_frame(ID_BMU, d) < 0) {
        set_message("micom send failed");
        request_error_dump("micom_send_failed");
    }
}

/* WiCAN cluster countdown display: one 0x4E8 (distance/flag) plus one
 * 0x4CC (icon request, data[0] = 0x02). */
static void send_cluster_display(uint16_t distance_int, uint8_t tenths,
                                 uint8_t unit, uint8_t flag)
{
    uint8_t d[8] = {0, 0, 0, 0, 0, 0, 0, 0};
    d[0] = (uint8_t)(((tenths & 0x0F) << 4) | (unit & 0x0F));
    d[4] = (uint8_t)(distance_int & 0xFF);
    d[5] = (uint8_t)((distance_int >> 8) & 0xFF);
    d[6] = (uint8_t)(flag & 0x0F);
    memcpy(g_display_last, d, 8);
    send_micom_frame(ID_CLUSTER, d);

    uint8_t c[8] = {0x02, 0, 0, 0, 0, 0, 0, 0};
    send_micom_frame(ID_CLUSTER_ICON, c);
}

/* The WiCAN firmware rewrites the head unit's 0x4ED nav frame to
 * 00 00 00 00 00 10 A0 00 while preconditioning is requested.  The head
 * unit's own frame says "no nav preconditioning"; without this override the
 * BMS ignores the 0x0C7 start burst even when the car is READY and cold. */
static void send_nav_override(void)
{
    uint8_t d[8] = {0, 0, 0, 0, 0, 0x10, 0xA0, 0x00};
    send_micom_frame(ID_NAV, d);
}

/* Ask the micom to replay its cached copy of an M-CAN frame.  The reply is
 * pushed onto can0, so the normal RX path updates the state.  This is what
 * makes 0x2AD/0x25D/0x326/0x036 visible on a car where they are not
 * broadcast periodically on the virtual interface. */
static void request_cached_frame(uint16_t can_id)
{
    if (!g_micom_bin[0] || access(g_micom_bin, X_OK) != 0)
        return;

    char arg[96];
    int n = snprintf(arg, sizeof(arg),
                     "array:byte:0x%02x,0x%02x,0x08,0,0,0,0,0,0,0,0",
                     (can_id >> 8) & 0xFF, can_id & 0xFF);
    if (n < 0 || (size_t)n >= sizeof(arg))
        return;

    pid_t pid = fork();
    if (pid < 0)
        return;
    if (pid == 0) {
        int fd = open("/dev/null", O_WRONLY);
        if (fd >= 0) {
            dup2(fd, STDOUT_FILENO);
            dup2(fd, STDERR_FILENO);
            if (fd > STDERR_FILENO) close(fd);
        }
        execl(g_micom_bin, "CANService",
              "--system", "--type=method_call", "--print-reply",
              "--reply-timeout=300", "--dest=com.lge.car.micom", "/Can",
              "com.lge.car.micom.can.AskCANMMCANMicomReq", arg, (char *)NULL);
        _exit(127);
    }
    g_cache_pid = pid;
}

/* ---------------- charge door ---------------- */

static bool door_state_fresh(void)
{
    int64_t now = now_ms();
    if (g_door_known && now - g_door_ms <= DOOR_SIGNAL_STALE_MS) return true;
    if (g_door_assumed && now - g_door_assumed_ms <= 300000) return true;
    return false;
}

static const char *door_source(void)
{
    int64_t now = now_ms();
    if (g_door_known && now - g_door_ms <= DOOR_SIGNAL_STALE_MS) return "can";
    if (g_door_assumed && now - g_door_assumed_ms <= 300000) return "command";
    return "unknown";
}

static const char *door_state_name(void)
{
    if (!door_state_fresh()) return "unknown";
    if (g_door_state == DOOR_STATE_OPEN) return "open";
    if (g_door_state == DOOR_STATE_CLOSED) return "closed";
    return "unknown";
}

static const char *door_block_reason(void)
{
    int64_t now = now_ms();
    /* The gear/Park signal (0x036) is not reliable on this car yet, so it
     * does not gate the charge door.  The cable state (0x326) is invisible
     * on some cars, so an UNKNOWN cable is advisory only and does not block
     * the door.  A cable that is actually observed connected still vetoes. */
    bool cable_fresh = g_cable_known && now - g_cable_ms <= DOOR_SIGNAL_STALE_MS;
    if (cable_fresh && g_cable)
        return "cable_plugged";
    return "";
}

/* Remember every charge-door send child so its exit status can be matched
 * to the exact CAN ID, even when an arm/fallback frame follows it. */
static void remember_door_pid(pid_t pid, uint16_t can_id)
{
    if (pid < 0) return;
    if (g_door_pid_n >= DOOR_PID_SLOTS) {
        memmove(&g_door_pids[0], &g_door_pids[1],
                sizeof(g_door_pids[0]) * (DOOR_PID_SLOTS - 1));
        memmove(&g_door_pid_cmd[0], &g_door_pid_cmd[1],
                sizeof(g_door_pid_cmd[0]) * (DOOR_PID_SLOTS - 1));
        g_door_pid_n = DOOR_PID_SLOTS - 1;
    }
    g_door_pids[g_door_pid_n] = pid;
    g_door_pid_cmd[g_door_pid_n] = can_id;
    g_door_pid_n++;
}

static bool take_door_pid(pid_t pid, uint16_t *can_id)
{
    for (int i = 0; i < g_door_pid_n; i++) {
        if (g_door_pids[i] != pid) continue;
        if (can_id) *can_id = g_door_pid_cmd[i];
        memmove(&g_door_pids[i], &g_door_pids[i + 1],
                sizeof(g_door_pids[0]) * (g_door_pid_n - i - 1));
        memmove(&g_door_pid_cmd[i], &g_door_pid_cmd[i + 1],
                sizeof(g_door_pid_cmd[0]) * (g_door_pid_n - i - 1));
        g_door_pid_n--;
        return true;
    }
    return false;
}

/* The factory TmsRemoteApp sends both door directions through the micom
 * D-Bus service with the same 0x4A2 arm frame followed by a command frame
 * (decompiled from the 260128 TmsRemoteApp, EVRemoteChargeDoorOpen/Close):
 *   arm:   04 A2 08 FF FF FF FF FF FF FF FF
 *   open:  04 A2 08 FF FF FF DF FF FF FF FF
 *   close: 04 A2 08 FF FF FF EF FF FF FF FF
 * 0x4C5 is NOT a door command; that ID belongs to the target-SoC setting
 * path.  Returns the pid of the command frame. */
static int send_chargedoor_frame(int target)
{
    uint8_t ff[8] = {0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF};
    int pid = send_micom_frame(DOOR_ID_OPEN, ff);
    remember_door_pid(pid, DOOR_ID_OPEN);
    /* Give the micom a moment to process the arm frame before the command;
     * the two dbus-send children previously raced. */
    usleep(120000);
    uint8_t cmd[8] = {0xFF, 0xFF, 0xFF,
                      target == DOOR_STATE_CLOSED ? 0xEF : 0xDF,
                      0xFF, 0xFF, 0xFF, 0xFF};
    int pid2 = send_micom_frame(DOOR_ID_OPEN, cmd);
    remember_door_pid(pid2, DOOR_ID_OPEN);
    return pid2;
}

static void reap_children(void)
{
    int status;
    pid_t p;
    while ((p = waitpid(-1, &status, WNOHANG)) > 0) {
        int st = WIFEXITED(status) ? WEXITSTATUS(status) : -1;
        if (take_ignored_pid(p)) {
            /* A cache probe or monitor killed on purpose. */
            continue;
        }
        if (p == g_dump_pid) {
            g_dump_pid = -1;
            dump_child_reaped(st);
            continue;
        }
        if (p == g_stats_export_pid) {
            g_stats_export_pid = -1;
            stats_export_child_reaped(st);
            continue;
        }
        if (p == g_mon_pid) {
            /* The session-bus monitor died: forget the pid so shutdown never
             * kills a recycled one, and never treat its exit as a command
             * result. */
            g_mon_pid = -1;
            continue;
        }
        if (p == g_cache_pid) {
            /* Cached-state probes are read-only and must not affect the
             * micom send-health counters. */
            g_cache_pid = -1;
            continue;
        }
        uint16_t door_cmd = 0;
        if (take_door_pid(p, &door_cmd)) {
            if (p == g_door_send_pid) {
                g_door_dbus_status = st;
                g_door_send_pid = -1;
            }
            g_last_send_status = st;
            if (st == 0) {
                g_send_oks++;
                fprintf(stderr, "battery_daemon: door tx %03X ok\n",
                        door_cmd);
            } else {
                g_send_fails++;
                fprintf(stderr,
                        "battery_daemon: door tx %03X failed: exit %d\n",
                        door_cmd, st);
            }
            fflush(stderr);
            continue;
        }
        if (p == g_door_send_pid) {
            g_door_dbus_status = st;
            g_door_send_pid = -1;
            if (st == 0) g_send_oks++;
            else g_send_fails++;
            g_last_send_status = st;
            continue;
        }
        /* Other children (burst/cluster-display sends): fire-and-forget,
         * but count failures so the UI can tell a failed dbus-send from a
         * frame that actually went out. */
        g_last_send_status = st;
        if (st == 0) {
            g_send_oks++;
        } else {
            g_send_fails++;
            fprintf(stderr, "battery_daemon: send failed (%s): exit %d\n",
                    g_last_send_cmd, st);
            fflush(stderr);
            request_error_dump("micom_send_failed");
        }
    }
}

static void monitor_cleanup(void)
{
    if (g_mon_fd >= 0) { close(g_mon_fd); g_mon_fd = -1; }
    if (g_mon_pid > 0) {
        ignore_child_pid(g_mon_pid);
        kill(g_mon_pid, SIGTERM);
        g_mon_pid = -1;
    }
    g_home_monitor = false;
}

static void monitor_start(void)
{
    FILE *f = fopen(g_session_bus_file, "r");
    if (!f) return;
    char addr[256] = "";
    if (!fgets(addr, sizeof(addr), f)) { fclose(f); return; }
    fclose(f);

    char *p = addr;
    while (*p == ' ' || *p == '\t') p++;
    size_t len = strlen(p);
    while (len > 0 && (p[len-1] == '\n' || p[len-1] == '\r' ||
                       p[len-1] == ' ' || p[len-1] == '\t'))
        p[--len] = '\0';
    if (len == 0) return;

    /* A stale guid in the address file would make libdbus refuse the
     * connection after a bus restart; the path alone identifies the bus. */
    char *guid = strstr(p, ",guid=");
    if (guid) *guid = '\0';

    int fds[2];
    if (pipe2(fds, O_CLOEXEC) < 0) return;
    pid_t pid = fork();
    if (pid < 0) { close(fds[0]); close(fds[1]); return; }
    if (pid == 0) {
        close(fds[0]);
        dup2(fds[1], STDOUT_FILENO);
        dup2(fds[1], STDERR_FILENO);
        close(fds[1]);
        int nul = open("/dev/null", O_RDONLY);
        if (nul >= 0) { dup2(nul, STDIN_FILENO); close(nul); }
        execl(g_dbus_monitor, "dbus-monitor", "--address", p,
              "type='signal',interface='com.lge.avn.appmanager.info',"
              "member='custom_key_value'",
              "type='method_call',interface='com.lge.hkmc.avn.appfunc.appInterface',"
              "member='NotifyRequestHomeScreen'",
              (char *)NULL);
        _exit(127);
    }
    close(fds[1]);
    int fl = fcntl(fds[0], F_GETFL, 0);
    if (fl >= 0) fcntl(fds[0], F_SETFL, fl | O_NONBLOCK);
    g_mon_fd = fds[0];
    g_mon_pid = pid;
    g_home_monitor = true;
    g_mon_line_len = 0;
    g_mon_member[0] = '\0';
    fprintf(stderr, "battery_daemon: session-bus monitor on %s\n", p);
    fflush(stderr);
}

/* dbus-monitor prints one header line per message ("... member=X") followed
 * by argument lines ("   int32 7").  Remember the member of the header and
 * pick up the argument on the next line. */
static void monitor_line(const char *line)
{
    if (strstr(line, "member=custom_key_value")) {
        snprintf(g_mon_member, sizeof(g_mon_member), "custom_key_value");
        return;
    }
    if (strstr(line, "member=NotifyRequestHomeScreen")) {
        g_home_seq++;
        snprintf(g_home_source, sizeof(g_home_source), "home");
        g_mon_member[0] = '\0';
        return;
    }
    if (g_mon_member[0]) {
        int v;
        if (sscanf(line, " int32 %d", &v) == 1) {
            g_last_app_key = v;
            g_home_seq++;
            snprintf(g_home_source, sizeof(g_home_source), "star");
        }
        g_mon_member[0] = '\0';
    }
}

static void monitor_tick(void)
{
    if (g_mon_fd < 0) {
        int64_t now = now_ms();
        if (g_session_bus_file[0] && now >= g_mon_retry_ms) {
            g_mon_retry_ms = now + 5000;
            monitor_start();
        }
        return;
    }
    char buf[1024];
    for (;;) {
        ssize_t n = read(g_mon_fd, buf, sizeof(buf));
        if (n > 0) {
            for (ssize_t i = 0; i < n; i++) {
                char c = buf[i];
                if (c == '\n' || c == '\r') {
                    if (g_mon_line_len > 0) {
                        g_mon_line[g_mon_line_len] = '\0';
                        monitor_line(g_mon_line);
                        g_mon_line_len = 0;
                    }
                } else if (g_mon_line_len + 1 < sizeof(g_mon_line)) {
                    g_mon_line[g_mon_line_len++] = c;
                }
            }
            continue;
        }
        if (n < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) return;
        /* EOF or real error: the monitor died (bus shutdown); retry later. */
        close(g_mon_fd);
        g_mon_fd = -1;
        g_home_monitor = false;
        return;
    }
}

static int request_chargedoor(int target)
{
    int64_t now = now_ms();
    const char *why = door_block_reason();
    const char *st = door_state_name();
    bool cable_fresh = g_cable_known && now - g_cable_ms <= DOOR_SIGNAL_STALE_MS;
    fprintf(stderr,
            "battery_daemon: door request target=%s state=%s busy=%d "
            "cable=%s block='%s'\n",
            target == DOOR_STATE_CLOSED ? "close" : "open",
            st, g_door_busy,
            cable_fresh ? (g_cable ? "yes" : "no") : "unknown",
            why);
    fflush(stderr);

    if (why[0]) {
        snprintf(g_door_msg, sizeof(g_door_msg), "%s", why);
        return -1;
    }
    if (g_door_busy) {
        snprintf(g_door_msg, sizeof(g_door_msg), "busy");
        return -1;
    }

    if (target == DOOR_STATE_OPEN && !strcmp(st, "open")) {
        snprintf(g_door_msg, sizeof(g_door_msg), "open");
        return 0;
    }
    if (target == DOOR_STATE_CLOSED && !strcmp(st, "closed")) {
        snprintf(g_door_msg, sizeof(g_door_msg), "closed");
        return 0;
    }
    if (g_door_last_ms && now - g_door_last_ms < DOOR_CMD_COOLDOWN_MS) {
        snprintf(g_door_msg, sizeof(g_door_msg), "cooldown");
        return -1;
    }

    g_door_target = target;
    g_door_attempts = 1;
    g_door_busy = true;
    g_door_send_pid = -1;
    g_door_dbus_status = -1;
    g_door_deadline_ms = now + DOOR_CMD_TIMEOUT_MS;
    g_door_last_ms = now;
    snprintf(g_door_msg, sizeof(g_door_msg), "%s",
             target == DOOR_STATE_CLOSED ? "closing" : "opening");
    g_door_send_pid = send_chargedoor_frame(target);
    if (g_door_send_pid < 0) {
        g_door_busy = false;
        g_door_attempts = 0;
        g_door_send_pid = -1;
        snprintf(g_door_msg, sizeof(g_door_msg), "send_failed");
        fprintf(stderr, "battery_daemon: door %s send failed (fork)\n",
                target == DOOR_STATE_CLOSED ? "close" : "open");
        fflush(stderr);
        return -1;
    }
    fprintf(stderr, "battery_daemon: door %s frames sent pid=%d\n",
            target == DOOR_STATE_CLOSED ? "close" : "open",
            (int)g_door_send_pid);
    fflush(stderr);
    return 0;
}

static void door_finish(const char *msg, bool ok)
{
    g_door_busy = false;
    snprintf(g_door_msg, sizeof(g_door_msg), "%s", msg);
    fprintf(stderr,
            "battery_daemon: door result=%s ok=%d dbus_status=%d attempts=%d\n",
            msg, ok ? 1 : 0, g_door_dbus_status, g_door_attempts);
    fflush(stderr);
    if (!ok)
        request_error_dump("charge_door_failed");
    if (ok) {
        g_door_state = g_door_target;
        g_door_assumed = true;
        g_door_assumed_ms = now_ms();
    }
}

static void tick_chargedoor(int64_t now)
{
    if (!g_door_busy) return;

    /* Re-check the daemon's veto before every retry, not just the initial
     * request: the cable can be plugged in while a sequence is in flight. */
    const char *why = door_block_reason();
    if (why[0]) {
        g_door_busy = false;
        g_door_attempts = 0;
        snprintf(g_door_msg, sizeof(g_door_msg), "%s", why);
        fprintf(stderr, "battery_daemon: door cancelled: %s\n", why);
        fflush(stderr);
        return;
    }

    bool can_fresh = g_door_known && now - g_door_ms <= DOOR_SIGNAL_STALE_MS;
    if (can_fresh) {
        if (g_door_state == g_door_target) {
            g_door_assumed = false;
            door_finish(g_door_target == DOOR_STATE_OPEN ? "open" : "closed", true);
            return;
        }
    } else if (g_door_dbus_status == 0 && now - g_door_last_ms >= 1200) {
        /* No door-state frame on this bus.  A successful micom send is the
         * best feedback available; remember the commanded state. */
        door_finish(g_door_target == DOOR_STATE_OPEN ? "open" : "closed", true);
        return;
    } else if (g_door_dbus_status > 0 && now - g_door_last_ms >= 600) {
        if (g_door_attempts < DOOR_CMD_ATTEMPTS) {
            g_door_attempts++;
            g_door_dbus_status = -1;
            g_door_send_pid = -1;
            g_door_last_ms = now;
            g_door_send_pid = send_chargedoor_frame(g_door_target);
            if (g_door_send_pid < 0) door_finish("send_failed", false);
            return;
        }
        door_finish("send_failed", false);
        return;
    }

    if (now < g_door_deadline_ms) return;

    if (g_door_attempts < DOOR_CMD_ATTEMPTS) {
        g_door_attempts++;
        g_door_dbus_status = -1;
        g_door_send_pid = -1;
        g_door_last_ms = now;
        g_door_deadline_ms = now + DOOR_CMD_TIMEOUT_MS;
        g_door_send_pid = send_chargedoor_frame(g_door_target);
        if (g_door_send_pid < 0) door_finish("send_failed", false);
        return;
    }

    door_finish("no_response", false);
}

/* ---------------- state helpers ---------------- */

static bool precond_active(void)
{
    return g_state == ST_PREPARING || g_state == ST_ACTIVE;
}

static const char *blocked_reason(void)
{
    /* The BMS / factory setting is the authority for READY, SoC and utility.
     * The one local rule we keep is the WiCAN temperature cutoff: do not
     * start preheating when the minimum battery temperature is at or above
     * 21 C. */
    if (g_state == ST_STOPPING) return "stopping";
    if (g_batt_valid && now_ms() - g_batt_ms <= TEMP_STALE_MS &&
        g_batt_min_c >= TEMP_CUTOFF_C)
        return "temp_high";
    return "";
}

static void enter_idle(const char *msg)
{
    g_state = ST_IDLE;
    g_burst = BURST_NONE;
    g_retries = 0;
    g_nav_override = false;
    g_mode_wait_ms = 0;
    g_mode_confirmed_ms = 0;
    set_message(msg);
}

static void start_mode_enable(void)
{
    g_burst = BURST_MODE_ENABLE;
    g_burst_tick = 0;
    g_burst_next_ms = now_ms();
    g_attempt_ms = now_ms();
    g_mode_wait_ms = 0;
    g_mode_confirmed_ms = 0;
    g_state = ST_ENABLING;
}

static void start_burst(void)
{
    g_burst = BURST_START;
    g_burst_tick = 0;
    g_burst_next_ms = now_ms();
    g_attempt_ms = now_ms();
    g_mode_wait_ms = 0;
    g_mode_confirmed_ms = 0;
    g_state = ST_STARTING;
}

static void stop_burst(void)
{
    g_burst = BURST_STOP;
    g_burst_tick = 0;
    g_burst_next_ms = now_ms();
    g_attempt_ms = now_ms();
    g_state = ST_STOPPING;
}

static int request_start(void)
{
    if (precond_active() || g_state == ST_STARTING ||
        g_state == ST_ENABLING) {
        return 0;
    }
    if (g_state == ST_STOPPING) {
        set_message("stopping");
        return -1;
    }
    const char *why = blocked_reason();
    if (why[0]) {
        set_message(why);
        return -1;
    }
    g_retries = 0;
    g_timeout_origin = false;
    g_nav_override = true;
    g_nav_next_ms = 0;
    if (g_batt_cond_known && g_batt_cond == 1) {
        /* The latched conditioning mode is off.  The BMS refuses a start
         * burst in that state, so enable the mode first and let
         * tick_state() wait for 0x25D and the settle period. */
        start_mode_enable();
        set_message("enabling conditioning");
    } else {
        start_burst();
        set_message("starting");
    }
    fprintf(stderr, "battery_daemon: start request\n");
    fflush(stderr);
    return 0;
}

static int request_stop(void)
{
    if (g_state == ST_STOPPING) {
        return 0;
    }
    /* Always send the stop burst.  The local 0x2AD state is M-CAN and may be
     * invisible on this bus; the BMS ignores a stop if it is already idle. */
    g_retries = 0;
    g_stop_cleanup = false;
    g_timeout_origin = false;
    g_nav_override = false;
    g_mode_wait_ms = 0;
    g_mode_confirmed_ms = 0;
    stop_burst();
    set_message("stopping");
    fprintf(stderr, "battery_daemon: stop request\n");
    fflush(stderr);
    return 0;
}

static void tick_burst(int64_t now)
{
    if (g_burst == BURST_NONE || now < g_burst_next_ms) return;

    if (g_burst == BURST_MODE_ENABLE) {
        if (g_burst_tick < MODE_ENABLE_PHASE1) send_bmu(0xF0, 0x07);
        else send_bmu(0xE0, 0x07);
    } else if (g_burst == BURST_START) {
        if (g_burst_tick < START_PHASE1) send_bmu(0x40, 0x03);
        else send_bmu(0xE0, 0x07);
    } else {
        if (g_burst_tick < STOP_PHASE1) send_bmu(0x00, 0x00);
        else send_bmu(0xE0, 0x07);
    }

    g_burst_tick++;
    g_burst_next_ms = now + BURST_INTERVAL_MS;
    int ticks = (g_burst == BURST_MODE_ENABLE) ? MODE_ENABLE_TICKS
                                               : BURST_TICKS;
    if (g_burst_tick >= ticks) {
        g_burst = BURST_NONE;
        g_attempt_ms = now;
        if (g_state == ST_ENABLING) {
            g_mode_wait_ms = now;
            set_message("enabling conditioning");
        } else if (g_state == ST_STARTING) {
            /* wait for 0x2AD */
        } else if (g_state == ST_STOPPING) {
            if (g_precond_raw == 0x01) enter_idle("idle");
        }
    }
}

static void tick_state(int64_t now)
{
    /* Follow the BMS if it reports a newer state than we tracked. This also
     * recovers from a local timeout when the car eventually starts heating. */
    if (g_state != ST_IDLE && g_state != ST_STOPPING &&
        g_state != ST_ENABLING) {
        if ((g_precond_raw == 0x15 || g_precond_raw == 0x10) &&
            g_state != ST_ACTIVE) {
            g_state = ST_ACTIVE;
            set_message("active");
        } else if (g_precond_raw == 0x05 &&
                   (g_state == ST_STARTING || g_state == ST_TIMEOUT)) {
            g_state = ST_PREPARING;
            set_message("preparing");
        }
    }

    /* An unconfirmed request followed by an observed idle/off report is a
     * failed start, not an active heater.  Debounce it like ST_ACTIVE: one
     * transient 0x00/0x01 frame must not erase the Stop affordance. */
    if (g_state == ST_TIMEOUT && g_precond_known &&
        (g_precond_raw == 0x00 || g_precond_raw == 0x01)) {
        if (g_timeout_idle_ms == 0) g_timeout_idle_ms = now;
        if (now - g_timeout_idle_ms > VEHICLE_IDLE_DEBOUNCE_MS) {
            /* A late BMS start after this idle must still be followed. */
            g_timeout_origin = true;
            enter_idle("idle");
        }
    } else {
        g_timeout_idle_ms = 0;
    }

    /* A timeout-origin idle keeps watching the BMS: the heater can engage
     * after the unconfirmed window.  Normal idle does not. */
    if (g_state == ST_IDLE && g_timeout_origin) {
        if (g_precond_raw == 0x15 || g_precond_raw == 0x10) {
            g_timeout_origin = false;
            g_state = ST_ACTIVE;
            set_message("active");
        } else if (g_precond_raw == 0x05) {
            g_timeout_origin = false;
            g_state = ST_PREPARING;
            set_message("preparing");
        }
    }

    if (g_state == ST_ENABLING) {
        if (g_burst == BURST_NONE) {
            if (g_batt_cond_known && g_batt_cond == 2) {
                if (g_mode_confirmed_ms == 0)
                    g_mode_confirmed_ms = now;
                if (now - g_mode_confirmed_ms >= MODE_SETTLE_MS) {
                    start_burst();
                    set_message("starting");
                }
            } else if (now - g_mode_wait_ms >= MODE_CONFIRM_TIMEOUT_MS) {
                /* The car did not report the mode (or ignored the enable).
                 * Fall back to the start burst exactly like WiCAN. */
                start_burst();
                set_message("starting");
            }
        }
    } else if (g_state == ST_STARTING) {
        if (!g_precond_known) {
            /* WiCAN: without status frames there is nothing to confirm.
             * Do NOT assume the heater started: report an unconfirmed
             * request so the UI never claims heating without evidence. */
            if (g_burst == BURST_NONE &&
                now - g_attempt_ms > g_started_timeout_ms) {
                g_state = ST_TIMEOUT;
                set_message("requested_unconfirmed");
            }
        } else if (g_precond_raw == 0x05) {
            g_state = ST_PREPARING;
            set_message("preparing");
        } else if (g_precond_raw == 0x10) {
            g_state = ST_ACTIVE;
            set_message("active");
        } else if (g_precond_raw == 0x15) {
            g_state = ST_ACTIVE;
            set_message("active");
        } else if (g_burst == BURST_NONE &&
                   now - g_attempt_ms > g_start_retry_ms) {
            if (g_retries < MAX_RETRIES) {
                g_retries++;
                start_burst();
                set_message("retrying");
            } else {
                /* WiCAN: retries exhausted in once mode -> send one stop
                 * request without retrying it, then go idle. */
                g_retries = MAX_RETRIES;
                g_stop_cleanup = true;
                stop_burst();
                set_message("stopping");
            }
        }
    } else if (g_state == ST_PREPARING) {
        if (g_precond_raw == 0x15 || g_precond_raw == 0x10) {
            g_state = ST_ACTIVE;
            set_message("active");
        } else if (now - g_attempt_ms > g_started_timeout_ms) {
            if (g_retries < MAX_RETRIES) {
                g_retries++;
                start_burst();
                set_message("retrying");
            } else {
                g_retries = MAX_RETRIES;
                g_stop_cleanup = true;
                stop_burst();
                set_message("stopping");
            }
        }
    } else if (g_state == ST_ACTIVE) {
        if (g_precond_known &&
            (g_precond_raw == 0x00 || g_precond_raw == 0x01)) {
            if (g_last_idle_ms == 0) g_last_idle_ms = now;
            if (now - g_last_idle_ms > VEHICLE_IDLE_DEBOUNCE_MS) {
                enter_idle("stopped_by_vehicle");
            }
        } else {
            g_last_idle_ms = 0;
        }
    } else if (g_state == ST_STOPPING) {
        /* 0x01 is the documented idle status; 0x00 is this car's "off".
         * Either way the stop has taken effect.  Without any BMS state on
         * this bus the completed burst itself is the confirmation.  A
         * cleanup stop (start retries exhausted) never retries. */
        if (g_burst == BURST_NONE &&
            (g_stop_cleanup || !g_precond_known ||
             g_precond_raw == 0x00 || g_precond_raw == 0x01)) {
            bool cleanup = g_stop_cleanup;
            g_stop_cleanup = false;
            enter_idle((g_precond_known && !cleanup) ? "idle" : "stopped");
            if (cleanup)
                request_error_dump("preheat_start_failed");
        } else if (g_burst == BURST_NONE && now - g_attempt_ms > g_stop_retry_ms) {
            if (g_retries < MAX_RETRIES) {
                g_retries++;
                stop_burst();
                set_message("stopping");
            } else {
                enter_idle("stop_failed");
                request_error_dump("preheat_stop_failed");
            }
        }
    }

    /* The cluster display follows the state machine; nothing else to do. */
}

static void tick_display(int64_t now)
{
    if (now < g_display_next_ms) return;
    g_display_next_ms = now + DISPLAY_INTERVAL_MS;

    /* If the head unit streams its own 0x4E8 (route display), back off. */
    if (g_factory_nav && now - g_factory_nav_ms < 3000) return;

    if (g_dash_override &&
        (g_state == ST_STARTING || g_state == ST_PREPARING)) {
        /* Start-phase countdown: seconds remaining of the started timeout,
         * retry count in the tenths digit (WiCAN starting_display_fwd). */
        int64_t elapsed = now - g_attempt_ms;
        uint32_t remain = elapsed >= g_started_timeout_ms
                          ? 0
                          : (uint32_t)((g_started_timeout_ms - elapsed) / 1000);
        uint8_t unit, flag;
        if (g_precond_known) {
            unit = (g_retries == 0) ? DIST_UNIT_YD : DIST_UNIT_KM;
            flag = (g_precond_raw == 0x05) ? FLAG_DESTINATION : FLAG_BLUE_1;
        } else {
            unit = DIST_UNIT_M;
            flag = FLAG_BLUE_4;
        }
        send_cluster_display((uint16_t)remain, (uint8_t)(g_retries % 10),
                             unit, flag);
    } else if (g_dash_override && g_state == ST_STOPPING && g_precond_known &&
               g_retries < MAX_RETRIES) {
        /* Stop-phase retry countdown (WiCAN stopping_display_fwd). */
        int64_t elapsed = now - g_attempt_ms;
        uint32_t remain = elapsed >= g_stop_retry_ms
                          ? 0
                          : (uint32_t)((g_stop_retry_ms - elapsed) / 1000);
        send_cluster_display((uint16_t)remain, (uint8_t)(g_retries % 10),
                             (g_retries == 0) ? DIST_UNIT_FT : DIST_UNIT_MI,
                             FLAG_NONE);
    } else if (g_dash_override && g_state == ST_IDLE) {
        /* Manual standalone countdown test, idle only.  It must not paint
         * over the head unit's destination display while heating is active. */
        uint8_t unit = g_precond_known ? DIST_UNIT_YD : DIST_UNIT_M;
        uint8_t flag = g_precond_known ? FLAG_BLUE_1 : FLAG_BLUE_4;
        send_cluster_display((uint16_t)(g_started_timeout_ms / 1000), 0,
                             unit, flag);
    }
}

static void tick_nav_override(int64_t now)
{
    if (!g_nav_override || now < g_nav_next_ms) return;
    g_nav_next_ms = now + NAV_INTERVAL_MS;
    send_nav_override();
}

static void tick_cache(int64_t now)
{
    static const uint16_t ids[] = {
        ID_PRECOND, ID_BATT_COND, ID_SOC, ID_CHARGE, ID_GEAR, ID_CHARGE_POWER
    };
    if (now < g_cache_next_ms) return;
    g_cache_next_ms = now + CACHE_POLL_INTERVAL_MS;
    if (g_cache_pid > 0) {
        if (now - g_cache_started_ms > CACHE_CHILD_TIMEOUT_MS) {
            ignore_child_pid(g_cache_pid);
            kill(g_cache_pid, SIGTERM);
            g_cache_pid = -1;
        }
        return;
    }
    request_cached_frame(ids[g_cache_idx++ % (sizeof(ids) / sizeof(ids[0]))]);
    g_cache_started_ms = now;
}

/* ---------------- RX ---------------- */

static void handle_frame(const struct can_frame *f)
{
    int64_t now = now_ms();
    switch (f->can_id & CAN_SFF_MASK) {
    case ID_SOC: {
        int soc_raw = f->data[7];
        g_soc_raw = soc_raw;
        g_soc_valid = soc_raw <= 200;    /* 0..100 % in half-percent units */
        g_soc_ms = now;
        memcpy(g_soc_frame, f->data, 8);
        g_soc_frame_valid = true;
        /* The factory CANService decodes the min cell temperature from
         * 0x2FC byte 2 (Gen3High) or byte 4 (Gen2).  Battery defaults to
         * byte 2 and can be switched with --temp-byte 4.  A single frame
         * reporting 0 is held at the last non-zero value for a while; the
         * car's battery temperature cannot change instantly. */
        g_temp_b2 = f->data[2];
        g_temp_b4 = f->data[4];
        int raw = (int)(int8_t)((g_temp_byte == 4) ? g_temp_b4 : g_temp_b2);
        if (raw < -40 || raw > 60) {
            g_batt_valid = false;
            g_temp_source = (g_temp_byte == 4) ? "0x2FC b4(out)" : "0x2FC b2(out)";
            break;
        }
        int chosen = raw;
        const char *source = (g_temp_byte == 4) ? "0x2FC b4" : "0x2FC b2";
        if (raw == 0 && g_temp_hold_valid &&
            now - g_temp_hold_ms <= g_temp_hold_opt_ms) {
            chosen = g_temp_hold;
            source = (g_temp_byte == 4) ? "0x2FC b4(held)" : "0x2FC b2(held)";
        }
        if (raw != 0) {
            g_temp_hold = raw;
            g_temp_hold_valid = true;
            g_temp_hold_ms = now;
        }
        g_batt_min_c = chosen;
        g_batt_valid = true;
        g_batt_ms = now;
        g_temp_source = source;
        break;
    }
    case ID_PRECOND: {
        int raw = f->data[1] & 0x1F;
        if (!g_precond_known || raw != g_precond_raw) {
            fprintf(stderr, "battery_daemon: bms 0x%02X\n", raw);
            fflush(stderr);
        }
        g_precond_raw = raw;
        g_precond_known = true;
        g_last_rx_precond_ms = now;
        break;
    }
    case ID_POWER:
        g_ready = ((f->data[0] & 0x0F) == 0x04);
        break;
    case ID_UTIL:
        /* Heuristic: byte 4 is 0x01 normally and 0x06 in utility mode. */
        g_utility = (f->data[4] == 0x06);
        break;
    case ID_CHARGE_POWER:
        /* 0x30E byte 6 is the reported DC charge power in kW on this
         * platform (WiCAN profile decode).  The stats socket reads it from
         * can1; the cached-frame fallback can also replay it on can0.
         * 0xFF is an unavailable marker, not 255 kW. */
        if (f->data[6] <= 250) {
            g_charge_kw = (double)f->data[6];
            g_charge_kw_valid = true;
            g_charge_kw_ms = now;
        }
        break;
    case ID_SPEED:
        /* SCOURGE doc 35 : (d6 + ((d7 & 3) << 8) + 1) * 0.5 km/h ;
         * unite (d3 >> 6) & 3, 0 = km/h (1 = mph, ignore). 10 Hz can0. */
        if (f->can_dlc >= 8 && ((f->data[3] >> 6) & 3) == 0) {
            g_speed_kph = (double)(f->data[6] + ((f->data[7] & 3) << 8) + 1) * 0.5;
            g_speed_valid = true;
            g_speed_ms = now;
        }
        break;
    case ID_DRIVE_PWR:
        /* SCOURGE doc 35 : raw = d5 | ((d6 & 3) << 8), 10 bits signes
         * (complement a deux), 0x1FF marqueur d'invalidite, 1 kW par
         * count.  Positif = motorisation, negatif = regen. ~5 Hz. */
        if (f->can_dlc >= 7) {
            int praw = f->data[5] | ((f->data[6] & 3) << 8);
            if (praw == 0x1FF) {
                g_drive_kw_valid = false;
            } else {
                if (praw > 511) praw -= 1024;
                g_drive_kw = (double)praw;
                g_drive_kw_valid = true;
                g_drive_kw_ms = now;
            }
        }
        break;
    case ID_OUT_TEMP:
        /* SCOURGE doc 35 : byte 3 signe °C, 0xFF = pas de donnee.
         * Meme byte que AppClimateModel::setAmbientTempC. 10 Hz can0. */
        if (f->can_dlc >= 4) {
            if (f->data[3] == 0xFF) {
                g_out_temp_valid = false;
            } else {
                g_out_temp_c = (double)(int8_t)f->data[3];
                g_out_temp_valid = true;
                g_out_temp_ms = now;
            }
        }
        break;
    case ID_BATT_COND: {
        /* BMS_04 (0x25D): EV_BatteryConditioning = (data[5] >> 6) & 3,
         * per the factory TmsRemoteApp decode.  This is the real
         * "battery heater active" source (distinct from 0x2AD). */
        int bc = (f->data[5] >> 6) & 0x03;
        if (!g_batt_cond_known || bc != g_batt_cond) {
            fprintf(stderr, "battery_daemon: batt_cond %d\n", bc);
            fflush(stderr);
        }
        g_batt_cond = bc;
        g_batt_cond_known = true;
        g_batt_cond_ms = now;
        break;
    }
    case ID_GEAR:
        /* VCU_GearPosSta.  The two factory binaries disagree on the byte:
         * AppHomeScreen uses data[3]&3, TmsRemoteApp data[4]&0xF.  Keep the
         * raw frame and both decodes so one car run settles it. */
        memcpy(g_gear_frame, f->data, 8);
        g_gear_frame_valid = true;
        g_gear = f->data[4] & 0x0F;
        g_park = (g_gear == 0);
        g_park_known = true;
        g_gear_ms = now;
        break;
    case ID_CHARGE:
        /* CHRG_StndChrgSta: (byte3 >> 2) & 3 is non-zero with a cable
         * connected; CHRG_ChrgSta: byte4 & 3 is non-zero while charging. */
        g_charging = ((f->data[4] & 0x03) != 0);
        g_cable = (((f->data[3] >> 2) & 0x03) != 0) || g_charging;
        g_cable_known = true;
        g_cable_ms = now;
        break;
    case ID_CHARGEDOOR:
        /* CDM_HS_OpnClsState: (byte4 >> 1) & 3, 1 = open, 2 = closed. */
        g_door_state = (f->data[4] >> 1) & 0x03;
        g_door_warn = (f->data[4] >> 4) & 0x03;
        g_door_opt = (f->data[4] >> 6) & 0x03;
        g_door_known = true;
        g_door_ms = now;
        g_door_assumed = false;
        break;
    case ID_CLUSTER: {
        /* A factory 0x4E8 that differs from our last display payload means
         * the head unit is streaming its own cluster data; back off. */
        if (memcmp(f->data, g_display_last, 8) != 0) {
            g_factory_nav = true;
            g_factory_nav_ms = now;
        }
        break;
    }
    default:
        break;
    }
}

/* ---------------- HTTP ---------------- */

static void json_escape(char *dst, size_t dstsz, const char *src)
{
    size_t j = 0;
    for (size_t i = 0; src[i] && j + 2 < dstsz; i++) {
        char c = src[i];
        if (c == '"' || c == '\\') {
            dst[j++] = '\\';
            dst[j++] = c;
        } else if ((unsigned char)c < 0x20) {
            dst[j++] = ' ';
        } else {
            dst[j++] = c;
        }
    }
    dst[j] = '\0';
}

static const char *state_name(void)
{
    switch (g_state) {
    case ST_ENABLING: return "starting";
    case ST_STARTING: return "starting";
    case ST_PREPARING: return "preparing";
    case ST_ACTIVE: return "active";
    case ST_STOPPING: return "stopping";
    case ST_TIMEOUT: return "timeout";
    default: return "idle";
    }
}

static bool charging_effective_at(int64_t now)
{
    bool cable_fresh = g_cable_known &&
                       now - g_cable_ms <= DOOR_SIGNAL_STALE_MS;
    bool charging_fresh = cable_fresh && g_charging;
    bool charge_fresh = g_charge_kw_valid && g_charge_kw_ms > 0 &&
                        now - g_charge_kw_ms <= 10000;
    bool power_charging = charge_fresh && g_charge_kw >= 5.0 &&
                          (!cable_fresh || charging_fresh);
    return charging_fresh || power_charging;
}

/* v39 : declaree ici, definie dans la section recorder drive plus bas */
static void drive_status_json(char *buf, size_t sz);

static size_t build_status(char *buf, size_t sz)
{
    char msg[200];
    char dmsg[96];
    json_escape(msg, sizeof(msg), g_message);
    json_escape(dmsg, sizeof(dmsg), g_door_msg);
    int eta = 0;
    if (g_state == ST_PREPARING || g_state == ST_ACTIVE) {
        int64_t elapsed = now_ms() - g_attempt_ms;
        if (elapsed < STARTED_TIMEOUT_MS) eta = (int)((STARTED_TIMEOUT_MS - elapsed) / 1000);
    }
    int blocked = blocked_reason()[0] ? 1 : 0;
    bool precond_confirmed = g_precond_known &&
                             (g_precond_raw == 0x05 || g_precond_raw == 0x10 ||
                              g_precond_raw == 0x15);
    const char *door_reason = door_block_reason();
    bool park_fresh = g_park_known && now_ms() - g_gear_ms <= DOOR_SIGNAL_STALE_MS;
    bool cable_fresh = g_cable_known && now_ms() - g_cable_ms <= DOOR_SIGNAL_STALE_MS;
    bool charging_effective = charging_effective_at(now_ms());
    bool batt_fresh = g_batt_valid && now_ms() - g_batt_ms <= TEMP_STALE_MS;
    bool soc_fresh = g_soc_valid && now_ms() - g_soc_ms <= TEMP_STALE_MS;
    bool door_fresh = door_state_fresh();
    int door_state = door_fresh ? g_door_state : DOOR_STATE_UNKNOWN;
    char raw[32] = "";
    char gear_raw[32] = "";
    char sm[64], se[64], ss[64], smon[64];
    char ds[16], dm[192], dd[512];
    char sxs[16], sxm[192], sxd[512];
    char mn[64], mp[512];
    char sj[1024];
    char dj[384];
    json_escape(sm, sizeof(sm), g_smack);
    json_escape(se, sizeof(se), g_smack_expected);
    json_escape(ss, sizeof(ss), g_smack_send);
    json_escape(smon, sizeof(smon), g_smack_monitor);
    json_escape(ds, sizeof(ds), g_dump_state);
    json_escape(dm, sizeof(dm), g_dump_message);
    json_escape(dd, sizeof(dd), g_dump_dir);
    json_escape(sxs, sizeof(sxs), g_stats_export_state);
    json_escape(sxm, sizeof(sxm), g_stats_export_message);
    json_escape(sxd, sizeof(sxd), g_stats_export_dir);
    json_escape(mn, sizeof(mn), g_micom_name);
    json_escape(mp, sizeof(mp), g_micom_send);
    if (g_soc_frame_valid) {
        snprintf(raw, sizeof(raw), "%02X %02X %02X %02X %02X %02X %02X %02X",
                 g_soc_frame[0], g_soc_frame[1], g_soc_frame[2], g_soc_frame[3],
                 g_soc_frame[4], g_soc_frame[5], g_soc_frame[6], g_soc_frame[7]);
    }
    if (g_gear_frame_valid) {
        snprintf(gear_raw, sizeof(gear_raw), "%02X %02X %02X %02X %02X %02X %02X %02X",
                 g_gear_frame[0], g_gear_frame[1], g_gear_frame[2], g_gear_frame[3],
                 g_gear_frame[4], g_gear_frame[5], g_gear_frame[6], g_gear_frame[7]);
    }
    stats_status_json(sj, sizeof(sj));
    drive_status_json(dj, sizeof(dj));
    return (size_t)snprintf(
        buf, sz,
        "{\"ok\":true,\"state\":\"%s\",\"precond_raw\":%d,"
        "\"precond_confirmed\":%s,"
        "\"batt_min_c\":%d,\"batt_valid\":%s,"
        "\"batt_raw\":\"%s\","
        "\"temp_source\":\"%s\","
        "\"batt_b2\":%d,\"batt_b4\":%d,\"batt_age_ms\":%lld,"
        "\"precond_age_ms\":%lld,\"batt_cond_age_ms\":%lld,"
        "\"cable_age_ms\":%lld,\"gear_age_ms\":%lld,"
        "\"temp_byte\":%d,"
        "\"soc_pct\":%.1f,\"soc_valid\":%s,"
        /* v6 : T° exterieure poussee par la page (POST /env, fraiche 30 s) */
        "\"ambient_c\":%.1f,\"ambient_valid\":%s,"
        "\"ready\":%s,\"utility\":%s,\"blocked\":%s,\"blocked_reason\":\"%s\","
        "\"dash\":%s,\"factory_nav\":%s,"
        "\"ver\":\"%s\",\"price_eur_kwh\":%.2f,\"send_ok\":%d,\"send_fail\":%d,"
        "\"last_send\":\"%s:%d\","
        "\"retries\":%d,\"eta_s\":%d,\"message\":\"%s\","
        "\"park\":%s,\"park_known\":%s,\"gear\":%d,"
        "\"cable\":%s,\"cable_known\":%s,\"charging\":%s,"
        "\"door_state\":%d,\"door_state_name\":\"%s\",\"door_known\":%s,"
        "\"door_source\":\"%s\","
        "\"door_warn\":%d,\"door_opt\":%d,\"door_busy\":%s,"
        "\"door_allowed\":%s,\"door_block_reason\":\"%s\","
        "\"door_message\":\"%s\",\"last_tx\":\"%s\","
        "\"batt_cond\":%d,\"batt_cond_known\":%s,"
        "\"gear_raw\":\"%s\",\"gear_b3\":%d,\"gear_b4\":%d,"
        "\"smack\":\"%s\",\"smack_expected\":\"%s\",\"smack_ok\":%s,"
        "\"smack_send\":\"%s\",\"smack_monitor\":\"%s\","
        "\"micom_name\":\"%s\",\"micom_path\":\"%s\","
        "\"dump_state\":\"%s\",\"dump_message\":\"%s\",\"dump_dir\":\"%s\","
        "\"stats_export_state\":\"%s\",\"stats_export_message\":\"%s\","
        "\"stats_export_dir\":\"%s\","
        "\"home_seq\":%d,\"home_source\":\"%s\",\"last_app_key\":%d,"
        "\"home_monitor\":%s,\"session_active\":%s,\"session_capped\":%s,"
        "\"session_bytes\":%lld,\"session_file\":\"%s\","
        "\"drive\":%s,\"stats\":%s}\n",
        state_name(), g_precond_raw,
        precond_confirmed ? "true" : "false",
        g_batt_min_c, batt_fresh ? "true" : "false",
        raw,
        g_temp_source,
        g_temp_b2, g_temp_b4,
        (long long)(g_batt_valid ? now_ms() - g_batt_ms : -1),
        (long long)(g_precond_known ? now_ms() - g_last_rx_precond_ms : -1),
        (long long)(g_batt_cond_known ? now_ms() - g_batt_cond_ms : -1),
        (long long)(g_cable_known ? now_ms() - g_cable_ms : -1),
        (long long)(g_park_known ? now_ms() - g_gear_ms : -1),
        g_temp_byte,
        g_soc_raw / 2.0, soc_fresh ? "true" : "false",
        g_env_ms > 0 && now_ms() - g_env_ms <= 30000 && g_env_ambient_valid
            ? g_env_ambient_c : -1.0,
        g_env_ms > 0 && now_ms() - g_env_ms <= 30000 && g_env_ambient_valid
            ? "true" : "false",
        g_ready ? "true" : "false", g_utility ? "true" : "false",
        blocked ? "true" : "false", blocked_reason(),
        g_dash_override ? "true" : "false",
        g_factory_nav ? "true" : "false",
        BATTERY_DAEMON_VERSION, g_price_eur_kwh, g_send_oks, g_send_fails,
        g_last_send_cmd, g_last_send_status,
        g_retries, eta, msg,
        (park_fresh && g_park) ? "true" : "false",
        park_fresh ? "true" : "false",
        park_fresh ? g_gear : -1,
        (cable_fresh && g_cable) ? "true" : "false",
        cable_fresh ? "true" : "false",
        charging_effective ? "true" : "false",
        door_state, door_state_name(), door_fresh ? "true" : "false",
        door_source(),
        door_fresh ? g_door_warn : 0, door_fresh ? g_door_opt : 0,
        g_door_busy ? "true" : "false",
        door_reason[0] ? "false" : "true", door_reason, dmsg,
        g_last_tx,
        g_batt_cond, g_batt_cond_known ? "true" : "false",
        gear_raw,
        g_gear_frame_valid ? (int)(g_gear_frame[3] & 0x03) : -1,
        g_gear_frame_valid ? (int)(g_gear_frame[4] & 0x0F) : -1,
        sm, se, g_smack_ok ? "true" : "false", ss, smon,
        mn, mp,
        ds, dm, dd,
        sxs, sxm, sxd,
        g_home_seq, g_home_source, g_last_app_key,
        g_home_monitor ? "true" : "false",
        g_ses_active ? "true" : "false",
        g_ses_capped ? "true" : "false",
        (long long)g_ses_bytes, g_ses_file, dj, sj);
}

static void write_status_file(void)
{
    char buf[8192];
    build_status(buf, sizeof(buf));
    (void)write_atomic_file(g_status_path, buf, strlen(buf), false);
}

/* Stable part of /status used to decide when the on-disk mirror needs an
 * immediate update.  Volatile age fields intentionally do not trigger it. */
static void status_signature(char *out, size_t sz)
{
    int64_t now = now_ms();
    bool park_fresh = g_park_known &&
                      now - g_gear_ms <= DOOR_SIGNAL_STALE_MS;
    bool cable_fresh = g_cable_known &&
                       now - g_cable_ms <= DOOR_SIGNAL_STALE_MS;
    bool batt_fresh = g_batt_valid && now - g_batt_ms <= TEMP_STALE_MS;
    bool soc_fresh = g_soc_valid && now - g_soc_ms <= TEMP_STALE_MS;
    bool door_fresh = door_state_fresh();
    bool charging_effective = charging_effective_at(now);
    char sj[1024];
    stats_status_json(sj, sizeof(sj));
    size_t off = 0;
#define SIG_APPEND(...) do { \
    if (off < sz) { \
        int _n = snprintf(out + off, sz - off, __VA_ARGS__); \
        if (_n > 0) off = ((size_t)_n >= sz - off) ? sz : off + (size_t)_n; \
    } \
} while (0)
    SIG_APPEND("%d|%s|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|",
               (int)g_state, g_message, g_precond_raw,
               g_precond_known ? 1 : 0, batt_fresh ? 1 : 0, g_batt_min_c,
               soc_fresh ? 1 : 0, g_soc_raw, g_ready ? 1 : 0,
               g_utility ? 1 : 0, g_factory_nav ? 1 : 0,
               g_dash_override ? 1 : 0, park_fresh ? 1 : 0,
               (park_fresh && g_park) ? 1 : 0, park_fresh ? g_gear : -1,
               (cable_fresh && g_cable) ? 1 : 0, cable_fresh ? 1 : 0,
               charging_effective ? 1 : 0);
    SIG_APPEND("%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|",
               door_fresh ? g_door_state : DOOR_STATE_UNKNOWN,
               door_fresh ? 1 : 0, door_fresh ? g_door_warn : 0,
               door_fresh ? g_door_opt : 0, g_door_busy ? 1 : 0,
               g_batt_cond, g_batt_cond_known ? 1 : 0, g_home_seq,
               g_last_app_key, g_dump_pid > 0 ? 1 : 0,
               g_stats_export_pid > 0 ? 1 : 0, g_smack_ok ? 1 : 0);
    SIG_APPEND("|%s|%s|%s|%s|%s|%s|%s|%s|%s|%d",
               g_dump_state, g_stats_export_state, g_door_msg,
               door_block_reason(), blocked_reason(), door_source(),
               g_dump_message, g_stats_export_message, sj,
               g_ses_active ? 1 : 0);
#undef SIG_APPEND
    out[off < sz ? off : sz - 1] = '\0';
}

/* ---------------- log dump to USB ---------------- */

#define ERROR_DUMP_THROTTLE_MS (10LL * 60 * 1000)
#define LOG_DUMP_KEEP 5
#define LOG_TAIL_BYTES (256L * 1024)

static void status_dir(char *out, size_t n)
{
    const char *slash = strrchr(g_status_path, '/');
    if (!slash) {
        snprintf(out, n, "/rw_data/battery");
        return;
    }
    size_t len = (size_t)(slash - g_status_path);
    if (len >= n) len = n - 1;
    memcpy(out, g_status_path, len);
    out[len] = '\0';
}

#define LOG_MAX_BYTES (1024 * 1024)

/* The systemd unit appends stderr to daemon.log, so the daemon caps its own
 * log.  The truncation must be in place: the unit holds the O_APPEND
 * descriptor and a rename would leave it writing to the unlinked inode.
 * /rw_data is a 1.2 GB partition shared with the navigation data. */
static void log_cap(void)
{
    char sd[512];
    char path[768];
    struct stat st;

    status_dir(sd, sizeof(sd));
    snprintf(path, sizeof(path), "%s/daemon.log", sd);
    if (lstat(path, &st) != 0 || !S_ISREG(st.st_mode) ||
        st.st_size <= LOG_MAX_BYTES)
        return;
    int fd = open(path, O_WRONLY | O_TRUNC | O_CLOEXEC);
    if (fd >= 0) close(fd);
}

static bool write_atomic_file(const char *path, const char *data, size_t len,
                              bool sync)
{
    char tmp[800];
    snprintf(tmp, sizeof(tmp), "%s.tmp", path);
    int fd = open(tmp, O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (fd < 0) return false;
    size_t off = 0;
    while (off < len) {
        ssize_t n = write(fd, data + off, len - off);
        if (n <= 0) {
            close(fd);
            unlink(tmp);
            return false;
        }
        off += (size_t)n;
    }
    if (sync) (void)fsync(fd);
    close(fd);
    return rename(tmp, path) == 0;
}

static int read_small_file(const char *path, char *out, size_t sz)
{
    if (!out || sz == 0) return -1;
    out[0] = '\0';
    int fd = open(path, O_RDONLY);
    if (fd < 0) return -1;
    ssize_t n = read(fd, out, sz - 1);
    close(fd);
    if (n < 0) return -1;
    out[n] = '\0';
    return (int)n;
}

static int read_tail_file(const char *path, char *out, size_t sz)
{
    if (!out || sz == 0) return -1;
    out[0] = '\0';
    int fd = open(path, O_RDONLY);
    if (fd < 0) return -1;
    off_t end = lseek(fd, 0, SEEK_END);
    if (end < 0) { close(fd); return -1; }
    off_t start = end > (off_t)(sz - 1) ? end - (off_t)(sz - 1) : 0;
    if (lseek(fd, start, SEEK_SET) < 0) { close(fd); return -1; }
    size_t used = 0;
    ssize_t n;
    while ((n = read(fd, out + used, sz - 1 - used)) > 0)
        used += (size_t)n;
    out[used] = '\0';
    close(fd);
    return (int)used;
}

static bool is_media_mount(const char *mp)
{
    return !strncmp(mp, "/media/usb", 10) ||
           !strncmp(mp, "/media/", 7) ||
           !strncmp(mp, "/run/media", 10);
}

static bool is_removable_dev(const char *dev)
{
    return !strncmp(dev, "/dev/sd", 7) ||
           !strncmp(dev, "/dev/mmcblk", 11) ||
           !strncmp(dev, "/dev/sr", 7);
}

/* Find the mounted USB stick via /proc/mounts.  No fstype whitelist: the
 * car's exFAT is Tuxera texfat and FUSE mounts show up as fuseblk.  Prefer
 * removable block devices; BATTERY_USB_ROOT and BATTERY_MOUNTS_FILE are the
 * test hooks. */
static bool find_usb_dir(char *out, size_t n)
{
    if (out && n) out[0] = '\0';
    const char *env = getenv("BATTERY_USB_ROOT");
    if (env && *env) {
        snprintf(out, n, "%s", env);
        return true;
    }

    const char *mounts_env = getenv("BATTERY_MOUNTS_FILE");
    const char *mounts = (mounts_env && *mounts_env) ? mounts_env : "/proc/mounts";
    bool test_mounts = mounts_env && *mounts_env;
    char buf[16384];
    if (read_small_file(mounts, buf, sizeof(buf)) <= 0) return false;

    for (int pass = 0; pass < 2; pass++) {
        char copy[16384];
        snprintf(copy, sizeof(copy), "%s", buf);
        char *save = NULL;
        for (char *line = strtok_r(copy, "\n", &save); line;
             line = strtok_r(NULL, "\n", &save)) {
            char dev[256], mp[512];
            if (sscanf(line, "%255s %511s", dev, mp) != 2) continue;
            if (!test_mounts && !is_media_mount(mp)) continue;
            if (pass == 0 && !is_removable_dev(dev)) continue;
            struct stat st;
            if (stat(mp, &st) != 0 || !S_ISDIR(st.st_mode)) continue;
            snprintf(out, n, "%s", mp);
            return true;
        }
    }
    return false;
}

/* Single-quote a value for /bin/sh. */
static void shq(char *dst, size_t n, const char *src)
{
    size_t j = 0;
    if (!n) return;
    if (j + 1 < n) dst[j++] = '\'';
    for (const char *p = src ? src : ""; *p && j + 5 < n; p++) {
        if (*p == '\'') {
            memcpy(dst + j, "'\\''", 4);
            j += 4;
        } else {
            dst[j++] = *p;
        }
    }
    if (j + 1 < n) dst[j++] = '\'';
    dst[j] = '\0';
}

/* Run a command with a hard deadline, capturing its output. */
static int run_capture(char *out, size_t outsz, const char *cmd, int timeout_ms)
{
    if (out && outsz) out[0] = '\0';
    int fds[2];
    if (pipe2(fds, O_CLOEXEC) != 0) return -1;
    pid_t pid = fork();
    if (pid == 0) {
        setpgid(0, 0);
        signal(SIGTERM, SIG_DFL);
        signal(SIGINT, SIG_DFL);
        int nul = open("/dev/null", O_RDONLY);
        if (nul >= 0) { dup2(nul, STDIN_FILENO); close(nul); }
        dup2(fds[1], STDOUT_FILENO);
        close(fds[0]);
        close(fds[1]);
        execl("/bin/sh", "sh", "-c", cmd, (char *)NULL);
        _exit(127);
    }
    close(fds[1]);
    if (pid < 0) { close(fds[0]); return -1; }
    (void)setpgid(pid, pid);
    fcntl(fds[0], F_SETFL, O_NONBLOCK);
    size_t used = 0;
    bool eof = false, reaped = false;
    int st = 0;
    int64_t until = now_ms() + timeout_ms;
    while (!eof || !reaped) {
        char buf[1024];
        ssize_t nr;
        while ((nr = read(fds[0], buf, sizeof(buf))) > 0) {
            if (out && used + 1 < outsz) {
                size_t take = (size_t)nr;
                if (take > outsz - used - 1) take = outsz - used - 1;
                memcpy(out + used, buf, take);
                used += take;
                out[used] = '\0';
            }
        }
        if (nr == 0) eof = true;
        if (!reaped && waitpid(pid, &st, WNOHANG) == pid) reaped = true;
        if (eof && reaped) break;
        if (now_ms() >= until) {
            close(fds[0]);
            kill(-pid, SIGKILL);
            kill(pid, SIGKILL);
            if (!reaped)
                while (waitpid(pid, &st, 0) < 0 && errno == EINTR) {}
            return 124;
        }
        struct pollfd pfd = {.fd = fds[0], .events = POLLIN};
        poll(&pfd, 1, 30);
    }
    close(fds[0]);
    return WIFEXITED(st) ? WEXITSTATUS(st) : -1;
}

static void snap_cmd(FILE *f, const char *fmt, ...)
{
    char cmd[2048];
    va_list ap;
    va_start(ap, fmt);
    vsnprintf(cmd, sizeof(cmd), fmt, ap);
    va_end(ap);

    char *out = malloc(16384);
    if (!out) return;
    out[0] = '\0';
    fprintf(f, "\n$ %s\n", cmd);
    int rc = run_capture(out, 16384, cmd, 8000);
    fputs(out, f);
    if (rc == 124) fputs("\n[timeout]\n", f);
    else if (rc != 0 && out[0] == '\0') fprintf(f, "[exit %d]\n", rc);
    fputc('\n', f);
    free(out);
}

static void copy_curve_logs(const char *src_root, const char *dir)
{
    static const char *kinds[] = {"preheat", "charge"};
    for (size_t k = 0; k < sizeof(kinds) / sizeof(kinds[0]); k++) {
        char sdir[600], ddir[800];
        snprintf(sdir, sizeof(sdir), "%s/%s", src_root, kinds[k]);
        DIR *d = opendir(sdir);
        if (!d) continue;
        snprintf(ddir, sizeof(ddir), "%s/%s", dir, kinds[k]);
        if (mkdir(ddir, 0700) < 0 && errno != EEXIST) { closedir(d); continue; }
        struct dirent *de;
        while ((de = readdir(d)) != NULL) {
            size_t nl = strlen(de->d_name);
            if (nl < 4 || strcmp(de->d_name + nl - 4, ".sbc") != 0) continue;
            char src[900], dst[1100];
            snprintf(src, sizeof(src), "%s/%s", sdir, de->d_name);
            snprintf(dst, sizeof(dst), "%s/%s", ddir, de->d_name);
            FILE *in = fopen(src, "rb");
            if (!in) continue;
            FILE *out = fopen(dst, "wb");
            if (out) {
                char buf[4096];
                size_t n;
                while ((n = fread(buf, 1, sizeof(buf), in)) > 0)
                    if (fwrite(buf, 1, n, out) != n) break;
                fclose(out);
            }
            fclose(in);
        }
        closedir(d);
    }
}

static void copy_tail(const char *dir, const char *src, const char *name, long max)
{
    FILE *in = fopen(src, "rb");
    if (!in) return;
    if (fseek(in, 0, SEEK_END) != 0) { fclose(in); return; }
    long size = ftell(in);
    long start = (size > max) ? size - max : 0;
    if (start < 0) start = 0;
    if (fseek(in, start, SEEK_SET) != 0) { fclose(in); return; }
    char path[768];
    snprintf(path, sizeof(path), "%s/%s", dir, name);
    FILE *out = fopen(path, "wb");
    if (!out) { fclose(in); return; }
    char buf[4096];
    size_t n;
    while ((n = fread(buf, 1, sizeof(buf), in)) > 0)
        if (fwrite(buf, 1, n, out) != n) break;
    fclose(in);
    fclose(out);
}

static bool is_pruneable_name(const char *name)
{
    if (!name || strncmp(name, "battery_logs_", 13)) return false;
    size_t len = strlen(name);
    if (len < 27) return false;
    for (int i = 13; i < 27; i++)
        if (!isdigit((unsigned char)name[i])) return false;
    if (len > 27) {
        if (name[27] != '_' || len == 28) return false;
        for (size_t i = 28; i < len; i++)
            if (!isdigit((unsigned char)name[i])) return false;
    }
    return true;
}

static bool remove_tree_at(int parent, const char *name, int depth)
{
    struct stat st;
    if (fstatat(parent, name, &st, AT_SYMLINK_NOFOLLOW) != 0)
        return errno == ENOENT;
    if (!S_ISDIR(st.st_mode))
        return unlinkat(parent, name, 0) == 0;
    if (depth >= 16) return false;
    int fd = openat(parent, name, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC);
    if (fd < 0) return false;
    DIR *d = fdopendir(fd);
    if (!d) { close(fd); return false; }
    struct dirent *de;
    bool ok = true;
    while ((de = readdir(d))) {
        if (!strcmp(de->d_name, ".") || !strcmp(de->d_name, "..")) continue;
        if (!remove_tree_at(fd, de->d_name, depth + 1)) ok = false;
    }
    closedir(d);
    return ok && unlinkat(parent, name, AT_REMOVEDIR) == 0;
}

static int dump_filter(const struct dirent *de)
{
    return is_pruneable_name(de->d_name);
}

static void prune_old_dumps(const char *usb)
{
    int fd = open(usb, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC);
    if (fd < 0) return;
    struct dirent **names = NULL;
    int count = scandir(usb, &names, dump_filter, alphasort);
    int directories = 0;
    for (int i = 0; i < count; i++) {
        struct stat st;
        if (fstatat(fd, names[i]->d_name, &st, AT_SYMLINK_NOFOLLOW) == 0 &&
            S_ISDIR(st.st_mode))
            directories++;
    }
    for (int i = 0; i < count; i++) {
        struct stat st;
        if (directories > LOG_DUMP_KEEP &&
            fstatat(fd, names[i]->d_name, &st, AT_SYMLINK_NOFOLLOW) == 0 &&
            S_ISDIR(st.st_mode) &&
            remove_tree_at(fd, names[i]->d_name, 0))
            directories--;
        free(names[i]);
    }
    free(names);
    close(fd);
}

static void write_dump_result(const char *state, const char *dir,
                              const char *message, const char *reason)
{
    char sd[512];
    status_dir(sd, sizeof(sd));
    char path[768];
    snprintf(path, sizeof(path), "%s/dump_result", sd);
    char buf[1024];
    snprintf(buf, sizeof(buf), "state=%s\ndir=%s\nmessage=%s\nreason=%s\n",
             state ? state : "error",
             dir ? dir : "",
             message ? message : "",
             reason ? reason : "");
    (void)write_atomic_file(path, buf, strlen(buf), true);
}

static void read_dump_result(char *state, size_t ssz, char *dir, size_t dsz,
                             char *message, size_t msz)
{
    if (state && ssz) state[0] = '\0';
    if (dir && dsz) dir[0] = '\0';
    if (message && msz) message[0] = '\0';
    char sd[512];
    status_dir(sd, sizeof(sd));
    char path[768];
    snprintf(path, sizeof(path), "%s/dump_result", sd);
    char buf[1024];
    if (read_small_file(path, buf, sizeof(buf)) <= 0) return;
    char *save = NULL;
    for (char *line = strtok_r(buf, "\n", &save); line;
         line = strtok_r(NULL, "\n", &save)) {
        if (!strncmp(line, "state=", 6) && state && ssz)
            snprintf(state, ssz, "%s", line + 6);
        else if (!strncmp(line, "dir=", 4) && dir && dsz)
            snprintf(dir, dsz, "%s", line + 4);
        else if (!strncmp(line, "message=", 8) && message && msz)
            snprintf(message, msz, "%s", line + 8);
    }
}

static void dump_child_reaped(int status)
{
    char state[16] = "error";
    char dir[512] = "";
    char message[192] = "log dump failed";
    read_dump_result(state, sizeof(state), dir, sizeof(dir), message, sizeof(message));
    if (status != 0) {
        if (!strcmp(state, "ok") || state[0] == '\0')
            snprintf(state, sizeof(state), "error");
        if (message[0] == '\0')
            snprintf(message, sizeof(message), "log dump failed (exit %d)", status);
    } else if (!strcmp(state, "ok")) {
        if (message[0] == '\0')
            snprintf(message, sizeof(message), "saved");
    } else if (state[0] == '\0') {
        snprintf(state, sizeof(state), "error");
    }
    snprintf(g_dump_state, sizeof(g_dump_state), "%s", state);
    snprintf(g_dump_message, sizeof(g_dump_message), "%s", message);
    snprintf(g_dump_dir, sizeof(g_dump_dir), "%s", dir);
    fprintf(stderr, "battery_daemon: log dump %s: %s%s%s\n",
            state, message, dir[0] ? " -> " : "", dir[0] ? dir : "");
    fflush(stderr);
}

static bool dump_logs_to_usb(const char *usb_override, const char *reason)
{
    char usb[512];
    if (usb_override && *usb_override)
        snprintf(usb, sizeof(usb), "%s", usb_override);
    else if (!find_usb_dir(usb, sizeof(usb))) {
        fprintf(stderr, "battery_daemon: log dump: no USB mount found\n");
        fflush(stderr);
        write_dump_result("error", "", "no USB mount found", reason);
        return false;
    }

    char usbq[2200];
    shq(usbq, sizeof(usbq), usb);
    char mnt[2400];
    snprintf(mnt, sizeof(mnt), "mount -o remount,rw %s 2>/dev/null", usbq);
    (void)run_capture(NULL, 0, mnt, 4000);

    char stamp[32];
    time_t t = time(NULL);
    struct tm tm;
    gmtime_r(&t, &tm);
    strftime(stamp, sizeof(stamp), "%Y%m%d%H%M%S", &tm);

    char dir[768];
    bool made = false;
    for (int n = 0; n < 100; n++) {
        if (n == 0)
            snprintf(dir, sizeof(dir), "%s/battery_logs_%s", usb, stamp);
        else
            snprintf(dir, sizeof(dir), "%s/battery_logs_%s_%d", usb, stamp, n);
        if (mkdir(dir, 0700) == 0) {
            made = true;
            break;
        }
        if (errno != EEXIST) break;
    }
    if (!made) {
        fprintf(stderr, "battery_daemon: log dump: mkdir %s failed: %s\n",
                dir, strerror(errno));
        fflush(stderr);
        write_dump_result("error", "", "cannot create dump directory", reason);
        return false;
    }

    char sd[512];
    status_dir(sd, sizeof(sd));
    char src[768];

    snprintf(src, sizeof(src), "%s/daemon.log", sd);
    copy_tail(dir, src, "daemon.log", LOG_TAIL_BYTES);
    snprintf(src, sizeof(src), "%s/install.log", sd);
    copy_tail(dir, src, "install.log", LOG_TAIL_BYTES);
    snprintf(src, sizeof(src), "%s/restore.log", sd);
    copy_tail(dir, src, "restore.log", LOG_TAIL_BYTES);
    snprintf(src, sizeof(src), "%s/manifest-check.log", sd);
    copy_tail(dir, src, "manifest-check.log", LOG_TAIL_BYTES);
    snprintf(src, sizeof(src), "%s/result.txt", sd);
    copy_tail(dir, src, "result.txt", 1024 * 1024);
    copy_tail(dir, g_status_path, "status.json", 1024 * 1024);
    snprintf(src, sizeof(src), "%s/smack_expected", sd);
    copy_tail(dir, src, "smack_expected", 4096);
    copy_curve_logs(g_curve_dir, dir);

    char state[800];
    snprintf(state, sizeof(state), "%s/state.txt", dir);
    FILE *f = fopen(state, "w");
    if (!f) {
        write_dump_result("error", "", "cannot create state.txt", reason);
        return false;
    }
    fprintf(f, "battery log dump %s reason=%s version=%s mono_ms=%lld\n",
            stamp, reason ? reason : "manual", BATTERY_DAEMON_VERSION,
            (long long)now_ms());
    snap_cmd(f, "uname -a");
    snap_cmd(f, "cat /proc/mounts");
    snap_cmd(f, "date");
    snap_cmd(f, "uptime");
    snap_cmd(f, "ps w | grep -E 'battery_daemon|AppHomeScreen' | grep -v grep");
    snap_cmd(f, "systemctl status battery-daemon.service --no-pager");
    snap_cmd(f, "systemctl is-enabled battery-daemon.service");
    snap_cmd(f, "ip -details -statistics link show can0");
    snap_cmd(f, "cat /proc/net/can/stats");
    snap_cmd(f, "cat /proc/net/can/rcvlist_all");
    snap_cmd(f, "getfattr -n security.SMACK64 %s/battery_daemon %s/bin/dbus-send %s/bin/dbus-monitor %s/status.json 2>&1", sd, sd, sd, sd);
    snap_cmd(f, "getfattr -n security.SMACK64EXEC %s/battery_daemon %s/bin/dbus-send %s/bin/dbus-monitor 2>&1", sd, sd, sd);
    snap_cmd(f, "cat /sys/fs/smackfs/onlycap 2>&1");
    snap_cmd(f, "pidof battery_daemon");
    snap_cmd(f, "cat /proc/$(pidof battery_daemon | cut -d' ' -f1)/attr/current 2>&1");
    snap_cmd(f, "tr '\\0' ' ' < /proc/$(pidof battery_daemon | cut -d' ' -f1)/cmdline 2>&1");
    snap_cmd(f, "grep -E '^(Name|Pid|PPid|Uid|Gid|CapEff):' /proc/$(pidof battery_daemon | cut -d' ' -f1)/status 2>&1");
    snap_cmd(f, "md5sum /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/QHMI_HomeScreenMain_Advanced.qml /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/BatteryPage.qml /app/share/AppHomeScreen/qml_eco3.0/component/BatterySwitch.qml /app/share/AppHomeScreen/qml_eco3.0/component/BatteryTile.qml 2>&1");
    snap_cmd(f, "grep -nE 'BatteryPage|batteryTile|BATTERY_PAYLOAD_260128' /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/QHMI_HomeScreenMain_Advanced.qml 2>&1 | head -80");
    snap_cmd(f, "journalctl -b --no-pager 2>/dev/null | grep -iE 'battery|BatteryPage' | tail -n 200");
    snap_cmd(f, "dmesg 2>&1 | tail -n 200");
    snap_cmd(f, "dbus-send --system --print-reply --reply-timeout=1500 --dest=org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus.ListNames 2>&1 | grep -E 'com.lge.car.micom|org.freedesktop.DBus' | head -20");

    char self[512];
    ssize_t sl = readlink("/proc/self/exe", self, sizeof(self) - 1);
    if (sl > 0) self[sl] = '\0';
    else snprintf(self, sizeof(self), "battery_daemon");
    char selfq[1100];
    shq(selfq, sizeof(selfq), self);
    snap_cmd(f, "%s --iface can0 --sniff 3", selfq);
    fclose(f);

    prune_old_dumps(usb);
    write_dump_result("ok", dir, "saved", reason);
    fprintf(stderr, "battery_daemon: log dump written to %s\n", dir);
    fflush(stderr);
    return true;
}

static int64_t wall_ms(void)
{
    return (int64_t)time(NULL) * 1000;
}

static bool error_dump_allowed(void)
{
    char sd[512];
    status_dir(sd, sizeof(sd));
    char path[768];
    snprintf(path, sizeof(path), "%s/last_error_dump", sd);
    if (g_last_error_dump_ms == 0) {
        char buf[64];
        if (read_small_file(path, buf, sizeof(buf)) > 0)
            g_last_error_dump_ms = (int64_t)atoll(buf) * 1000;
    }
    int64_t throttle = ERROR_DUMP_THROTTLE_MS;
    const char *env = getenv("BATTERY_ERROR_DUMP_THROTTLE_MS");
    if (env && *env) throttle = (int64_t)atoll(env);
    if (throttle <= 0) return true;
    if (g_last_error_dump_ms == 0) return true;
    return wall_ms() - g_last_error_dump_ms >= throttle;
}

static void write_error_dump_stamp(void)
{
    char sd[512];
    status_dir(sd, sizeof(sd));
    char path[768];
    snprintf(path, sizeof(path), "%s/last_error_dump", sd);
    char buf[32];
    snprintf(buf, sizeof(buf), "%lld\n", (long long)time(NULL));
    (void)write_atomic_file(path, buf, strlen(buf), true);
}

static void request_dump(const char *reason, bool manual)
{
    if (g_stop) return;
    if (g_dump_pid > 0) {
        if (manual) {
            snprintf(g_dump_state, sizeof(g_dump_state), "saving");
            snprintf(g_dump_message, sizeof(g_dump_message), "already saving");
        }
        return;
    }
    if (!manual) {
        if (!error_dump_allowed()) return;
        g_last_error_dump_ms = wall_ms();
        write_error_dump_stamp();
    }

    char usb[512];
    if (!find_usb_dir(usb, sizeof(usb))) {
        if (manual) {
            snprintf(g_dump_state, sizeof(g_dump_state), "error");
            snprintf(g_dump_message, sizeof(g_dump_message), "no USB stick found");
            g_dump_dir[0] = '\0';
        } else {
            fprintf(stderr, "battery_daemon: error dump skipped (%s): no USB mount\n",
                    reason ? reason : "error");
            fflush(stderr);
        }
        return;
    }

    snprintf(g_dump_state, sizeof(g_dump_state), "saving");
    snprintf(g_dump_message, sizeof(g_dump_message), "%s",
             manual ? "saving logs" : "saving logs (error)");
    g_dump_dir[0] = '\0';

    pid_t pid = fork();
    if (pid == 0) {
        execl("/proc/self/exe", "battery_daemon", "--dump-logs",
              "--status-file", g_status_path, "--usb", usb,
              "--curve-dir", g_curve_dir,
              "--reason", reason ? reason : "manual", (char *)NULL);
        _exit(127);
    }
    if (pid < 0) {
        snprintf(g_dump_state, sizeof(g_dump_state), "error");
        snprintf(g_dump_message, sizeof(g_dump_message), "cannot start log dump");
        return;
    }
    g_dump_pid = pid;
    fprintf(stderr, "battery_daemon: log dump started (%s) pid=%d\n",
            reason ? reason : "manual", (int)pid);
    fflush(stderr);
}

static void request_error_dump(const char *reason)
{
    request_dump(reason, false);
}

static void http_reply(int fd, int code, const char *body)
{
    char hdr[256];
    int n = snprintf(hdr, sizeof(hdr),
                     "HTTP/1.1 %d %s\r\n"
                     "Content-Type: application/json\r\n"
                     "Content-Length: %zu\r\n"
                     "Connection: close\r\n"
                     "Cache-Control: no-store\r\n\r\n",
                     code,
                     code == 200 ? "OK" : (code == 409 ? "Blocked" : "Error"),
                     strlen(body));
    if (n > 0) (void)write(fd, hdr, (size_t)n);
    (void)write(fd, body, strlen(body));
}

static void url_decode(char *s)
{
    char *w = s;
    for (char *r = s; *r; r++) {
        if (*r == '%' && isxdigit((unsigned char)r[1]) &&
            isxdigit((unsigned char)r[2])) {
            char hex[3] = {r[1], r[2], 0};
            *w++ = (char)strtol(hex, NULL, 16);
            r += 2;
        } else if (*r == '+') {
            *w++ = ' ';
        } else {
            *w++ = *r;
        }
    }
    *w = 0;
}

static bool query_get(const char *query, const char *name, char *out, size_t n)
{
    if (out && n) out[0] = 0;
    if (!query) return false;
    size_t nlen = strlen(name);
    const char *p = query;
    while (p && *p) {
        const char *amp = strchr(p, '&');
        size_t len = amp ? (size_t)(amp - p) : strlen(p);
        const char *eq = memchr(p, '=', len);
        if (eq && (size_t)(eq - p) == nlen && !strncmp(p, name, nlen)) {
            size_t vlen = len - (size_t)(eq - p) - 1;
            char tmp[512];
            if (vlen >= sizeof(tmp)) vlen = sizeof(tmp) - 1;
            memcpy(tmp, eq + 1, vlen);
            tmp[vlen] = 0;
            url_decode(tmp);
            size_t outlen = strlen(tmp);
            if (outlen >= n) outlen = n - 1;
            memcpy(out, tmp, outlen);
            out[outlen] = 0;
            return true;
        }
        if (!amp) break;
        p = amp + 1;
    }
    return false;
}

/* Stats export runs in a child: a slow or failing stick must not block the
 * HTTP loop, Stop handling or status writes.  The child leaves a small result
 * file on the stick for the parent to read when it is reaped. */
static void stats_export_result_path(char *out, size_t n)
{
    snprintf(out, n, "%s", g_stats_export_result);
}

static void trim_result_line(char *s)
{
    size_t n = strlen(s);
    while (n > 0 && (s[n-1] == '\n' || s[n-1] == '\r' ||
                     s[n-1] == ' ' || s[n-1] == '\t'))
        s[--n] = '\0';
}

static void stats_export_child_reaped(int status)
{
    char path[700], state[16] = "error", message[192] = "stats export failed";
    stats_export_result_path(path, sizeof(path));
    FILE *f = fopen(path, "r");
    if (f) {
        if (fgets(state, sizeof(state), f)) trim_result_line(state);
        if (fgets(message, sizeof(message), f)) trim_result_line(message);
        fclose(f);
        unlink(path);
    }
    if (status != 0 && strcmp(state, "ok") != 0)
        snprintf(state, sizeof(state), "error");
    if (strcmp(state, "ok") != 0 && strcmp(state, "error") != 0)
        snprintf(state, sizeof(state), "error");
    snprintf(g_stats_export_state, sizeof(g_stats_export_state), "%s", state);
    snprintf(g_stats_export_message, sizeof(g_stats_export_message), "%s",
             message);
    if (!strcmp(state, "ok")) {
        char *to = strstr(message, " to ");
        if (to) snprintf(g_stats_export_dir, sizeof(g_stats_export_dir),
                         "%s", to + 4);
    } else {
        g_stats_export_dir[0] = '\0';
    }
    fprintf(stderr, "battery_daemon: stats export %s: %s%s%s\n",
            state, message, g_stats_export_dir[0] ? " -> " : "",
            g_stats_export_dir[0] ? g_stats_export_dir : "");
    fflush(stderr);
}

static void stats_export_child(const char *usb, int http_fd)
{
    close(http_fd);
    char usbq[2200], cmd[2400];
    shq(usbq, sizeof(usbq), usb);
    snprintf(cmd, sizeof(cmd), "mount -o remount,rw %s 2>/dev/null", usbq);
    (void)system(cmd);

    char message[512];
    bool ok = stats_export_to(usb, message, sizeof(message));
    char path[700], tmp[720];
    stats_export_result_path(path, sizeof(path));
    snprintf(tmp, sizeof(tmp), "%s.tmp", path);
    int fd = open(tmp, O_WRONLY | O_CREAT | O_TRUNC | O_NOFOLLOW, 0644);
    if (fd >= 0) {
        dprintf(fd, "%s\n%s\n", ok ? "ok" : "error", message);
        fsync(fd);
        close(fd);
        if (rename(tmp, path) < 0) unlink(tmp);
    }
    _exit(ok ? 0 : 1);
}

static int start_stats_export(const char *usb, int http_fd)
{
    snprintf(g_stats_export_usb, sizeof(g_stats_export_usb), "%s", usb);
    snprintf(g_stats_export_result, sizeof(g_stats_export_result),
             "%s/export_result", g_stats_dir);
    snprintf(g_stats_export_state, sizeof(g_stats_export_state), "saving");
    g_stats_export_message[0] = '\0';
    g_stats_export_dir[0] = '\0';
    pid_t pid = fork();
    if (pid == 0) stats_export_child(usb, http_fd);
    if (pid < 0) {
        snprintf(g_stats_export_state, sizeof(g_stats_export_state), "error");
        snprintf(g_stats_export_message, sizeof(g_stats_export_message),
                 "stats export fork failed");
        return -1;
    }
    g_stats_export_pid = pid;
    fprintf(stderr, "battery_daemon: stats export started pid=%d\n", (int)pid);
    fflush(stderr);
    return 0;
}

/* ---------------- DC session recorder (/voicememo/battmon) ----------------
 *
 * Persists DC charge sessions as plain CSV so the battery page can replay
 * them (dropdown of the last SES_KEEP sessions) and the records survive
 * reboots.  One sample line every SES_SAMPLE_MS while a DC charge runs,
 * final flush when it ends.  Each NEW session creates its own timestamped
 * file sessions/session_YYYYMMDD_HHMMSS.csv; when more than SES_KEEP files
 * exist, the oldest are pruned at the next session start.  No file is ever
 * truncated while it is kept.
 *
 * DC ONLY (user decision): a session is opened only while the fused charge
 * signal is active AND the 0x30E DC power frame is fresh; samples carry the
 * DC kW.  An AC charge (0x326 bit set, no DC power) opens nothing.  A DC
 * session whose DC power has been silent for SES_KW_STALE_MS is closed even
 * if the charge bit is still on (switch to AC / end of charge).
 *
 * Contact-off while charging: the daemon dies with the head unit.  On the
 * next boot, if the state file still says active=1, the same DC charge is
 * running again and the silence is under SES_RESUME_MS, the recorder
 * APPENDS to the same session file, so a contact cycle only leaves a gap
 * (off period + max ~30 s of samples), never a lost or split file.
 */



static void ses_dir_path(char *out, size_t n)
{
    snprintf(out, n, "%s/sessions", g_ses_dir);
}

/* v4 : persistance du prix du kWh (g_ses_dir/price.txt) */
static void price_path(char *out, size_t n)
{
    snprintf(out, n, "%.500s/price.txt", g_ses_dir);
}

static void price_save(void)
{
    char path[560];
    char data[32];
    int m;
    price_path(path, sizeof(path));
    m = snprintf(data, sizeof(data), "%.2f\n", g_price_eur_kwh);
    if (m > 0)
        (void)write_atomic_file(path, data, (size_t)m, true);
}

static void price_load(void)
{
    char path[560];
    char buf[32];
    ssize_t k;
    int fd;
    price_path(path, sizeof(path));
    fd = open(path, O_RDONLY | O_CLOEXEC);
    if (fd < 0) return;
    k = read(fd, buf, sizeof(buf) - 1);
    close(fd);
    if (k <= 0) return;
    buf[k] = '\0';
    {
        double p = strtod(buf, NULL);
        if (isfinite(p) && p >= 0 && p <= 9.99)
            g_price_eur_kwh = p;
    }
}

static void ses_file_path(const char *name, char *out, size_t n)
{
    snprintf(out, n, "%.500s/sessions/%.95s", g_ses_dir, name);
}

static void ses_state_path(char *out, size_t n)
{
    snprintf(out, n, "%s/session.state", g_ses_dir);
}

/* v41 : last_soc complete l'etat (garde SOC de la reprise + fermeture
 * propre) — place APRES file= pour que les lecteurs v40.2 (%95s sur file)
 * continuent de parser sans le connaitre */
static void ses_write_state(bool active, int64_t start_wall, int64_t last_wall,
                            double last_soc)
{
    char path[512], tmp[540], buf[256];
    ses_state_path(path, sizeof(path));
    snprintf(tmp, sizeof(tmp), "%s.tmp", path);
    snprintf(buf, sizeof(buf),
             "active=%d start_ms=%lld last_ms=%lld capped=%d file=%s "
             "last_soc=%.1f\n",
             active ? 1 : 0, (long long)start_wall, (long long)last_wall,
             g_ses_capped ? 1 : 0, g_ses_file, last_soc);
    int fd = open(tmp, O_WRONLY | O_CREAT | O_TRUNC | O_NOFOLLOW, 0644);
    if (fd < 0) return;
    size_t len = strlen(buf), off = 0;
    while (off < len) {
        ssize_t w = write(fd, buf + off, len - off);
        if (w <= 0) break;
        off += (size_t)w;
    }
    fsync(fd);
    close(fd);
    (void)rename(tmp, path);
}

static bool ses_read_state(bool *active, int64_t *start_wall,
                           int64_t *last_wall, double *last_soc,
                           char *file, size_t fn)
{
    char path[512], buf[288];
    ses_state_path(path, sizeof(path));
    int fd = open(path, O_RDONLY);
    if (fd < 0) return false;
    ssize_t n = read(fd, buf, sizeof(buf) - 1);
    close(fd);
    if (n <= 0) return false;
    buf[n] = '\0';
    int act = 0;
    long long st = 0, ls = 0;
    char f[SES_NAME_MAX] = "";
    if (sscanf(buf, "active=%d start_ms=%lld last_ms=%lld capped=%*d file=%95s",
               &act, &st, &ls, f) != 4) return false;
    *active = act != 0;
    *start_wall = st;
    *last_wall = ls;
    if (file && fn) snprintf(file, fn, "%s", f);
    if (last_soc) {
        const char *lsoc = strstr(buf, "last_soc=");
        if (lsoc) {
            double v = strtod(lsoc + 9, NULL);
            *last_soc = (isfinite(v) && v >= 0 && v <= 100.0) ? v : -1.0;
        } else {
            *last_soc = -1.0;   /* etats v40.2 et avant : inconnu */
        }
    }
    return true;
}

static bool ses_append_line(const char *line)
{
    if (g_ses_fd < 0 || g_ses_capped) return false;
    size_t len = strlen(line);
    if (g_ses_bytes + (int64_t)len > SES_MAX_BYTES) {
        g_ses_capped = true;
        fprintf(stderr, "battery_daemon: session %s capped at %lld bytes\n",
                g_ses_file, (long long)g_ses_bytes);
        fflush(stderr);
        return false;
    }
    size_t off = 0;
    while (off < len) {
        ssize_t w = write(g_ses_fd, line + off, len - off);
        if (w <= 0) return false;
        off += (size_t)w;
    }
    g_ses_bytes += (int64_t)len;
    return true;
}

/* keep the SES_KEEP newest session files (timestamped names sort
 * chronologically, so a lexicographic sort is enough) */
static void ses_prune(void)
{
    char dir[512];
    ses_dir_path(dir, sizeof(dir));
    DIR *dp = opendir(dir);
    if (!dp) return;
    static char names[SES_LIST_MAX][SES_NAME_MAX];
    int n = 0;
    struct dirent *de;
    while ((de = readdir(dp)) != NULL) {
        if (strncmp(de->d_name, "session_", 8) != 0) continue;
        size_t len = strlen(de->d_name);
        if (len < 5 || strcmp(de->d_name + len - 4, ".csv") != 0) continue;
        if (n < SES_LIST_MAX) {
            snprintf(names[n], SES_NAME_MAX, "%s", de->d_name);
            n++;
        }
    }
    closedir(dp);
    for (int i = 0; i < n - 1; i++)
        for (int j = i + 1; j < n; j++)
            if (strcmp(names[i], names[j]) < 0) {
                char tmp[SES_NAME_MAX];
                snprintf(tmp, SES_NAME_MAX, "%s", names[i]);
                snprintf(names[i], SES_NAME_MAX, "%s", names[j]);
                snprintf(names[j], SES_NAME_MAX, "%s", tmp);
            }
    for (int i = g_ses_keep; i < n; i++) {
        if (strcmp(names[i], g_ses_file) == 0) continue;
        char path[640];
        ses_file_path(names[i], path, sizeof(path));
        (void)unlink(path);
        fprintf(stderr, "battery_daemon: pruned old session %s\n", names[i]);
        fflush(stderr);
    }
}

static void ses_new_session(int64_t now_mono)
{
    char dir[512];
    ses_dir_path(dir, sizeof(dir));
    (void)mkdir(dir, 0755);
    time_t t = time(NULL);
    struct tm tm;
    localtime_r(&t, &tm);
    snprintf(g_ses_file, sizeof(g_ses_file),
             "session_%04d%02d%02d_%02d%02d%02d.csv",
             tm.tm_year + 1900, tm.tm_mon + 1, tm.tm_mday,
             tm.tm_hour, tm.tm_min, tm.tm_sec);
    char path[640];
    ses_file_path(g_ses_file, path, sizeof(path));
    int fd = open(path, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0644);
    if (fd < 0) {
        g_ses_fd = -1;
        g_ses_file[0] = '\0';
        return;
    }
    g_ses_fd = fd;
    g_ses_active = true;
    g_ses_capped = false;
    g_ses_start_wall = wall_ms();
    g_ses_last_wall = g_ses_start_wall;
    g_ses_last_flush_mono = now_mono;
    g_ses_last_kw_mono = now_mono;
    g_ses_charge_lost_ms = 0;
    g_ses_last_soc = -1.0;      /* v41 : pas de baseline dSOC a l'ouverture */
    g_ses_open_wait_ms = 0;
    g_ses_bytes = 0;
    char hdr[192];
    snprintf(hdr, sizeof(hdr),
             "# battmon-session v5 start_epoch_ms=%lld mode=DC "
             "price_eur_kwh=%.2f "
             "fields=t_rel_s,soc_pct,kw_dc,batt_min_c,out_temp_c,kw_src\n",
             (long long)g_ses_start_wall, g_price_eur_kwh);
    (void)ses_append_line(hdr);
    ses_write_state(true, g_ses_start_wall, g_ses_last_wall, -1.0);
    fprintf(stderr, "battery_daemon: DC session started %s (start %lld)\n",
            g_ses_file, (long long)g_ses_start_wall);
    fflush(stderr);
    ses_prune();
}

static void ses_resume_session(int64_t now_mono, const char *file,
                               int64_t st_start, int64_t st_last,
                               double st_last_soc)
{
    char path[640];
    ses_file_path(file, path, sizeof(path));
    int fd = open(path, O_WRONLY | O_APPEND | O_CLOEXEC);
    if (fd < 0) {
        ses_new_session(now_mono);
        return;
    }
    g_ses_fd = fd;
    g_ses_active = true;
    snprintf(g_ses_file, sizeof(g_ses_file), "%s", file);
    g_ses_start_wall = st_start;
    g_ses_last_wall = st_last;
    g_ses_last_flush_mono = now_mono - SES_SAMPLE_MS;
    g_ses_last_kw_mono = now_mono;
    g_ses_charge_lost_ms = 0;
    /* v41 : la baseline dSOC = le dernier SOC d'avant la mort — le premier
     * echantillon post-reprise reconstruit la puissance moyenne du trou
     * (le 23/12 : 71.5 -> 93 % sur 15.6 min = ~60 kW moyens) */
    g_ses_last_soc = st_last_soc;
    g_ses_open_wait_ms = 0;
    struct stat st;
    g_ses_bytes = (fstat(fd, &st) == 0) ? st.st_size : 0;
    if (g_ses_bytes > SES_MAX_BYTES) g_ses_capped = true;
    char rm[80];
    snprintf(rm, sizeof(rm), "# resumed epoch_ms=%lld\n", (long long)wall_ms());
    (void)ses_append_line(rm);
    fprintf(stderr, "battery_daemon: DC session resumed %s (%lld bytes)\n",
            g_ses_file, (long long)g_ses_bytes);
    fflush(stderr);
}

static void ses_end_session(const char *why)
{
    if (g_ses_fd >= 0) {
        fsync(g_ses_fd);
        close(g_ses_fd);
        g_ses_fd = -1;
    }
    g_ses_active = false;
    ses_write_state(false, g_ses_start_wall, g_ses_last_wall, g_ses_last_soc);
    fprintf(stderr, "battery_daemon: DC session %s %s (%lld bytes)\n",
            g_ses_file, why, (long long)g_ses_bytes);
    fflush(stderr);
}

/* v41 : fermeture propre au retour du contact — la charge s'est achevee
 * pendant l'absence (le proprietaire dejeunait) : un echantillon final
 * (SOC remonte, kW 0) + un marqueur, et la session reste UNE et complete.
 * Le trou (daemon mort) reste un trou : le rejeu l'interpole et le scan
 * le bridge par dSOC. */
static void ses_close_on_recovery(const stats_input_t *in, const char *file,
                                  int64_t st_start, int64_t st_last,
                                  double st_soc)
{
    char path[640];
    ses_file_path(file, path, sizeof(path));
    int fd = open(path, O_WRONLY | O_APPEND | O_CLOEXEC);
    if (fd < 0) {
        ses_write_state(false, st_start, st_last, st_soc);
        return;
    }
    g_ses_fd = fd;
    struct stat st;
    g_ses_bytes = (fstat(fd, &st) == 0) ? st.st_size : 0;
    g_ses_capped = g_ses_bytes > SES_MAX_BYTES;
    int64_t rel = wall_ms() - st_start;
    if (rel < 0) rel = 0;
    double soc_end = (in->soc_valid && in->soc_pct >= 0) ? in->soc_pct : st_soc;
    char rm[96], ln[128];
    snprintf(rm, sizeof(rm), "# closed-on-recovery epoch_ms=%lld\n",
             (long long)wall_ms());
    (void)ses_append_line(rm);
    snprintf(ln, sizeof(ln), "%.1f,%.1f,0.0,%.1f,-1.0,0\n",
             (double)rel / 1000.0, soc_end,
             in->batt_valid ? in->batt_min_c : -1.0);
    (void)ses_append_line(ln);
    fsync(fd);
    close(fd);
    g_ses_fd = -1;
    ses_write_state(false, st_start, wall_ms(), soc_end);
    fprintf(stderr, "battery_daemon: DC session %s closed-on-recovery "
            "(SOC %.1f)\n", file, soc_end);
    fflush(stderr);
}

static void ses_tick(const stats_input_t *in)
{
    /* v40.1 : une puissance REELLE est exigee a l'ouverture — >= 20 kW,
     * seuil donne par l'experience du proprietaire (un vrai demarrage DC
     * tape toujours au-dessus).  Une prise AC leve le bit 0x326 et laisse
     * passer une 0x30E transitoire a 0.0 kW (fantomes du 22/12, 2-3
     * echantillons a 0 kW constates).  Les 0.0 kW du taper d'une session
     * deja ouverte restent legaux (la cloture, elle, regarde la
     * fraicheur). */
    bool dc_fresh = in->charging && in->charge_kw_valid &&
                    in->charge_kw >= 20.0;
    if (in->charge_kw_valid) g_ses_last_kw_mono = in->now_ms;

    if (in->charging) {
        /* v41 : le bit est revenu — la sequence bit-OFF (fermeture propre
         * au retour) repartira de zero a la prochaine perte */
        g_ses_rec_seen_ms = 0;
        /* v41 : kw_gone n'enterre pas une charge vivante — si le SOC grimpe
         * pendant le silence du signal (le 20/12 : kw -1 ; le 23/12 : kw
         * 0.0 "valide", pendant que le SOC montait), la session reste
         * ouverte et les echantillons seront reconstruits par dSOC */
        bool soc_climbing = in->soc_valid && g_ses_last_soc >= 0 &&
                            in->soc_pct > g_ses_last_soc + 0.2;
        bool kw_gone = !soc_climbing &&
                       in->now_ms - g_ses_last_kw_mono > SES_KW_STALE_MS;
        if (!g_ses_active) {
            if (dc_fresh) {
                bool st_active = false;
                int64_t st_start = 0, st_last = 0;
                double st_soc = -1.0;
                char file[SES_NAME_MAX] = "";
                bool have = ses_read_state(&st_active, &st_start, &st_last,
                                           &st_soc, file, sizeof(file));
                if (have && st_active && file[0] &&
                    wall_ms() - st_last <= SES_CHG_RESUME_MS) {
                    if (in->soc_valid && st_soc >= 0 &&
                        in->soc_pct >= st_soc - 0.05) {
                        /* v41 : SOC >= dernier logue — MEME session ; le
                         * dejeuner de 2 h a la borne ne la scinde plus */
                        g_ses_open_wait_ms = 0;
                        ses_resume_session(in->now_ms, file, st_start,
                                           st_last, st_soc);
                    } else if (in->soc_valid && st_soc >= 0) {
                        /* v41 : SOC plus bas — on a roule entre-temps,
                         * nouvelle session (tue aussi l'etat zombie qui
                         * greffait la charge suivante dans la vieille) */
                        g_ses_open_wait_ms = 0;
                        ses_new_session(in->now_ms);
                    } else {
                        /* le SOC met ~30 s a revenir apres le contact
                         * (prouve le 20/12 : echantillon de reprise a
                         * soc -1) — on attend, nouvelle session apres
                         * 60 s d'impatience */
                        if (g_ses_open_wait_ms == 0)
                            g_ses_open_wait_ms = in->now_ms;
                        if (in->now_ms - g_ses_open_wait_ms > 60000) {
                            g_ses_open_wait_ms = 0;
                            ses_new_session(in->now_ms);
                        }
                    }
                } else {
                    g_ses_open_wait_ms = 0;
                    ses_new_session(in->now_ms);
                }
            }
        } else if (kw_gone) {
            ses_end_session("closed (DC power silent)");
        } else if (in->charge_kw_valid && !g_ses_capped &&
                   in->now_ms - g_ses_last_flush_mono >= SES_SAMPLE_MS) {
            g_ses_last_flush_mono = in->now_ms;
            int64_t rel = wall_ms() - g_ses_start_wall;
            if (rel < 0) rel = 0;
            /* v6 : 5e champ = T° exterieure poussee par la page (POST /env,
             * fraiche 30 s) ; -1.0 quand la page n'est pas ouverte.
             * v41 : 6e champ kw_src (0 = mesure, 1 = reconstruit dSOC).
             * Garde anti-kw-menteur : un kW sous le seuil de confiance
             * alors que le SOC grimpe est reconstruit par dSOC (le 23/12 :
             * 0.0 kW "valides" pendant que le SOC montait a ~87 kW
             * equivalents) ; le SOC plat garde le kW brut (vrai 0 de fin
             * de taper, prouve le 20/12 a t=559).  A la reprise, la
             * baseline etant le dernier SOC d'avant la mort, le premier
             * echantillon reconstruit la moyenne du trou. */
            double kw_log = in->charge_kw_valid ? in->charge_kw : -1.0;
            int kw_src = 0;
            if (kw_log < SES_KW_TRUST_MIN && in->soc_valid &&
                g_ses_last_soc >= 0 &&
                in->soc_pct >= g_ses_last_soc + 0.2) {
                double dt_h = (double)(wall_ms() - g_ses_last_wall)
                              / 3600000.0;
                if (dt_h > 0) {
                    double kwr = (in->soc_pct - g_ses_last_soc) / 100.0
                                 * SES_PACK_KWH / dt_h;
                    if (kwr > 0 && kwr <= 400.0) {
                        kw_log = kwr;
                        kw_src = 1;
                    }
                }
            }
            char line[160];
            snprintf(line, sizeof(line), "%.1f,%.1f,%.1f,%.1f,%.1f,%d\n",
                     (double)rel / 1000.0,
                     in->soc_valid ? in->soc_pct : -1.0,
                     kw_log,
                     in->batt_valid ? in->batt_min_c : -1.0,
                     in->ambient_valid ? in->ambient_c : -1.0,
                     kw_src);
            if (ses_append_line(line)) {
                g_ses_last_wall = wall_ms();
                if (in->soc_valid) g_ses_last_soc = in->soc_pct;
                ses_write_state(true, g_ses_start_wall, g_ses_last_wall,
                                g_ses_last_soc);
            }
        }
    } else {
        if (g_ses_active) {
            /* v40.2 : le bit de charge flicker ~20 s au retour du contact
             * (le 23/12 : perdu 09:29:43, revenue 09:30:00 — la meme borne
             * s'est scindee en deux fichiers 090907 + 093000, le
             * proprietaire n'avait pas debranche).  On ne clot qu'apres
             * SES_CHARGE_LOST_MS de perte TENUE ; un debranchement reel
             * ferme 30 s plus tard, sans consequence. */
            if (g_ses_charge_lost_ms == 0)
                g_ses_charge_lost_ms = in->now_ms;
            if (in->now_ms - g_ses_charge_lost_ms >= SES_CHARGE_LOST_MS)
                ses_end_session("ended");
        } else {
            /* v41 : retour du contact sur un etat actif — trois destins.
             * (a) silence > 24 h : etat perime, purge.  (b) bit OFF tenu
             * SES_REC_SETTLE_MS + SOC >= dernier logue : la charge s'est
             * finie pendant l'absence (le dejeuner a la borne) —
             * fermeture PROPRE (ses_close_on_recovery) : la session reste
             * une et complete.  (c) SOC plus bas : on a roule, purge.
             * La decision attend le SOC (~30 s au retour du contact,
             * prouve le 20/12) et un bit OFF tenu (le flicker du 23/12
             * tenait 17 s) ; un retour du bit reprend la voie de la
             * reprise.  Remplace le one-shot v40.2 qui purgeait a 30 min
             * et laissait un etat zombie greffant la charge suivante dans
             * le vieux fichier. */
            bool st_active = false;
            int64_t st_start = 0, st_last = 0;
            double st_soc = -1.0;
            char file[SES_NAME_MAX] = "";
            if (ses_read_state(&st_active, &st_start, &st_last,
                               &st_soc, file, sizeof(file)) &&
                st_active && file[0]) {
                if (wall_ms() - st_last > SES_CHG_RESUME_MS) {
                    ses_write_state(false, st_start, st_last, st_soc);
                    g_ses_rec_seen_ms = 0;
                } else {
                    if (g_ses_rec_seen_ms == 0)
                        g_ses_rec_seen_ms = in->now_ms;
                    if (in->now_ms - g_ses_rec_seen_ms >= SES_REC_SETTLE_MS &&
                        in->soc_valid && st_soc >= 0) {
                        if (in->soc_pct >= st_soc - 0.05)
                            ses_close_on_recovery(in, file, st_start,
                                                  st_last, st_soc);
                        else
                            ses_write_state(false, st_start, st_last, st_soc);
                        g_ses_rec_seen_ms = 0;
                    }
                }
            } else {
                g_ses_rec_seen_ms = 0;
            }
        }
    }
}

static void ses_clear(void)
{
    if (g_ses_fd >= 0) {
        close(g_ses_fd);
        g_ses_fd = -1;
    }
    g_ses_active = false;
    g_ses_capped = false;
    g_ses_bytes = 0;
    g_ses_file[0] = '\0';
    char dir[512];
    ses_dir_path(dir, sizeof(dir));
    DIR *dp = opendir(dir);
    if (dp) {
        struct dirent *de;
        while ((de = readdir(dp)) != NULL) {
            if (strncmp(de->d_name, "session_", 8) != 0) continue;
            char path[640];
            ses_file_path(de->d_name, path, sizeof(path));
            (void)unlink(path);
        }
        closedir(dp);
    }
    char path[512];
    ses_state_path(path, sizeof(path));
    (void)unlink(path);
    fprintf(stderr, "battery_daemon: sessions cleared\n");
    fflush(stderr);
}

/* ---------------- Drive session recorder (/voicememo/battmon) -----------
 *
 * v39 journal de bord : les sessions de ROUTE, miroir des sessions DC.
 * Un fichier drive_YYYYMMDD_HHMMSS.csv par trajet dans le meme dossier
 * sessions/ ; un echantillon toutes les 10 s ; les sessions de manoeuvre
 * (< 0.2 km et < 5 min) sont supprimees a la fermeture pour ne pas remplir
 * la garde de 10 avec du bruit.
 *
 * Ouverture : rapport engage (0x036 d4&0x0F != 0, park = 0) ET READY, tenus
 * DRIVE_START_MS.  Fermeture : P tenu DRIVE_P_END_MS, ou bus mort
 * (plus aucun signal frais — can0 tombe, le wifi aussi : meme lecon que le
 * daemon wifi), ou READY perdu longtemps.  Contact off : le daemon meurt
 * avec l'autoradio ; au boot, si drive.state dit active=1 et que la route
 * reprend sous DRIVE_RESUME_MS, on APPEND au meme fichier (le gap de
 * contact reste un trou, jamais un fichier perdu ou scinde) — meme
 * philosophie que les sessions DC.
 *
 * Colonnes : t_rel_s,soc_pct,kw_drive,speed_kph,batt_min_c,out_temp_c,gear
 * kw_drive est la puissance MOTEUR (0x253, signee : + traction, - regen),
 * pas la puissance batterie : les pertes et le HVAC n'y sont pas.  L'energie
 * integree est donc mecanique ; le delta SOC (colonnes 2, 0.5 % de
 * resolution) reste la verite batterie — la page calcule les deux.
 */
/* v42.4 : 10 s -> 2 s — la puissance traction varie de -150 kW (regen max)
 * a +160 kW (accelerateur a fond) (proprietaire, 23/12) : un pas de 10 s
 * lissait les pics et rendait le rejeu peu exploitable. 1 h de route =
 * ~42 Ko, la cap 8 Mo reste hors d'atteinte. */
#define DRV_SAMPLE_MS   (2LL * 1000)
#define DRV_START_MS    (15LL * 1000)
#define DRV_P_END_MS    (120LL * 1000)
#define DRV_STALE_MS    (120LL * 1000)
#define DRV_RESUME_MS   SES_RESUME_MS
#define DRV_GAP_S       90.0    /* trou au-dela duquel on n'integre plus */
#define DRV_ROLL_KPH    5.0     /* seuil "temps roulant" */

static int g_drv_fd = -1;
static bool g_drv_manual = false;   /* v40 : session ouverte par le bouton */
static char g_drv_file[SES_NAME_MAX] = "";
static bool g_drv_active = false;
static bool g_drv_capped = false;
static int64_t g_drv_start_wall = 0;
static int64_t g_drv_last_wall = 0;
static int64_t g_drv_last_flush_mono = 0;
static int64_t g_drv_armed_ms = 0;
static int64_t g_drv_last_live_ms = 0;
/* v42.1 : age du dernier rapport non-P vu — remplace g_drv_park_ms (le
 * timer P exigeait une trame levier fraiche a CHAQUE tick pendant 120 s ;
 * parquee la cadence CAN ralentit et la cloture ne venait jamais) */
static int64_t g_drv_last_nonpark_ms = 0;
static int64_t g_drv_bytes = 0;
static double g_drv_dist_km = 0.0;
static double g_drv_energy_kwh = 0.0;
static double g_drv_rolling_s = 0.0;
static double g_drv_prev_t = -1.0;
static double g_drv_prev_kw = 0.0;
static double g_drv_prev_kph = 0.0;

/* v39 forward declarations : le recorder drive est pose avant leurs
 * definitions dans ce fichier (meme style section que le recorder DC) */
static bool ses_valid_name(const char *f);
static void http_reply_raw(int fd, int code, const char *body, size_t len);

typedef struct {
    int64_t start;
    int64_t last_rel;
    int samples;
    double soc_first;
    double soc_last;
    double kw_max;
    double kw_min;
    double kph_max;
    double dist_km;
    double energy_kwh;
    double rolling_s;
    bool manual;          /* v40 : en-tete manual=1 */
    double prev_t;
    double prev_kw;
    double prev_kph;
} drv_scan_t;

static bool drv_scan_file(const char *path, drv_scan_t *s);

static void drv_file_path(const char *name, char *out, size_t n)
{
    snprintf(out, n, "%.128s/sessions/%.96s", g_ses_dir, name);
}

static void drv_state_path(char *out, size_t n)
{
    snprintf(out, n, "%s/drive.state", g_ses_dir);
}

static void drv_write_state(bool active, int64_t start_wall, int64_t last_wall)
{
    char path[512], tmp[540], buf[256];
    drv_state_path(path, sizeof(path));
    snprintf(tmp, sizeof(tmp), "%s.tmp", path);
    snprintf(buf, sizeof(buf),
             "active=%d start_ms=%lld last_ms=%lld capped=%d file=%s\n",
             active ? 1 : 0, (long long)start_wall, (long long)last_wall,
             g_drv_capped ? 1 : 0, g_drv_file);
    int fd = open(tmp, O_WRONLY | O_CREAT | O_TRUNC | O_NOFOLLOW, 0644);
    if (fd < 0) return;
    size_t len = strlen(buf), off = 0;
    while (off < len) {
        ssize_t w = write(fd, buf + off, len - off);
        if (w <= 0) break;
        off += (size_t)w;
    }
    fsync(fd);
    close(fd);
    (void)rename(tmp, path);
}

static bool drv_read_state(bool *active, int64_t *start_wall,
                           int64_t *last_wall, char *file, size_t fn)
{
    char path[512], buf[288];
    drv_state_path(path, sizeof(path));
    int fd = open(path, O_RDONLY);
    if (fd < 0) return false;
    ssize_t n = read(fd, buf, sizeof(buf) - 1);
    close(fd);
    if (n <= 0) return false;
    buf[n] = '\0';
    int act = 0;
    long long st = 0, ls = 0;
    char f[SES_NAME_MAX] = "";
    if (sscanf(buf, "active=%d start_ms=%lld last_ms=%lld capped=%*d file=%95s",
               &act, &st, &ls, f) != 4) return false;
    *active = act != 0;
    *start_wall = st;
    *last_wall = ls;
    if (file && fn) snprintf(file, fn, "%s", f);
    return true;
}

static bool drv_append_line(const char *line)
{
    if (g_drv_fd < 0 || g_drv_capped) return false;
    size_t len = strlen(line);
    if (g_drv_bytes + (int64_t)len > SES_MAX_BYTES) {
        g_drv_capped = true;
        fprintf(stderr, "battery_daemon: drive %s capped at %lld bytes\n",
                g_drv_file, (long long)g_drv_bytes);
        fflush(stderr);
        return false;
    }
    size_t off = 0;
    while (off < len) {
        ssize_t w = write(g_drv_fd, line + off, len - off);
        if (w <= 0) return false;
        off += (size_t)w;
    }
    g_drv_bytes += (int64_t)len;
    return true;
}

static void drv_prune(void)
{
    char dir[512];
    ses_dir_path(dir, sizeof(dir));
    DIR *dp = opendir(dir);
    if (!dp) return;
    static char names[SES_LIST_MAX][SES_NAME_MAX];
    int n = 0;
    struct dirent *de;
    while ((de = readdir(dp)) != NULL) {
        if (strncmp(de->d_name, "drive_", 6) != 0) continue;
        size_t len = strlen(de->d_name);
        if (len < 5 || strcmp(de->d_name + len - 4, ".csv") != 0) continue;
        if (n < SES_LIST_MAX) {
            snprintf(names[n], SES_NAME_MAX, "%s", de->d_name);
            n++;
        }
    }
    closedir(dp);
    for (int i = 0; i < n - 1; i++)
        for (int j = i + 1; j < n; j++)
            if (strcmp(names[i], names[j]) < 0) {
                char tmp[SES_NAME_MAX];
                snprintf(tmp, SES_NAME_MAX, "%s", names[i]);
                snprintf(names[i], SES_NAME_MAX, "%s", names[j]);
                snprintf(names[j], SES_NAME_MAX, "%s", tmp);
            }
    for (int i = g_ses_keep; i < n; i++) {
        if (strcmp(names[i], g_drv_file) == 0) continue;
        char path[640];
        drv_file_path(names[i], path, sizeof(path));
        (void)unlink(path);
        fprintf(stderr, "battery_daemon: pruned old drive %s\n", names[i]);
        fflush(stderr);
    }
}

static void drv_reset_integrator(void)
{
    g_drv_prev_t = -1.0;
    g_drv_prev_kw = 0.0;
    g_drv_prev_kph = 0.0;
}

static void drv_new_session(int64_t now_mono, bool manual)
{
    char dir[512];
    ses_dir_path(dir, sizeof(dir));
    (void)mkdir(dir, 0755);
    time_t t = time(NULL);
    struct tm tm;
    localtime_r(&t, &tm);
    snprintf(g_drv_file, sizeof(g_drv_file),
             "drive_%04d%02d%02d_%02d%02d%02d.csv",
             tm.tm_year + 1900, tm.tm_mon + 1, tm.tm_mday,
             tm.tm_hour, tm.tm_min, tm.tm_sec);
    char path[640];
    drv_file_path(g_drv_file, path, sizeof(path));
    int fd = open(path, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0644);
    if (fd < 0) {
        g_drv_fd = -1;
        g_drv_file[0] = '\0';
        return;
    }
    g_drv_fd = fd;
    g_drv_active = true;
    g_drv_manual = manual;
    g_drv_capped = false;
    g_drv_start_wall = wall_ms();
    g_drv_last_wall = g_drv_start_wall;
    g_drv_last_flush_mono = now_mono;
    g_drv_bytes = 0;
    g_drv_dist_km = 0.0;
    g_drv_energy_kwh = 0.0;
    g_drv_rolling_s = 0.0;
    g_drv_last_nonpark_ms = now_mono;   /* v42.1 : le timer P part de l'ouverture */
    drv_reset_integrator();
    char hdr[200];
    snprintf(hdr, sizeof(hdr),
             "# battmon-drive v1 start_epoch_ms=%lld %s"
             "fields=t_rel_s,soc_pct,kw_drive,speed_kph,batt_min_c,"
             "out_temp_c,gear\n",
             (long long)g_drv_start_wall,
             manual ? "manual=1 " : "");
    (void)drv_append_line(hdr);
    drv_write_state(true, g_drv_start_wall, g_drv_last_wall);
    fprintf(stderr, "battery_daemon: drive session started %s%s (start %lld)\n",
            g_drv_file, manual ? " (manual)" : "",
            (long long)g_drv_start_wall);
    fflush(stderr);
    drv_prune();
}

static void drv_resume_session(int64_t now_mono, const char *file,
                               int64_t st_start, int64_t st_last)
{
    char path[640];
    drv_file_path(file, path, sizeof(path));
    int fd = open(path, O_WRONLY | O_APPEND | O_CLOEXEC);
    if (fd < 0) {
        drv_new_session(now_mono, false);
        return;
    }
    g_drv_fd = fd;
    g_drv_active = true;
    g_drv_manual = false;   /* reprise = session auto (l'intention manuelle
                             * ne survit pas au contact) */
    snprintf(g_drv_file, sizeof(g_drv_file), "%s", file);
    g_drv_start_wall = st_start;
    g_drv_last_wall = st_last;
    g_drv_last_flush_mono = now_mono - DRV_SAMPLE_MS;
    g_drv_last_nonpark_ms = now_mono;   /* v42.1 : idem, sinon now-0 = cloture instantanee */
    struct stat st;
    g_drv_bytes = (fstat(fd, &st) == 0) ? st.st_size : 0;
    if (g_drv_bytes > SES_MAX_BYTES) g_drv_capped = true;
    drv_reset_integrator();
    /* v39 : re-amorce les integrateurs (km, kWh, temps roulant) depuis le
     * fichier repris — le resume ne repart pas de zero */
    drv_scan_t sc0;
    if (drv_scan_file(path, &sc0) && sc0.samples > 0) {
        g_drv_dist_km = sc0.dist_km;
        g_drv_energy_kwh = sc0.energy_kwh;
        g_drv_rolling_s = sc0.rolling_s;
    }
    char rm[80];
    snprintf(rm, sizeof(rm), "# resumed epoch_ms=%lld\n", (long long)wall_ms());
    (void)drv_append_line(rm);
    fprintf(stderr, "battery_daemon: drive session resumed %s (%lld bytes)\n",
            g_drv_file, (long long)g_drv_bytes);
    fflush(stderr);
}

static void drv_end_session(const char *why)
{
    /* v40 : une session manuelle est l'intention explicite du conducteur —
     * jamais ecartee comme manoeuvre */
    bool manoeuvre = g_drv_active && !g_drv_manual && g_drv_dist_km < 0.2 &&
                     (wall_ms() - g_drv_start_wall) < 300000;
    char file[SES_NAME_MAX];
    snprintf(file, sizeof(file), "%s", g_drv_file);
    if (g_drv_fd >= 0) {
        fsync(g_drv_fd);
        close(g_drv_fd);
        g_drv_fd = -1;
    }
    g_drv_active = false;
    g_drv_manual = false;
    drv_write_state(false, g_drv_start_wall, g_drv_last_wall);
    if (manoeuvre) {
        char path[640];
        drv_file_path(file, path, sizeof(path));
        (void)unlink(path);
        fprintf(stderr, "battery_daemon: drive %s discarded (%s, %.2f km)\n",
                file, why, g_drv_dist_km);
    } else {
        fprintf(stderr,
                "battery_daemon: drive session %s %s (%lld bytes, "
                "%.2f km, %.2f kWh)\n",
                file, why, (long long)g_drv_bytes,
                g_drv_dist_km, g_drv_energy_kwh);
    }
    fflush(stderr);
}

static void drive_tick(void)
{
    int64_t now = now_ms();
    bool gear_fresh = g_park_known &&
                      now - g_gear_ms <= DOOR_SIGNAL_STALE_MS;
    /* v39.1 : salves lentes mesurees a bord — vitesse ~1 Hz, traction ~2 Hz ;
     * fenetres elargies pour ne pas flapper entre deux salves */
    bool speed_fresh = g_speed_valid && now - g_speed_ms <= 15000;
    bool kw_fresh = g_drive_kw_valid && now - g_drive_kw_ms <= 10000;

    /* v39.1 (mesure a bord 23/12) : le READY (0x038) n'arrive sur aucun bus
     * visible de cette voiture — on ouvre sur le levier seul ; en EV, un
     * rapport engage sans READY n'existe pas. */
    bool driving = gear_fresh && !g_park;
    if (driving) {
        if (g_drv_armed_ms == 0) g_drv_armed_ms = now;
        if (!g_drv_active && now - g_drv_armed_ms >= DRV_START_MS) {
            bool st_active = false;
            int64_t st_start = 0, st_last = 0;
            char file[SES_NAME_MAX] = "";
            bool have = drv_read_state(&st_active, &st_start, &st_last,
                                       file, sizeof(file));
            /* v39.3 garde anti-incoherence : une heure repartie en arriere
             * (re-sync 4G au boot) rend le silence physiquement absurde —
             * on abandonne la reprise, nouveau fichier. Cout : une
             * comparaison d'entiers, une fois par ouverture de session. */
            if (have && st_active && file[0] &&
                wall_ms() > st_last &&
                wall_ms() - st_last <= DRV_RESUME_MS)
                drv_resume_session(now, file, st_start, st_last);
            else
                drv_new_session(now, false);
        }
    } else {
        g_drv_armed_ms = 0;
        /* v39.3 : menage one-shot au boot — un etat disque actif dont le
         * silence depasse 30 min est un abandon, on marque la cloture
         * (meme philosophie que le recorder DC ; un silence < 30 min reste
         * une reprise legitime et n'est pas touche) */
        static bool drv_cleaned = false;
        if (!drv_cleaned) {
            drv_cleaned = true;
            bool st_active = false;
            int64_t st_start = 0, st_last = 0;
            char file[SES_NAME_MAX] = "";
            if (drv_read_state(&st_active, &st_start, &st_last,
                               file, sizeof(file)) && st_active &&
                wall_ms() - st_last > DRV_RESUME_MS)
                drv_write_state(false, st_start, st_last);
        }
    }

    if (!g_drv_active) return;

    /* garde-fou : plus aucun signal frais (bus tombe) -> on clot */
    if (gear_fresh || speed_fresh) g_drv_last_live_ms = now;
    if (g_drv_last_live_ms == 0) g_drv_last_live_ms = now;
    if (now - g_drv_last_live_ms > DRV_STALE_MS) {
        drv_end_session("closed (signals stale)");
        return;
    }
    /* arret prolonge en P : fin du trajet (une pause < 2 min reste dedans).
     * v40 : une session manuelle ne se ferme PAS sur P — c'est le
     * conducteur qui l'arrete (bouton), le bus mort ou le contact.
     * v42.1 : la cloture s'arme sur l'AGE du dernier rapport non-P vu, plus
     * sur une fraicheur < 2 s tenue 120 s de suite — parquee la cadence
     * CAN ralentit et l'ancien timer se re-armait entre deux trames
     * (prouve en live le 23/12 : 9 min en P sans cloture, lignes vides
     * qui grossissent). Sans aucune trame levier du tout, la garde
     * signals-stale ci-dessus prend le relais. */
    if (gear_fresh && !g_park) g_drv_last_nonpark_ms = now;
    if (!g_drv_manual && g_park_known && g_gear == 0 &&
        now - g_drv_last_nonpark_ms >= DRV_P_END_MS) {
        drv_end_session("ended (parked)");
        return;
    }

    if (now - g_drv_last_flush_mono < DRV_SAMPLE_MS) return;
    g_drv_last_flush_mono = now;

    int64_t rel = wall_ms() - g_drv_start_wall;
    if (rel < 0) rel = 0;
    double t_rel = (double)rel / 1000.0;
    double soc = g_soc_valid ? g_soc_raw / 2.0 : -1.0;
    double kw = kw_fresh ? g_drive_kw : -1.0;
    double kph = speed_fresh ? g_speed_kph : -1.0;
    double bmin = g_batt_valid ? (double)g_batt_min_c : -1.0;
    bool out_can = g_out_temp_valid && now - g_out_temp_ms <= 30000;
    bool out_env = g_env_ambient_valid && now - g_env_ms <= 30000;
    double ext = out_can ? g_out_temp_c : (out_env ? g_env_ambient_c : -1.0);

    /* v42.1 : une ligne tout-a -1 (le pack endorme, voiture parquee) ne
     * contient aucune information — on ne l'ecrit pas ; le fichier cesse
     * de grossir a l'arret (prouve en live le 23/12). L'integration ne
     * perd rien : kw/kph negatifs n'integraient deja rien, et le trou
     * resultant depassera DRV_GAP_S (non integre, comme une coupure). */
    if (soc < 0.0 && kw < 0.0 && kph < 0.0) return;

    /* integration trapezoidale ; trou > DRV_GAP_S (coupure contact) :
     * on n'integre pas le trou, on repart a zero comme le rejeu DC */
    if (g_drv_prev_t >= 0.0 && t_rel > g_drv_prev_t) {
        double dt_h = (t_rel - g_drv_prev_t) / 3600.0;
        if (dt_h <= DRV_GAP_S / 3600.0) {
            if (kw >= 0 && g_drv_prev_kw >= 0)
                g_drv_energy_kwh += (g_drv_prev_kw + kw) * 0.5 * dt_h;
            else if (kw >= 0)
                g_drv_energy_kwh += kw * dt_h;
            if (kph >= 0 && g_drv_prev_kph >= 0)
                g_drv_dist_km += (g_drv_prev_kph + kph) * 0.5 * dt_h;
            else if (kph >= 0)
                g_drv_dist_km += kph * dt_h;
            if (kph >= 0 && g_drv_prev_kph >= 0 &&
                kph >= DRV_ROLL_KPH && g_drv_prev_kph >= DRV_ROLL_KPH)
                g_drv_rolling_s += (t_rel - g_drv_prev_t);
        }
    }
    g_drv_prev_t = t_rel;
    g_drv_prev_kw = kw;
    g_drv_prev_kph = kph;

    char line[144];
    snprintf(line, sizeof(line), "%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%d\n",
             t_rel, soc, kw, kph, bmin, ext, gear_fresh ? g_gear : -1);
    if (drv_append_line(line)) {
        g_drv_last_wall = wall_ms();
        drv_write_state(true, g_drv_start_wall, g_drv_last_wall);
    }
}

static void drive_clear(void)
{
    if (g_drv_fd >= 0) {
        close(g_drv_fd);
        g_drv_fd = -1;
    }
    g_drv_active = false;
    g_drv_capped = false;
    g_drv_bytes = 0;
    g_drv_file[0] = '\0';
    g_drv_dist_km = 0.0;
    g_drv_energy_kwh = 0.0;
    g_drv_rolling_s = 0.0;
    char dir[512];
    ses_dir_path(dir, sizeof(dir));
    DIR *dp = opendir(dir);
    if (dp) {
        struct dirent *de;
        while ((de = readdir(dp)) != NULL) {
            if (strncmp(de->d_name, "drive_", 6) != 0) continue;
            char path[640];
            drv_file_path(de->d_name, path, sizeof(path));
            (void)unlink(path);
        }
        closedir(dp);
    }
    char path[512];
    drv_state_path(path, sizeof(path));
    (void)unlink(path);
    fprintf(stderr, "battery_daemon: drive sessions cleared\n");
    fflush(stderr);
}

static void drv_scan_line(const char *line, drv_scan_t *s)
{
    if (line[0] == '#') {
        long long hs = 0;
        if (sscanf(line, "# battmon-drive v%*d start_epoch_ms=%lld", &hs) == 1)
            s->start = hs;
        /* v40 : session manuelle (marquee dans l'en-tete par le bouton) */
        if (strstr(line, "manual=1")) s->manual = true;
        return;
    }
    double t = -1, soc = -1, kw = -1, kph = -1;
    if (sscanf(line, "%lf,%lf,%lf,%lf", &t, &soc, &kw, &kph) != 4 || t < 0)
        return;
    s->samples++;
    if (t > s->last_rel) s->last_rel = (int64_t)t;
    if (kw > s->kw_max) s->kw_max = kw;
    /* v39.3 : suivi du regen le plus profond (l'ancienne condition,
     * kw_min < 0 requis avant de mettre a jour, ne se declenchait jamais) */
    if (kw < 0 && kw < s->kw_min) s->kw_min = kw;
    if (kph > s->kph_max) s->kph_max = kph;
    if (soc >= 0) {
        if (s->soc_first < 0) s->soc_first = soc;
        s->soc_last = soc;
    }
    if (s->prev_t >= 0 && t > s->prev_t) {
        double dt_h = (t - s->prev_t) / 3600.0;
        if (dt_h <= DRV_GAP_S / 3600.0) {
            if (kw >= 0 && s->prev_kw >= 0)
                s->energy_kwh += (s->prev_kw + kw) * 0.5 * dt_h;
            else if (kw >= 0)
                s->energy_kwh += kw * dt_h;
            if (kph >= 0 && s->prev_kph >= 0)
                s->dist_km += (s->prev_kph + kph) * 0.5 * dt_h;
            else if (kph >= 0)
                s->dist_km += kph * dt_h;
            if (kph >= DRV_ROLL_KPH && s->prev_kph >= DRV_ROLL_KPH)
                /* v39.3 : t est deja en secondes (pas d'heure->3600) —
                 * l'ancien x3600 affichait des siecles de roulage */
                s->rolling_s += (t - s->prev_t);
        }
    }
    s->prev_t = t;
    s->prev_kw = kw;
    s->prev_kph = kph;
}

static void drv_scan_init(drv_scan_t *s)
{
    memset(s, 0, sizeof(*s));
    s->kw_max = -1;
    s->kw_min = 0;
    s->kph_max = -1;
    s->soc_first = -1;
    s->soc_last = -1;
    s->prev_t = -1;
}

static bool drv_scan_file(const char *path, drv_scan_t *s)
{
    int f = open(path, O_RDONLY);
    if (f < 0) return false;
    drv_scan_init(s);
    char line[176];
    size_t ll = 0;
    char chunk[16384];
    ssize_t r;
    while ((r = read(f, chunk, sizeof(chunk))) > 0) {
        for (ssize_t i = 0; i < r; i++) {
            if (chunk[i] == '\n' || ll >= sizeof(line) - 1) {
                line[ll] = '\0';
                drv_scan_line(line, s);
                ll = 0;
            } else {
                line[ll++] = chunk[i];
            }
        }
    }
    if (ll > 0) {
        line[ll] = '\0';
        drv_scan_line(line, s);
    }
    close(f);
    return true;
}

/* GET /drivesessions: metadata of the kept drive sessions, newest first */
static void drv_sessions_reply(int fd)
{
    static char out[32768];
    static char names[SES_LIST_MAX][SES_NAME_MAX];
    int n = 0;
    /* list only drive_ files: same folder, prefix filter (cheap scan) */
    char dir[512];
    ses_dir_path(dir, sizeof(dir));
    DIR *dp = opendir(dir);
    if (dp) {
        struct dirent *de;
        while ((de = readdir(dp)) != NULL) {
            if (strncmp(de->d_name, "drive_", 6) != 0) continue;
            if (!ses_valid_name(de->d_name)) continue;
            if (n < SES_LIST_MAX) {
                snprintf(names[n], SES_NAME_MAX, "%.95s", de->d_name);
                n++;
            }
        }
        closedir(dp);
        for (int i = 0; i < n - 1; i++)
            for (int j = i + 1; j < n; j++)
                if (strcmp(names[i], names[j]) < 0) {
                    char tmp[SES_NAME_MAX];
                    snprintf(tmp, SES_NAME_MAX, "%s", names[i]);
                    snprintf(names[i], SES_NAME_MAX, "%s", names[j]);
                    snprintf(names[j], SES_NAME_MAX, "%s", tmp);
                }
    }
    size_t off = 0;
    int n2 = snprintf(out, sizeof(out), "{\"ok\":true,\"drives\":[");
    if (n2 > 0) off = (size_t)n2;
    int emitted = 0;
    for (int i = 0; i < n && i < g_ses_keep; i++) {
        char path[640];
        drv_file_path(names[i], path, sizeof(path));
        drv_scan_t s;
        if (!drv_scan_file(path, &s)) continue;
        bool active = g_drv_active && strcmp(names[i], g_drv_file) == 0;
        double avg = s.last_rel > 0
                     ? s.dist_km / ((double)s.last_rel / 3600.0) : -1;
        int n3 = snprintf(out + off, sizeof(out) - off,
                          "%s{\"file\":\"%s\",\"active\":%s,\"manual\":%s,"
                          "\"start_epoch_ms\":%lld,\"duration_s\":%lld,"
                          "\"samples\":%d,\"dist_km\":%.2f,"
                          "\"energy_kwh\":%.2f,\"avg_kph\":%.1f,"
                          "\"rolling_s\":%.0f,\"kw_max\":%.1f,"
                          "\"kw_min\":%.1f,\"kph_max\":%.1f,"
                          "\"soc_start\":%.1f,\"soc_end\":%.1f}",
                          emitted ? "," : "", names[i],
                          active ? "true" : "false",
                          s.manual ? "true" : "false",
                          (long long)s.start, (long long)s.last_rel,
                          s.samples, s.dist_km, s.energy_kwh, avg,
                          s.rolling_s, s.kw_max, s.kw_min, s.kph_max,
                          s.soc_first, s.soc_last);
        if (n3 <= 0 || (size_t)n3 >= sizeof(out) - off) break;
        off += (size_t)n3;
        emitted++;
    }
    n2 = snprintf(out + off, sizeof(out) - off, "],\"count\":%d}\n", emitted);
    if (n2 > 0 && (size_t)n2 < sizeof(out) - off) off += (size_t)n2;
    http_reply_raw(fd, 200, out, off);
}

/* GET /drivehistory[?file=drive_...csv]: one drive session as JSON.
 * Emitted sample order (charge-replay compatible): [t_rel_s, soc_pct,
 * kw_drive, batt_min_c, out_temp_c, speed_kph, gear].  Without a file
 * parameter, the most recent. */
static int drv_list_one(char *out);
static void drv_history_reply(int fd, const char *want_file)
{
    char name[SES_NAME_MAX] = "";
    if (want_file) {
        if (!ses_valid_name(want_file) ||
            strncmp(want_file, "drive_", 6) != 0) {
            http_reply_raw(fd, 400,
                           "{\"ok\":false,\"error\":\"bad drive file\"}\n",
                           strlen("{\"ok\":false,\"error\":\"bad drive "
                                  "file\"}\n"));
            return;
        }
        snprintf(name, sizeof(name), "%s", want_file);
    } else {
        static char names[1][SES_NAME_MAX];
        if (drv_list_one(names[0]) < 1) {
            http_reply_raw(fd, 200,
                           "{\"ok\":true,\"exists\":false,\"samples\":[]}\n",
                           strlen("{\"ok\":true,\"exists\":false,"
                                  "\"samples\":[]}\n"));
            return;
        }
        snprintf(name, sizeof(name), "%s", names[0]);
    }

    char path[640];
    drv_file_path(name, path, sizeof(path));
    int f = open(path, O_RDONLY);
    if (f < 0) {
        http_reply_raw(fd, 200,
                       "{\"ok\":true,\"exists\":false,\"samples\":[]}\n",
                       strlen("{\"ok\":true,\"exists\":false,"
                              "\"samples\":[]}\n"));
        return;
    }
    struct stat st;
    if (fstat(f, &st) != 0 || st.st_size <= 0 ||
        st.st_size > 4LL * 1024 * 1024) {
        close(f);
        http_reply_raw(fd, 500,
                       "{\"ok\":false,\"error\":\"drive file unreadable\"}\n",
                       strlen("{\"ok\":false,\"error\":\"drive file "
                              "unreadable\"}\n"));
        return;
    }
    size_t sz = (size_t)st.st_size;
    char *csv = malloc(sz + 1);
    if (!csv) {
        close(f);
        http_reply_raw(fd, 500,
                       "{\"ok\":false,\"error\":\"out of memory\"}\n",
                       strlen("{\"ok\":false,\"error\":\"out of memory\"}\n"));
        return;
    }
    size_t got = 0;
    while (got < sz) {
        ssize_t r = read(f, csv + got, sz - got);
        if (r <= 0) break;
        got += (size_t)r;
    }
    close(f);
    csv[got] = '\0';

    size_t cap = sz * 4 + 1024;
    char *out = malloc(cap);
    if (!out) {
        free(csv);
        http_reply_raw(fd, 500,
                       "{\"ok\":false,\"error\":\"out of memory\"}\n",
                       strlen("{\"ok\":false,\"error\":\"out of memory\"}\n"));
        return;
    }

    bool st_active = false;
    int64_t st_start = 0, st_last = 0;
    char st_file[SES_NAME_MAX] = "";
    (void)drv_read_state(&st_active, &st_start, &st_last,
                         st_file, sizeof(st_file));

    drv_scan_t sc;
    drv_scan_init(&sc);

    size_t off = 0;
    int emitted = 0;
    off = (size_t)snprintf(out, cap, "{\"ok\":true,\"exists\":true,"
                                        "\"mode\":\"DRIVE\",\"file\":\"%s\","
                                        "\"start_epoch_ms\":%lld,"
                                        "\"samples\":[",
                           name, (long long)st_start);
    char *p = csv;
    while (p && *p) {
        char *nl = strchr(p, '\n');
        size_t linelen = nl ? (size_t)(nl - p) : strlen(p);
        if (linelen > 0 && linelen < 176) {
            char line[176];
            memcpy(line, p, linelen);
            line[linelen] = '\0';
            if (line[0] == '#') {
                long long hstart = 0;
                if (sscanf(line,
                           "# battmon-drive v%*d start_epoch_ms=%lld",
                           &hstart) == 1) {
                    if (strcmp(name, st_file) != 0 || st_start <= 0)
                        st_start = hstart;
                }
            } else {
                double t = -1, soc = -1, kw = -1, kph = -1, bmin = -1.0,
                       ext = -1.0;
                int gear = -1;
                int nf = sscanf(line, "%lf,%lf,%lf,%lf,%lf,%lf,%d",
                                &t, &soc, &kw, &kph, &bmin, &ext, &gear);
                if (nf >= 4 && t >= 0) {
                    if (nf < 5) bmin = -1.0;
                    if (nf < 6) ext = -1.0;
                    if (nf < 7) gear = -1;
                    drv_scan_line(line, &sc);
                    /* ordre emit compatible rejeu charge : index 3 =
                     * batt_min_c, index 4 = out_temp ; vitesse et rapport
                     * rajoutes en fin (index 5 et 6) */
                    int n4 = snprintf(out + off, cap - off,
                                      "%s[%d.0,%.1f,%.1f,%.1f,%.1f,%.1f,%d]",
                                      emitted ? "," : "",
                                      (int)t, soc, kw, bmin, ext, kph, gear);
                    if (n4 <= 0 || (size_t)n4 >= cap - off) break;
                    off += (size_t)n4;
                    emitted++;
                }
            }
        }
        p = nl ? nl + 1 : NULL;
    }
    free(csv);
    double avg = sc.last_rel > 0
                 ? sc.dist_km / ((double)sc.last_rel / 3600.0) : -1;
    (void)snprintf(out + off, cap - off,
                   "],\"count\":%d,\"start_epoch_ms\":%lld,"
                   "\"duration_s\":%lld,\"dist_km\":%.2f,"
                   "\"energy_kwh\":%.2f,\"avg_kph\":%.1f,"
                   "\"rolling_s\":%.0f,\"kw_max\":%.1f,\"kw_min\":%.1f,"
                   "\"kph_max\":%.1f,\"soc_start\":%.1f,\"soc_end\":%.1f}\n",
                   emitted, (long long)st_start, (long long)sc.last_rel,
                   sc.dist_km, sc.energy_kwh, avg, sc.rolling_s,
                   sc.kw_max, sc.kw_min, sc.kph_max, sc.soc_first,
                   sc.soc_last);
    http_reply_raw(fd, 200, out, strlen(out));
    free(out);
}

/* helper: newest drive_ file name; returns 0/1 */
static int drv_list_one(char *out)
{
    char dir[512];
    ses_dir_path(dir, sizeof(dir));
    DIR *dp = opendir(dir);
    if (!dp) return 0;
    char best[SES_NAME_MAX] = "";
    struct dirent *de;
    while ((de = readdir(dp)) != NULL) {
        if (strncmp(de->d_name, "drive_", 6) != 0) continue;
        if (!ses_valid_name(de->d_name)) continue;
        if (best[0] == '\0' || strcmp(de->d_name, best) > 0)
            snprintf(best, sizeof(best), "%.95s", de->d_name);
    }
    closedir(dp);
    if (best[0] == '\0') return 0;
    snprintf(out, SES_NAME_MAX, "%s", best);
    return 1;
}

/* v39 : bloc "drive" du /status (etat temps reel du trajet en cours) */
static void drive_status_json(char *buf, size_t sz)
{
    if (!buf || sz == 0) return;
    int64_t now = now_ms();
    bool gear_fresh = g_park_known &&
                      now - g_gear_ms <= DOOR_SIGNAL_STALE_MS;
    int64_t rel = g_drv_active ? wall_ms() - g_drv_start_wall : 0;
    if (rel < 0) rel = 0;
    /* v39.1 : memes fenetres elargies que drive_tick */
    bool speed_fresh = g_speed_valid && now - g_speed_ms <= 15000;
    bool kw_fresh = g_drive_kw_valid && now - g_drive_kw_ms <= 10000;
    /* v39.2 : rel etait affiche en ms sous le nom t_rel_s — en secondes
     * comme le CSV */
    snprintf(buf, sz,
             "{\"active\":%s,\"manual\":%s,\"t_rel_s\":%lld,"
             "\"kw\":%.1f,\"kw_valid\":%s,"
             "\"speed_kph\":%.1f,\"speed_valid\":%s,\"dist_km\":%.2f,"
             "\"energy_kwh\":%.2f,\"park\":%s}",
             g_drv_active ? "true" : "false",
             g_drv_manual ? "true" : "false",
             (long long)(rel / 1000),
             kw_fresh ? g_drive_kw : 0.0, kw_fresh ? "true" : "false",
             speed_fresh ? g_speed_kph : 0.0,
             speed_fresh ? "true" : "false",
             g_drv_dist_km, g_drv_energy_kwh,
             (gear_fresh && g_park) ? "true" : "false");
}

static void ses_write_all(int fd, const char *buf, size_t len)
{
    size_t off = 0;
    while (off < len) {
        ssize_t w = write(fd, buf + off, len - off);
        if (w <= 0) return;
        off += (size_t)w;
    }
}

static void http_reply_raw(int fd, int code, const char *body, size_t len)
{
    char hdr[256];
    int n = snprintf(hdr, sizeof(hdr),
                     "HTTP/1.1 %d %s\r\n"
                     "Content-Type: application/json\r\n"
                     "Content-Length: %zu\r\n"
                     "Connection: close\r\n"
                     "Cache-Control: no-store\r\n\r\n",
                     code, code == 200 ? "OK" : "Error", len);
    if (n > 0) (void)write(fd, hdr, (size_t)n);
    ses_write_all(fd, body, len);
}

static bool ses_valid_name(const char *f)
{
    /* v39.2 : plus d'exigence de prefixe ici (les fichiers drive_ etaient
     * rejetes) — le tri session_/drive_ se fait aux sites d'appel */
    if (!f || !*f) return false;
    if (strstr(f, "/") || strstr(f, "..")) return false;
    size_t n = strlen(f);
    if (n < 12 || n >= SES_NAME_MAX || strcmp(f + n - 4, ".csv") != 0) return false;
    for (size_t i = 0; i < n; i++) {
        char c = f[i];
        if (!((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
              (c >= '0' && c <= '9') || c == '_' || c == '.')) return false;
    }
    return true;
}

typedef struct {
    int64_t start;
    int64_t last_rel;
    int samples;
    double kw_max;
    /* v3 : resume pour le rejeu (box session + cout) */
    double soc_first;    /* premier SOC valide */
    double soc_last;     /* dernier SOC valide */
    double energy_kwh;   /* integration trapezoidale des kW valides */
    double prev_t;       /* temps de l'echantillon precedent (-1 = aucun) */
    double prev_kw;      /* kW de l'echantillon precedent (-1 = invalide) */
    double prev_soc;     /* v41 : SOC de l'echantillon precedent (-1 = invalide) */
    double lastv_soc;    /* v41 : dernier SOC VALIDE (pont des trous a travers
                          * les echantillons soc=-1 de reprise, prouve 20/12) */
    int64_t lastv_t;     /* v41 : temps de ce dernier SOC valide */
    double price_eur_kwh; /* prix archive dans l'en-tete (-1 = non enregistre) */
} ses_scan_t;

static void ses_scan_line(const char *line, ses_scan_t *s)
{
    if (line[0] == '#') {
        long long hs = 0;
        if (sscanf(line, "# battmon-session v%*d start_epoch_ms=%lld", &hs) == 1)
            s->start = hs;
        {
            const char *pk = strstr(line, "price_eur_kwh=");
            if (pk) {
                double pv = strtod(pk + 14, NULL);
                if (isfinite(pv) && pv >= 0 && pv <= 9.99)
                    s->price_eur_kwh = pv;
            }
        }
        return;
    }
    double t = -1, soc = -1, kw = -1, temp = -1;
    if (sscanf(line, "%lf,%lf,%lf,%lf", &t, &soc, &kw, &temp) != 4 || t < 0)
        return;
    s->samples++;
    if (t > s->last_rel) s->last_rel = (int64_t)t;
    if (kw > s->kw_max) s->kw_max = kw;
    if (soc >= 0) {
        if (s->soc_first < 0) s->soc_first = soc;
        s->soc_last = soc;
    }
    /* energie :
     * v41 — le 23/12 a demolit deux hypotheses de la v3 :
     *   1. un kw muet (0.0 "valide" menteur, ou -1) pendant que le SOC
     *      grimpe est une charge REELLE non mesuree (le 23/12 : 0.0 kW
     *      logues, SOC grimpant a ~87 kW equivalents) — le pas vaut
     *      dSOC x capacite, pas le trapeze a zero ;
     *   2. un trou > 180 s (daemon mort avec le contact) n'arrete pas la
     *      charge : 15.6 kWh ont ete injectes pendant celui du 23/12 —
     *      le trou se bridge par dSOC quand le SOC a monte. */
    if (s->prev_t >= 0 && t > s->prev_t) {
        double dt_h = (t - s->prev_t) / 3600.0;
        double dsoc = (soc >= 0 && s->prev_soc >= 0) ? soc - s->prev_soc
                                                     : -1.0;
        int64_t gapv = (s->lastv_t >= 0 && soc >= 0)
                       ? (int64_t)t - s->lastv_t : -1;
        if (gapv > 180) {
            /* v41 : premier SOC valide apres un trou — bridge depuis le
             * dernier SOC valide d'AVANT (l'echantillon de reprise a un
             * SOC a -1 le temps que le signal revienne, prouve le 20/12 ;
             * la paire qui enjambe le trou ne trapeze pas — sinon 5.4 kWh
             * d'un trou 240->499 s se reduisaient au trapeze d'une paire
             * de 30 s) */
            if (soc > s->lastv_soc)
                s->energy_kwh += (soc - s->lastv_soc) / 100.0 * SES_PACK_KWH;
        } else if (dt_h > 0.05) {
            if (dsoc > 0)
                s->energy_kwh += dsoc / 100.0 * SES_PACK_KWH;
        } else if (kw < SES_KW_TRUST_MIN && dsoc > 0.2) {
            s->energy_kwh += dsoc / 100.0 * SES_PACK_KWH;
        } else {
            if (kw >= 0 && s->prev_kw >= 0)
                s->energy_kwh += (s->prev_kw + kw) * 0.5 * dt_h;
            else if (kw >= 0)
                s->energy_kwh += kw * dt_h;
        }
    }
    s->prev_t = t;
    s->prev_kw = kw;
    if (soc >= 0) {
        s->prev_soc = soc;
        s->lastv_soc = soc;
        s->lastv_t = (int64_t)t;
    }
}

/* stream-scan a session file in 16 KB chunks; false if unreadable */
static bool ses_scan_file(const char *path, ses_scan_t *s)
{
    int f = open(path, O_RDONLY);
    if (f < 0) return false;
    memset(s, 0, sizeof(*s));
    s->kw_max = -1;
    s->soc_first = -1;
    s->soc_last = -1;
    s->prev_t = -1;
    s->prev_kw = -1;
    s->prev_soc = -1;
    s->lastv_soc = -1;
    s->lastv_t = -1;
    s->price_eur_kwh = -1;
    char line[160];
    size_t ll = 0;
    char chunk[16384];
    ssize_t r;
    while ((r = read(f, chunk, sizeof(chunk))) > 0) {
        for (ssize_t i = 0; i < r; i++) {
            if (chunk[i] == '\n' || ll >= sizeof(line) - 1) {
                line[ll] = '\0';
                ses_scan_line(line, s);
                ll = 0;
            } else {
                line[ll++] = chunk[i];
            }
        }
    }
    if (ll > 0) {
        line[ll] = '\0';
        ses_scan_line(line, s);
    }
    close(f);
    return true;
}

/* list session names sorted newest first; returns count */
static int ses_list_names(char names[][SES_NAME_MAX], int max)
{
    char dir[512];
    ses_dir_path(dir, sizeof(dir));
    DIR *dp = opendir(dir);
    if (!dp) return 0;
    int n = 0;
    struct dirent *de;
    while ((de = readdir(dp)) != NULL) {
        /* v39.2 : listing charge uniquement (les drive_ vivent ici aussi) */
        if (strncmp(de->d_name, "session_", 8) != 0) continue;
        if (!ses_valid_name(de->d_name)) continue;
        if (n < max) {
            snprintf(names[n], SES_NAME_MAX, "%.95s", de->d_name);
            n++;
        }
    }
    closedir(dp);
    for (int i = 0; i < n - 1; i++)
        for (int j = i + 1; j < n; j++)
            if (strcmp(names[i], names[j]) < 0) {
                char tmp[SES_NAME_MAX];
                snprintf(tmp, SES_NAME_MAX, "%s", names[i]);
                snprintf(names[i], SES_NAME_MAX, "%s", names[j]);
                snprintf(names[j], SES_NAME_MAX, "%s", tmp);
            }
    return n;
}

/* GET /sessions: metadata of the kept sessions, newest first */
static void ses_sessions_reply(int fd)
{
    static char out[32768];
    static char names[SES_LIST_MAX][SES_NAME_MAX];
    int n = ses_list_names(names, SES_LIST_MAX);
    size_t off = 0;
    int n2 = snprintf(out, sizeof(out), "{\"ok\":true,\"sessions\":[");
    if (n2 > 0) off = (size_t)n2;
    int emitted = 0;
    for (int i = 0; i < n && i < g_ses_keep; i++) {
        char path[640];
        ses_file_path(names[i], path, sizeof(path));
        ses_scan_t s;
        if (!ses_scan_file(path, &s)) continue;
        bool active = g_ses_active && strcmp(names[i], g_ses_file) == 0;
        double avg = s.last_rel > 0
                     ? s.energy_kwh / ((double)s.last_rel / 3600.0) : -1;
        int n3 = snprintf(out + off, sizeof(out) - off,
                          "%s{\"file\":\"%s\",\"active\":%s,"
                          "\"start_epoch_ms\":%lld,\"duration_s\":%lld,"
                          "\"samples\":%d,\"kw_max\":%.1f,"
                          "\"energy_kwh\":%.2f,\"avg_kw\":%.1f,"
                          "\"soc_start\":%.1f,\"soc_end\":%.1f,"
                          "\"price_eur_kwh\":%.2f}",
                          emitted ? "," : "", names[i],
                          active ? "true" : "false",
                          (long long)s.start, (long long)s.last_rel,
                          s.samples, s.kw_max, s.energy_kwh, avg,
                          s.soc_first, s.soc_last, s.price_eur_kwh);
        if (n3 <= 0 || (size_t)n3 >= sizeof(out) - off) break;
        off += (size_t)n3;
        emitted++;
    }
    n2 = snprintf(out + off, sizeof(out) - off, "],\"count\":%d}\n", emitted);
    if (n2 > 0 && (size_t)n2 < sizeof(out) - off) off += (size_t)n2;
    http_reply_raw(fd, 200, out, off);
}

/* GET /history[?file=session_...csv]: one session as JSON for the replay.
 * Without a file parameter, the most recent session is served. */
static void ses_history_reply(int fd, const char *want_file)
{
    char name[SES_NAME_MAX] = "";
    if (want_file) {
        /* v39.2 : ce endpoint ne sert que des fichiers session_ (les
         * trajets passent par /drivehistory) */
        if (!ses_valid_name(want_file) ||
            strncmp(want_file, "session_", 8) != 0) {
            http_reply_raw(fd, 400,
                           "{\"ok\":false,\"error\":\"bad session file\"}\n",
                           strlen("{\"ok\":false,\"error\":\"bad session "
                                  "file\"}\n"));
            return;
        }
        snprintf(name, sizeof(name), "%s", want_file);
    } else {
        static char names[1][SES_NAME_MAX];
        if (ses_list_names(names, 1) < 1) {
            http_reply_raw(fd, 200,
                           "{\"ok\":true,\"exists\":false,\"samples\":[]}\n",
                           strlen("{\"ok\":true,\"exists\":false,"
                                  "\"samples\":[]}\n"));
            return;
        }
        snprintf(name, sizeof(name), "%s", names[0]);
    }

    char path[640];
    ses_file_path(name, path, sizeof(path));
    int f = open(path, O_RDONLY);
    if (f < 0) {
        http_reply_raw(fd, 200,
                       "{\"ok\":true,\"exists\":false,\"samples\":[]}\n",
                       strlen("{\"ok\":true,\"exists\":false,"
                              "\"samples\":[]}\n"));
        return;
    }
    struct stat st;
    if (fstat(f, &st) != 0 || st.st_size <= 0 ||
        st.st_size > 4LL * 1024 * 1024) {
        close(f);
        http_reply_raw(fd, 500,
                       "{\"ok\":false,\"error\":\"session file unreadable\"}\n",
                       strlen("{\"ok\":false,\"error\":\"session file "
                              "unreadable\"}\n"));
        return;
    }
    size_t sz = (size_t)st.st_size;
    char *csv = malloc(sz + 1);
    if (!csv) {
        close(f);
        http_reply_raw(fd, 500,
                       "{\"ok\":false,\"error\":\"out of memory\"}\n",
                       strlen("{\"ok\":false,\"error\":\"out of memory\"}\n"));
        return;
    }
    size_t got = 0;
    while (got < sz) {
        ssize_t r = read(f, csv + got, sz - got);
        if (r <= 0) break;
        got += (size_t)r;
    }
    close(f);
    csv[got] = '\0';

    size_t cap = sz * 3 + 1024;
    char *out = malloc(cap);
    if (!out) {
        free(csv);
        http_reply_raw(fd, 500,
                       "{\"ok\":false,\"error\":\"out of memory\"}\n",
                       strlen("{\"ok\":false,\"error\":\"out of memory\"}\n"));
        return;
    }

    bool st_active = false;
    int64_t st_start = 0, st_last = 0;
    double st_soc_unused = -1.0;
    char st_file[SES_NAME_MAX] = "";
    (void)ses_read_state(&st_active, &st_start, &st_last, &st_soc_unused,
                         st_file, sizeof(st_file));

    /* v3 : resume de la session (box session + cout du rejeu) */
    ses_scan_t sc;
    memset(&sc, 0, sizeof(sc));
    sc.kw_max = -1;
    sc.soc_first = -1;
    sc.soc_last = -1;
    sc.prev_t = -1;
    sc.prev_kw = -1;
    sc.prev_soc = -1;
    sc.lastv_soc = -1;
    sc.lastv_t = -1;
    sc.price_eur_kwh = -1;

    size_t off = 0;
    int emitted = 0;
    char *p = csv;
    while (p && *p) {
        char *nl = strchr(p, '\n');
        size_t linelen = nl ? (size_t)(nl - p) : strlen(p);
        /* 160 : l'en-tete v4 (avec out_temp_c) fait ~128 caracteres */
        if (linelen > 0 && linelen < 160) {
            char line[160];
            memcpy(line, p, linelen);
            line[linelen] = '\0';
            if (line[0] == '#') {
                long long hstart = 0;
                if (sscanf(line,
                           "# battmon-session v%*d start_epoch_ms=%lld",
                           &hstart) == 1) {
                    /* for the state's current file, the state start wins
                     * (resume keeps the original session start); for any
                     * other replayed file, the header is the truth */
                    if (strcmp(name, st_file) != 0 || st_start <= 0)
                        st_start = hstart;
                }
                /* v4 : prix archive dans l'en-tete */
                {
                    const char *pk = strstr(line, "price_eur_kwh=");
                    if (pk) {
                        double pv = strtod(pk + 14, NULL);
                        if (isfinite(pv) && pv >= 0 && pv <= 9.99)
                            sc.price_eur_kwh = pv;
                    }
                }
            } else {
                /* v6 : 5e champ optionnel out_temp_c (-1.0 sur les
                 * sessions v3 sans colonne) ; v41 : 6e champ kw_src
                 * (0 = mesure, 1 = reconstruit dSOC) — les fichiers v4
                 * et avant n'en ont pas, src reste a 0 */
                double t = -1, soc = -1, kw = -1, temp = -1, ext = -1.0;
                int src = 0;
                int nf = sscanf(line, "%lf,%lf,%lf,%lf,%lf,%d",
                                &t, &soc, &kw, &temp, &ext, &src);
                if (nf >= 4 && t >= 0) {
                    if (nf < 5) ext = -1.0;
                    if (nf < 6) src = 0;
                    ses_scan_line(line, &sc);
                    int n4 = snprintf(out + off, cap - off,
                                      "%s[%d.0,%.1f,%.1f,%.1f,%.1f,%d]",
                                      emitted ? "," : "",
                                      (int)t, soc, kw, temp, ext, src);
                    if (n4 <= 0 || (size_t)n4 >= cap - off) break;
                    off += (size_t)n4;
                    emitted++;
                }
            }
        }
        p = nl ? nl + 1 : NULL;
    }
    free(csv);

    int64_t start = st_start;
    {
        double avg = sc.last_rel > 0
                     ? sc.energy_kwh / ((double)sc.last_rel / 3600.0) : -1;
        int n5 = snprintf(out + off, cap - off,
                          "],\"count\":%d,"
                          "\"duration_s\":%lld,\"kw_max\":%.1f,"
                          "\"energy_kwh\":%.2f,\"avg_kw\":%.1f,"
                          "\"soc_start\":%.1f,\"soc_end\":%.1f,"
                          "\"price_eur_kwh\":%.2f}\n",
                          emitted,
                          (long long)sc.last_rel, sc.kw_max,
                          sc.energy_kwh, avg, sc.soc_first, sc.soc_last,
                          sc.price_eur_kwh);
        if (n5 > 0 && (size_t)n5 < cap - off) off += (size_t)n5;
    }

    /* prepend the fixed head; samples array started as "[" */
    const char *head_fmt =
        "{\"ok\":true,\"exists\":true,\"file\":\"%s\",\"active\":%s,"
        "\"capped\":%s,\"start_epoch_ms\":%lld,\"sample_interval_s\":%d,"
        "\"samples\":[";
    char *full = malloc(off + 1024);
    if (!full) {
        free(out);
        http_reply_raw(fd, 500,
                       "{\"ok\":false,\"error\":\"out of memory\"}\n",
                       strlen("{\"ok\":false,\"error\":\"out of memory\"}\n"));
        return;
    }
    int hn = snprintf(full, off + 1024, head_fmt,
                      name,
                      (g_ses_active && strcmp(name, g_ses_file) == 0) ? "true"
                                                                      : "false",
                      g_ses_capped ? "true" : "false",
                      (long long)start, (int)(SES_SAMPLE_MS / 1000));
    if (hn > 0) {
        memcpy(full + hn, out, off);
        http_reply_raw(fd, 200, full, (size_t)hn + off);
    }
    free(full);
    free(out);
}

static void http_handle(int fd)
{
    char req[2048];
    ssize_t n = read(fd, req, sizeof(req) - 1);
    if (n <= 0) { close(fd); return; }
    req[n] = '\0';

    char method[8] = {0};
    char path[128] = {0};
    if (sscanf(req, "%7s %127s", method, path) != 2) {
        http_reply(fd, 400, "{\"ok\":false,\"error\":\"bad request\"}\n");
        close(fd);
        return;
    }

    char *query = NULL;
    char *q = strchr(path, '?');
    if (q) {
        *q = '\0';
        query = q + 1;
    }

    char body[16384];
    const char *reply_body = body;
    int code = 200;

    if (!strcmp(method, "GET") && !strcmp(path, "/health")) {
        snprintf(body, sizeof(body), "{\"ok\":true}\n");
    } else if (!strcmp(method, "GET") && !strcmp(path, "/status")) {
        build_status(body, sizeof(body));
    } else if (!strcmp(method, "GET") && !strcmp(path, "/model")) {
        stats_model_json(body, sizeof(body));
    } else if (!strcmp(method, "GET") && !strcmp(path, "/stats")) {
        stats_status_json(body, sizeof(body));
    } else if (!strcmp(method, "GET") && !strcmp(path, "/history")) {
        char f[96] = "";
        bool want = query_get(query, "file", f, sizeof(f));
        ses_history_reply(fd, want ? f : NULL);
        close(fd);
        return;
    } else if (!strcmp(method, "GET") && !strcmp(path, "/sessions")) {
        ses_sessions_reply(fd);
        close(fd);
        return;
    } else if (!strcmp(method, "GET") && !strcmp(path, "/drivesessions")) {
        drv_sessions_reply(fd);
        close(fd);
        return;
    } else if (!strcmp(method, "GET") && !strcmp(path, "/drivehistory")) {
        char f[96] = "";
        bool want = query_get(query, "file", f, sizeof(f));
        drv_history_reply(fd, want ? f : NULL);
        close(fd);
        return;
    } else if (!strcmp(method, "GET") && !strcmp(path, "/price")) {
        /* v4 : prix du kWh pousse par la page, archive dans les sessions */
        char v[32];
        if (query_get(query, "v", v, sizeof(v))) {
            double p = strtod(v, NULL);
            if (isfinite(p) && p >= 0 && p <= 9.99) {
                g_price_eur_kwh = p;
                price_save();
            }
        }
        snprintf(body, sizeof(body),
                 "{\"ok\":true,\"price_eur_kwh\":%.2f}\n",
                 g_price_eur_kwh);
    } else if (!strcmp(method, "GET") && !strcmp(path, "/clear")) {
        ses_clear();
        drive_clear();
        snprintf(body, sizeof(body), "{\"ok\":true}\n");
    } else if (!strcmp(method, "POST") && !strcmp(path, "/env")) {
        char v[64];
        bool av = query_get(query, "ambient_c", v, sizeof(v));
        double ac = av ? strtod(v, NULL) : 0.0;
        bool hv = query_get(query, "heat_w", v, sizeof(v));
        double hw = hv ? strtod(v, NULL) : 0.0;
        if (av && (!isfinite(ac) || ac < -50 || ac > 60)) av = false;
        if (hv && (!isfinite(hw) || hw < -1000 || hw > 20000)) hv = false;
        g_env_ambient_valid = av;
        g_env_ambient_c = ac;
        g_env_heat_valid = hv;
        g_env_heat_w = hw;
        g_env_ms = now_ms();
        stats_set_env(ac, av, hw, hv, g_env_ms);
        snprintf(body, sizeof(body), "{\"ok\":true}\n");
    } else if (!strcmp(method, "POST") && !strcmp(path, "/drive/start")) {
        /* v40 : session de route manuelle (bouton de la page) — ouvre tout
         * de suite ; close rules assouplies : ni le P ni le filtre
         * manoeuvres ne la ferment, c'est le conducteur qui decide.
         * v41 : spec du proprietaire — un appui TUE la session en cours a
         * l'instant t et repart de zero (pas de refus "already active") ;
         * le fichier clos reste historise, un neuf s'ouvre aussitot. */
        if (g_drv_active)
            drv_end_session("restarted by user");
        drv_new_session(now_ms(), true);
        snprintf(body, sizeof(body),
                 "{\"ok\":true,\"manual\":true,\"file\":\"%s\"}\n",
                 g_drv_file);
    } else if (!strcmp(method, "POST") && !strcmp(path, "/drive/stop")) {
        if (!g_drv_active) {
            snprintf(body, sizeof(body),
                     "{\"ok\":false,\"error\":\"no active session\"}\n");
        } else {
            drv_end_session("stopped by user");
            snprintf(body, sizeof(body), "{\"ok\":true}\n");
        }
    } else if (!strcmp(method, "POST") && !strcmp(path, "/session/delete")) {
        /* v42 : suppression manuelle d'une ligne du menu rejeu (la croix
         * par ligne, confirmee a l'ecran).  Le fichier n'est JAMAIS
         * detruit : il part en g_ses_dir/backup/ (reversible, convention
         * de la maison, suffixe horodate si collision) ; une session
         * ACTIVE est refusee (409) — on ne coupe pas le log en cours. */
        char f[SES_NAME_MAX] = "";
        if (!query_get(query, "file", f, sizeof(f)) || !ses_valid_name(f) ||
            (strncmp(f, "session_", 8) != 0 && strncmp(f, "drive_", 6) != 0)) {
            code = 400;
            snprintf(body, sizeof(body),
                     "{\"ok\":false,\"error\":\"bad file\"}\n");
        } else if ((g_ses_active && !strcmp(f, g_ses_file)) ||
                   (g_drv_active && !strcmp(f, g_drv_file))) {
            code = 409;
            snprintf(body, sizeof(body),
                     "{\"ok\":false,\"error\":\"session active\"}\n");
        } else {
            char src[640], dst[720], bdir[560];
            ses_file_path(f, src, sizeof(src));
            struct stat st;
            if (stat(src, &st) != 0) {
                code = 404;
                snprintf(body, sizeof(body),
                         "{\"ok\":false,\"error\":\"no such file\"}\n");
            } else {
                snprintf(bdir, sizeof(bdir), "%s/backup", g_ses_dir);
                (void)mkdir(bdir, 0755);
                snprintf(dst, sizeof(dst), "%s/%s", bdir, f);
                if (access(dst, F_OK) == 0)
                    snprintf(dst, sizeof(dst), "%s/%ld.%s",
                             bdir, (long)time(NULL), f);
                if (rename(src, dst) == 0) {
                    snprintf(body, sizeof(body),
                             "{\"ok\":true,\"archived\":true}\n");
                    fprintf(stderr, "battery_daemon: session %s archived "
                            "to %s (deleted by user)\n", f, dst);
                    fflush(stderr);
                } else {
                    code = 500;
                    snprintf(body, sizeof(body),
                             "{\"ok\":false,\"error\":\"rename failed\"}\n");
                }
            }
        }
    } else if (!strcmp(method, "POST") && !strcmp(path, "/stats/export")) {
        if (g_stats_export_pid > 0) {
            snprintf(body, sizeof(body),
                     "{\"ok\":true,\"state\":\"saving\"}\n");
        } else {
            char usb[512];
            if (!find_usb_dir(usb, sizeof(usb))) {
                code = 409;
                snprintf(g_stats_export_state, sizeof(g_stats_export_state),
                         "error");
                snprintf(g_stats_export_message,
                         sizeof(g_stats_export_message), "no USB mount");
                snprintf(body, sizeof(body),
                         "{\"ok\":false,\"error\":\"no USB mount\"}\n");
            } else if (start_stats_export(usb, fd) < 0) {
                code = 500;
                snprintf(body, sizeof(body),
                         "{\"ok\":false,\"error\":\"%s\"}\n",
                         g_stats_export_message);
            } else {
                snprintf(body, sizeof(body),
                         "{\"ok\":true,\"state\":\"saving\"}\n");
            }
        }
    } else if (!strcmp(method, "GET") && !strcmp(path, "/logs")) {
        char src[64] = "";
        char sd[512];
        status_dir(sd, sizeof(sd));
        char logpath[768];
        if (query_get(query, "source", src, sizeof(src)) &&
            !strcmp(src, "install"))
            snprintf(logpath, sizeof(logpath), "%s/install.log", sd);
        else if (!strcmp(src, "restore"))
            snprintf(logpath, sizeof(logpath), "%s/restore.log", sd);
        else
            snprintf(logpath, sizeof(logpath), "%s/daemon.log", sd);
        static char logbuf[16385];
        static char logesc[32769];
        static char logbody[32800];
        if (read_tail_file(logpath, logbuf, sizeof(logbuf)) < 0)
            logbuf[0] = '\0';
        json_escape(logesc, sizeof(logesc), logbuf);
        snprintf(logbody, sizeof(logbody), "{\"ok\":true,\"log\":\"%s\"}\n", logesc);
        reply_body = logbody;
    } else if (!strcmp(method, "POST") && !strcmp(path, "/logs/dump")) {
        request_dump("manual", true);
        if (!strcmp(g_dump_state, "saving")) {
            code = 202;
            snprintf(body, sizeof(body),
                     "{\"ok\":true,\"queued\":true,\"message\":\"%s\"}\n",
                     g_dump_message);
        } else {
            code = 409;
            snprintf(body, sizeof(body),
                     "{\"ok\":false,\"error\":\"%s\"}\n",
                     g_dump_message[0] ? g_dump_message : "log dump failed");
        }
    } else if (!strcmp(method, "POST") && !strcmp(path, "/start")) {
        if (request_start() == 0) {
            snprintf(body, sizeof(body), "{\"ok\":true,\"state\":\"%s\"}\n", state_name());
        } else {
            code = 409;
            snprintf(body, sizeof(body),
                     "{\"ok\":false,\"error\":\"blocked\",\"reason\":\"%s\"}\n",
                     blocked_reason());
        }
    } else if (!strcmp(method, "POST") && !strcmp(path, "/stop")) {
        request_stop();
        snprintf(body, sizeof(body), "{\"ok\":true,\"state\":\"%s\"}\n", state_name());
    } else if (!strcmp(method, "POST") && !strcmp(path, "/dash/on")) {
        g_dash_override = true;
        g_display_next_ms = 0;
        snprintf(body, sizeof(body), "{\"ok\":true,\"dash\":true}\n");
    } else if (!strcmp(method, "POST") && !strcmp(path, "/dash/off")) {
        g_dash_override = false;
        snprintf(body, sizeof(body), "{\"ok\":true,\"dash\":false}\n");
    } else if (!strcmp(method, "POST") &&
               (!strcmp(path, "/chargedoor/open") ||
                !strcmp(path, "/chargedoor/close") ||
                !strcmp(path, "/chargedoor/toggle"))) {
        int target;
        if (!strcmp(path, "/chargedoor/open")) {
            target = DOOR_STATE_OPEN;
        } else if (!strcmp(path, "/chargedoor/close")) {
            target = DOOR_STATE_CLOSED;
        } else {
            target = (door_state_fresh() && g_door_state == DOOR_STATE_OPEN)
                     ? DOOR_STATE_CLOSED : DOOR_STATE_OPEN;
        }
        const char *why = door_block_reason();
        if (why[0]) {
            snprintf(g_door_msg, sizeof(g_door_msg), "%s", why);
            code = 409;
            snprintf(body, sizeof(body),
                     "{\"ok\":false,\"error\":\"blocked\",\"reason\":\"%s\","
                     "\"door\":\"%s\"}\n", why, door_state_name());
        } else if (request_chargedoor(target) == 0) {
            snprintf(body, sizeof(body),
                     "{\"ok\":true,\"door\":\"%s\",\"state\":\"%s\"}\n",
                     g_door_msg, door_state_name());
        } else {
            code = 409;
            snprintf(body, sizeof(body),
                     "{\"ok\":false,\"error\":\"blocked\",\"reason\":\"%s\","
                     "\"door\":\"%s\"}\n", g_door_msg, door_state_name());
        }
    } else {
        code = 404;
        snprintf(body, sizeof(body), "{\"ok\":false,\"error\":\"not found\"}\n");
    }

    http_reply(fd, code, reply_body);
    close(fd);
}

/* ---------------- main ---------------- */

typedef struct {
    uint32_t id;
    uint64_t count;
    uint8_t last[8];
} sniff_stat_t;

static void sniff_bus(int seconds)
{
    sniff_stat_t stats[64];
    int n = 0;
    int64_t until = now_ms() + (int64_t)seconds * 1000;
    while (now_ms() < until) {
        struct pollfd pfd = {.fd = g_can_fd, .events = POLLIN};
        poll(&pfd, 1, 100);
        if (!(pfd.revents & POLLIN)) continue;
        struct can_frame f;
        while (read(g_can_fd, &f, sizeof(f)) == (ssize_t)sizeof(f)) {
            uint32_t id = f.can_id & CAN_SFF_MASK;
            int i;
            for (i = 0; i < n; i++) if (stats[i].id == id) break;
            if (i == n) {
                if (n >= (int)(sizeof(stats) / sizeof(stats[0]))) continue;
                stats[n].id = id;
                stats[n].count = 0;
                n++;
            }
            stats[i].count++;
            memcpy(stats[i].last, f.data, 8);
        }
    }
    for (int i = 1; i < n; i++) {
        for (int j = i; j > 0 && stats[j].count > stats[j - 1].count; j--) {
            sniff_stat_t tmp = stats[j];
            stats[j] = stats[j - 1];
            stats[j - 1] = tmp;
        }
    }
    printf("SNIFF %s %d s, %d ids\n", g_iface, seconds, n);
    for (int i = 0; i < n; i++) {
        printf("0x%03X %llu %02X %02X %02X %02X %02X %02X %02X %02X\n",
               stats[i].id, (unsigned long long)stats[i].count,
               stats[i].last[0], stats[i].last[1], stats[i].last[2],
               stats[i].last[3], stats[i].last[4], stats[i].last[5],
               stats[i].last[6], stats[i].last[7]);
    }
    fflush(stdout);
}

static int micom_check(void)
{
    char out[8192];
    int rc = run_capture(out, sizeof(out),
        "dbus-send --system --print-reply --dest=org.freedesktop.DBus "
        "/org/freedesktop/DBus org.freedesktop.DBus.ListNames", 3000);
    printf("list_names_rc=%d\n%s\n", rc, out);
    bool owned = strstr(out, "com.lge.car.micom") != NULL;
    printf("micom_owned=%s\n", owned ? "yes" : "no");

    if (owned) {
        rc = run_capture(out, sizeof(out),
            "dbus-send --system --print-reply --dest=org.freedesktop.DBus "
            "/org/freedesktop/DBus org.freedesktop.DBus.GetConnectionUnixProcessID "
            "string:com.lge.car.micom", 3000);
        printf("pid_reply_rc=%d\n%s\n", rc, out);
        char *p = strstr(out, "uint32");
        if (p) {
            unsigned pid = (unsigned)strtoul(p + 6, NULL, 10);
            char path[64], exe[512];
            snprintf(path, sizeof(path), "/proc/%u/exe", pid);
            ssize_t n = readlink(path, exe, sizeof(exe) - 1);
            printf("micom_pid=%u\n", pid);
            if (n > 0) {
                exe[n] = '\0';
                printf("micom_exe=%s\n", exe);
            }
        }
    }

    char self[512];
    ssize_t n = readlink("/proc/self/exe", self, sizeof(self) - 1);
    if (n > 0) {
        self[n] = '\0';
        const char *slash = strrchr(self, '/');
        printf("self_exe=%s\nself_name=%s\n", self,
               slash ? slash + 1 : self);
    }
    return owned ? 0 : 1;
}

static int micom_test(void)
{
    char binq[700];
    shq(binq, sizeof(binq), g_micom_bin);
    char cmd[1400];
    snprintf(cmd, sizeof(cmd),
        "%s --system --type=method_call --print-reply --reply-timeout=500 "
        "--dest=com.lge.car.micom /Can com.lge.car.micom.can.SetCANMicomRecv "
        "array:byte:0x04,0xe8,0x08,0x00,0x00,0x00,0x00,0x01,0x00,0x01,0x00",
        binq);
    char out[8192];
    int rc = run_capture(out, sizeof(out), cmd, 3000);
    printf("micom_test helper=%s rc=%d\n%s\n", g_micom_name, rc, out);
    return rc == 0 ? 0 : 1;
}

static void usage(const char *argv0)
{
    fprintf(stderr,
            "usage: %s [--iface can0] [--port 8088] [--status-file PATH]"
            " [--micom-send PATH] [--micom-bin PATH]\n"
            "       %s [--temp-byte 2|4] [--temp-hold-ms N]"
            " [--session-bus-file PATH]\n"
            "       %s [--dbus-monitor PATH] [--no-session-monitor]"
            " [--retry-ms N] [--started-timeout-ms N]"
            " [--stats-iface IFACE] [--stats-dir DIR] [--curve-dir DIR]\n"
            "       %s [--smack] [--micom-check] [--micom-test] [--version]\n"
            "       %s --dump-logs [--usb DIR] [--reason TEXT]"
            " [--status-file PATH]\n"
            "       %s --start|--stop|--dash-on|--dash-off|"
            "--door-open|--door-close|--door-toggle|--status|--sniff [seconds]\n",
            argv0, argv0, argv0, argv0, argv0, argv0);
}

int main(int argc, char **argv)
{
    int port = HTTP_PORT;
    bool one_shot = false;
    bool smack_info = false;
    bool dump_mode = false;
    bool micom_check_flag = false;
    bool micom_test_mode = false;
    const char *dump_usb = NULL;
    const char *dump_reason = "manual";
    enum { OS_NONE, OS_START, OS_STOP, OS_DASH_ON, OS_DASH_OFF,
           OS_DOOR_OPEN, OS_DOOR_CLOSE, OS_DOOR_TOGGLE, OS_STATUS,
           OS_SNIFF } op = OS_NONE;

    for (int i = 1; i < argc; i++) {
        if (!strcmp(argv[i], "--iface") && i + 1 < argc) g_iface = argv[++i];
        else if (!strcmp(argv[i], "--port") && i + 1 < argc) port = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--status-file") && i + 1 < argc) g_status_path = argv[++i];
        else if (!strcmp(argv[i], "--micom-send") && i + 1 < argc) g_micom_send = argv[++i];
        else if (!strcmp(argv[i], "--micom-bin") && i + 1 < argc) g_micom_bin = argv[++i];
        else if (!strcmp(argv[i], "--dbus-send") && i + 1 < argc) g_micom_send = argv[++i];
        else if (!strcmp(argv[i], "--temp-byte") && i + 1 < argc)
            g_temp_byte = (atoi(argv[++i]) == 4) ? 4 : 2;
        else if (!strcmp(argv[i], "--temp-hold-ms") && i + 1 < argc)
            g_temp_hold_opt_ms = atoll(argv[++i]);
        else if (!strcmp(argv[i], "--micom-check")) micom_check_flag = true;
        else if (!strcmp(argv[i], "--micom-test")) micom_test_mode = true;
        else if (!strcmp(argv[i], "--session-bus-file") && i + 1 < argc) g_session_bus_file = argv[++i];
        else if (!strcmp(argv[i], "--dbus-monitor") && i + 1 < argc) g_dbus_monitor = argv[++i];
        else if (!strcmp(argv[i], "--stats-iface") && i + 1 < argc) g_stats_iface = argv[++i];
        else if (!strcmp(argv[i], "--stats-dir") && i + 1 < argc) g_stats_dir = argv[++i];
        else if (!strcmp(argv[i], "--session-dir") && i + 1 < argc) g_ses_dir = argv[++i];
        else if (!strcmp(argv[i], "--session-keep") && i + 1 < argc) g_ses_keep = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--curve-dir") && i + 1 < argc) g_curve_dir = argv[++i];
        else if (!strcmp(argv[i], "--no-session-monitor")) g_session_bus_file = "";
        else if (!strcmp(argv[i], "--retry-ms") && i + 1 < argc) {
            g_start_retry_ms = atoll(argv[++i]);
            g_stop_retry_ms = g_start_retry_ms;
        }
        else if (!strcmp(argv[i], "--started-timeout-ms") && i + 1 < argc) g_started_timeout_ms = atoll(argv[++i]);
        else if (!strcmp(argv[i], "--smack")) smack_info = true;
        else if (!strcmp(argv[i], "--dump-logs")) dump_mode = true;
        else if (!strcmp(argv[i], "--usb") && i + 1 < argc) dump_usb = argv[++i];
        else if (!strcmp(argv[i], "--reason") && i + 1 < argc) dump_reason = argv[++i];
        else if (!strcmp(argv[i], "--version") || !strcmp(argv[i], "-v")) {
            printf("battery_daemon %s\n", BATTERY_DAEMON_VERSION);
            return 0;
        }
        else if (!strcmp(argv[i], "--start")) { op = OS_START; one_shot = true; }
        else if (!strcmp(argv[i], "--stop")) { op = OS_STOP; one_shot = true; }
        else if (!strcmp(argv[i], "--dash-on")) { op = OS_DASH_ON; one_shot = true; }
        else if (!strcmp(argv[i], "--dash-off")) { op = OS_DASH_OFF; one_shot = true; }
        else if (!strcmp(argv[i], "--door-open")) { op = OS_DOOR_OPEN; one_shot = true; }
        else if (!strcmp(argv[i], "--door-close")) { op = OS_DOOR_CLOSE; one_shot = true; }
        else if (!strcmp(argv[i], "--door-toggle")) { op = OS_DOOR_TOGGLE; one_shot = true; }
        else if (!strcmp(argv[i], "--status")) { op = OS_STATUS; one_shot = true; }
        else if (!strcmp(argv[i], "--sniff")) {
            op = OS_SNIFF; one_shot = true; g_sniff = true;
            if (i + 1 < argc && argv[i + 1][0] != '-') g_sniff_seconds = atoi(argv[++i]);
        }
        else if (!strcmp(argv[i], "--help") || !strcmp(argv[i], "-h")) { usage(argv[0]); return 0; }
    }

    init_smack_diag();
    if (smack_info) {
        printf("smack=%s\nexpected=%s\nok=%s\nsend=%s\nmonitor=%s\n",
               g_smack, g_smack_expected[0] ? g_smack_expected : "",
               g_smack_ok ? "true" : "false",
               g_smack_send, g_smack_monitor);
        return 0;
    }
    if (dump_mode) {
        bool ok = dump_logs_to_usb(dump_usb, dump_reason);
        return ok ? 0 : 1;
    }
    if (micom_check_flag)
        return micom_check();
    if (micom_test_mode)
        return micom_test();

    signal(SIGINT, on_signal);
    signal(SIGTERM, on_signal);
    signal(SIGPIPE, SIG_IGN);

    price_load();

    g_can_fd = can_open(g_iface, !g_sniff);
    if (g_can_fd < 0) {
        fprintf(stderr, "battery_daemon: cannot open %s\n", g_iface);
        return 1;
    }

    if (op == OS_SNIFF) {
        sniff_bus(g_sniff_seconds);
        close(g_can_fd);
        return 0;
    }

    if (one_shot) {
        bool door_op = (op == OS_DOOR_OPEN || op == OS_DOOR_CLOSE || op == OS_DOOR_TOGGLE);
        if (door_op) {
            /* On a live bus the cable frame arrives continuously.  Wait
             * briefly so the CLI sees the latest observed-cable gate. */
            int64_t wait_until = now_ms() + 2000;
            while (now_ms() < wait_until && !g_cable_known) {
                struct pollfd pfd = {.fd = g_can_fd, .events = POLLIN};
                poll(&pfd, 1, 50);
                if (pfd.revents & POLLIN) {
                    struct can_frame f;
                    if (read(g_can_fd, &f, sizeof(f)) == (ssize_t)sizeof(f)) handle_frame(&f);
                }
                reap_children();
            }
        }
        switch (op) {
        case OS_START: request_start(); break;
        case OS_STOP: request_stop(); break;
        case OS_DASH_ON: g_dash_override = true; g_display_next_ms = 0; break;
        case OS_DASH_OFF: g_dash_override = false; break;
        case OS_DOOR_OPEN: request_chargedoor(DOOR_STATE_OPEN); break;
        case OS_DOOR_CLOSE: request_chargedoor(DOOR_STATE_CLOSED); break;
        case OS_DOOR_TOGGLE:
            request_chargedoor((door_state_fresh() && g_door_state == DOOR_STATE_OPEN)
                               ? DOOR_STATE_CLOSED : DOOR_STATE_OPEN);
            break;
        default: break;
        }
        /* Give a burst or a door movement a chance to complete. */
        int64_t until = now_ms() + (door_op ? 5000 :
                                    (op == OS_START || op == OS_STOP ? 1200 : 100));
        while (now_ms() < until) {
            struct pollfd pfd = {.fd = g_can_fd, .events = POLLIN};
            poll(&pfd, 1, 50);
            if (pfd.revents & POLLIN) {
                struct can_frame f;
                if (read(g_can_fd, &f, sizeof(f)) == (ssize_t)sizeof(f)) handle_frame(&f);
            }
            reap_children();
            int64_t tick_now = now_ms();
            tick_burst(tick_now);
            tick_state(tick_now);
            tick_chargedoor(tick_now);
            tick_nav_override(tick_now);
            tick_cache(tick_now);
        }
        char buf[8192];
        build_status(buf, sizeof(buf));
        fputs(buf, stdout);
        close(g_can_fd);
        return 0;
    }

    int srv = socket(AF_INET, SOCK_STREAM, 0);
    if (srv < 0) { perror("socket"); close(g_can_fd); return 1; }
    fcntl(srv, F_SETFD, FD_CLOEXEC);
    int one = 1;
    setsockopt(srv, SOL_SOCKET, SO_REUSEADDR, &one, sizeof(one));
    struct sockaddr_in sa;
    memset(&sa, 0, sizeof(sa));
    sa.sin_family = AF_INET;
    sa.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    sa.sin_port = htons((uint16_t)port);
    if (bind(srv, (struct sockaddr *)&sa, sizeof(sa)) < 0) {
        perror("bind(http)");
        close(srv); close(g_can_fd);
        return 1;
    }
    if (listen(srv, 8) < 0) {
        perror("listen");
        close(srv); close(g_can_fd);
        return 1;
    }

    mkdir("/rw_data", 0755);
    mkdir("/rw_data/battery", 0755);
    if (g_stats_iface[0] && strcmp(g_stats_iface, g_iface) != 0) {
        g_stats_fd = can_open(g_stats_iface, true);
        if (g_stats_fd < 0)
            fprintf(stderr, "battery_daemon: stats iface %s unavailable\n",
                    g_stats_iface);
        else {
            /* v39.1 (mesure a bord 23/12) : le trafic I-CAN reel vit sur le
             * bus stats (can1) — 0x1AB vitesse (salves ~1 Hz), 0x253
             * traction (~2 Hz) et 0x30E y ont ete vus ; can0 ne porte que
             * les copies cache du micom.  Les copies 0x2FC/0x2AD/0x036 de
             * can1 restent filtrees dehors (meme ID, etat principal). */
            struct can_filter sf[3] = {
                {ID_CHARGE_POWER, CAN_SFF_MASK},
                {ID_SPEED,        CAN_SFF_MASK},
                {ID_DRIVE_PWR,    CAN_SFF_MASK}
            };
            if (setsockopt(g_stats_fd, SOL_CAN_RAW, CAN_RAW_FILTER, &sf,
                           sizeof(sf)) < 0) {
                perror("setsockopt(stats CAN_RAW_FILTER)");
                close(g_stats_fd);
                g_stats_fd = -1;
            }
        }
    }
    stats_set_curve_dir(g_curve_dir);
    stats_init(g_stats_dir);

    fprintf(stderr, "battery_daemon: v%s, %s, http 127.0.0.1:%d\n",
            BATTERY_DAEMON_VERSION, g_iface, port);
    fflush(stderr);

    int64_t last_status_write = 0;
    int64_t last_log_cap = 0;
    char last_status_sig[2048] = "";
    while (!g_stop) {
        struct pollfd pfd[4] = {
            {.fd = g_can_fd, .events = POLLIN},
            {.fd = srv, .events = POLLIN},
            {.fd = g_mon_fd, .events = POLLIN},
            {.fd = g_stats_fd, .events = POLLIN},
        };
        int nfds = 2;
        if (g_mon_fd >= 0) nfds = 3;
        if (g_stats_fd >= 0) nfds = 4;
        int pr = poll(pfd, nfds, 50);
        int64_t now = now_ms();

        if (pr > 0) {
            if (pfd[0].revents & POLLIN) {
                struct can_frame f;
                while (read(g_can_fd, &f, sizeof(f)) == (ssize_t)sizeof(f)) {
                    handle_frame(&f);
                }
            }
            if (g_stats_fd >= 0 && (pfd[3].revents & POLLIN)) {
                struct can_frame f;
                while (read(g_stats_fd, &f, sizeof(f)) == (ssize_t)sizeof(f)) {
                    handle_frame(&f);
                }
            }
            if (pfd[1].revents & POLLIN) {
                int c = accept(srv, NULL, NULL);
                if (c >= 0) {
                    fcntl(c, F_SETFD, FD_CLOEXEC);
                    struct timeval tv = {.tv_sec = 1, .tv_usec = 0};
                    setsockopt(c, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof(tv));
                    http_handle(c);
                }
            }
        }

        reap_children();
        monitor_tick();
        tick_burst(now);
        tick_state(now);
        tick_display(now);
        tick_nav_override(now);
        tick_cache(now);
        tick_chargedoor(now);

        bool env_fresh = g_env_ms > 0 && (now - g_env_ms) <= 30000;
        bool charge_fresh = g_charge_kw_valid && g_charge_kw_ms > 0 &&
                            (now - g_charge_kw_ms) <= 10000;
        bool batt_fresh = g_batt_valid && (now - g_batt_ms) <= TEMP_STALE_MS;
        bool soc_fresh = g_soc_valid && (now - g_soc_ms) <= TEMP_STALE_MS;
        bool cable_fresh = g_cable_known &&
                           (now - g_cable_ms) <= DOOR_SIGNAL_STALE_MS;
        bool charging_fresh = g_charging && cable_fresh;
        /* Power alone is the fallback only when 0x326 is invisible/stale.
         * A fresh cable frame that says "not charging" (or a stale one
         * without fresh power) must not keep a charge session alive. */
        bool power_charging = charge_fresh && g_charge_kw >= 5.0 &&
                              (!cable_fresh || charging_fresh);
        bool pre_active = g_precond_raw == 0x05 || g_precond_raw == 0x10 ||
                          g_precond_raw == 0x15;
        stats_input_t si;
        memset(&si, 0, sizeof(si));
        si.now_ms = now;
        si.batt_valid = batt_fresh;
        si.batt_min_c = g_batt_min_c;
        si.soc_valid = soc_fresh;
        si.soc_pct = g_soc_raw / 2.0;
        si.charging = charging_fresh || power_charging;
        si.charge_kw_valid = charge_fresh;
        si.charge_kw = g_charge_kw;
        si.precond_raw = g_precond_raw;
        si.ambient_valid = env_fresh && g_env_ambient_valid;
        si.ambient_c = g_env_ambient_c;
        si.heat_w_valid = env_fresh && g_env_heat_valid;
        si.heat_w = g_env_heat_w;
        si.heat_trusted = si.heat_w_valid && pre_active && batt_fresh &&
                          g_batt_min_c <= 21;
        stats_tick(&si);
        ses_tick(&si);
        drive_tick();

        char status_sig[2048];
        status_signature(status_sig, sizeof(status_sig));
        bool status_changed = strcmp(status_sig, last_status_sig) != 0;
        /* The HTTP endpoint is the live source.  The on-disk mirror only
         * needs immediate updates on state transitions and a slow heartbeat;
         * this removes the old 1 Hz fsync+rename wear on /rw_data. */
        if (last_status_write == 0 || status_changed ||
            now - last_status_write >= 300000) {
            write_status_file();
            last_status_write = now;
            snprintf(last_status_sig, sizeof(last_status_sig), "%s", status_sig);
        }
        if (now - last_log_cap >= 1000) {
            log_cap();
            last_log_cap = now;
        }
    }

    monitor_cleanup();
    stats_shutdown();
    close(srv);
    close(g_can_fd);
    if (g_stats_fd >= 0) close(g_stats_fd);
    return 0;
}
