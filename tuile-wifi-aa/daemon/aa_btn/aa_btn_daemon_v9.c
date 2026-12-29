/*
 * aa_btn_daemon v5 - pont HTTP local entre la tuile WiFi et la pile AA.
 * (v4 : POST /aa, POST /aa/stop, GET /aa, GET /health, GET /tbt, POST /tbt/start|stop)
 *
 * v5 — ajoute la priorite navigation NDG (AA_NAV_FOCUS) :
 *   GET  /navprio         : {"ok":true,"set":N,"helper":B,"live":{...}|null}
 *                           - set     : choix actif (0 usine, 1 AA, 2 les deux, 3 voiture)
 *                           - helper  : ndg_aa_native.so charge dans AppProjection ?
 *                           - live    : contenu brut de /tmp/.ndg_navfocus.json si present
 *                           Au passage, re-assert la cle AA_NAV_FOCUS dans
 *                           /tmp/.ndg_settings.conf si un script l'a effacee
 *                           (arm.sh reecrit ce fichier en entier).
 *   POST /navprio?value=N : N dans 0..3 (sinon 400). Persiste le choix dans
 *                           /rw_data/aa/navprio.conf (survit aux reboots),
 *                           assert la cle dans /tmp/.ndg_settings.conf, puis si
 *                           le helper NDG est charge et le FIFO /run/ndg_aa/cmd
 *                           present : ecrit "navfocus owner X" (lecture D-Bus
 *                           read-only, comme navfocus-apply.sh NDG) puis
 *                           "navfocus N". Reponse {"ok":true,"set":N,
 *                           "applied":B,"helper":B}. Anti-spam 1 s.
 *   Au demarrage : si /rw_data/aa/navprio.conf existe, restitue le choix dans
 *   /tmp/.ndg_settings.conf (tmpfs perdu a chaque boot).
 *
 * v7 — ajoute le choix du mode wifi AU DEMARRAGE (client ou AP), persistant :
 *   GET  /bootmode              : {"ok":true,"mode":"client"|"ap"} (defaut ap)
 *   POST /bootmode?value=client : persiste BOOTMODE=client dans
 *   POST /bootmode?value=ap       /rw_data/aa/bootmode.conf (survit boots).
 *   Le choix s'applique au PROCHAIN demarrage : le consommateur est
 *   aa-boot.sh v7 (ap = comportement historique marqueur boot_aa ; client =
 *   daemon wifi attendu puis POST /mode?value=client, filet AP de secours si
 *   daemon mort). Le pont ne fait que memoriser, il n'agit pas au boot.
 *
 * v8 — ajoute AA automotive (sensor 23 EV, shim ev_aa_model.so dans
 *   AppProjection — injection a chaud par arm.sh, RAM-only) :
 *   GET  /ev      : {"ok":true,"ev":"armed"|"off"|"disabled","armed":B,
 *                    "disabled":B,"feeder":B}
 *                   - armed   : shim ev_aa_model.so charge dans AppProjection
 *                   - disabled: opt-out persistant /rw_data/aa/ev/disabled
 *                   - feeder  : ev-soc-feed.sh vivant (pidfile)
 *   POST /ev/on   : retire l'opt-out puis arme (arm.sh, env EV_AA_CAR=ioniq5
 *                   EV_AA_CAPACITY_WH=72600). Idempotent (ndg_inject refuse un
 *                   2e chargement). La garde ev-auto-arm.sh (unite aa-ev-auto)
 *                   fait le meme travail en continu : le pont et la garde sont
 *                   concordants (meme arm.sh, meme opt-out).
 *   POST /ev/off  : pose l'opt-out, tue le feeder (pidfile), puis desarme
 *                   proprement (NDG_REVERT=1 arm.sh : les 5 pointeurs
 *                   restaures, rien ne redemarre). La garde reste en veille
 *                   tant que l'opt-out existe.
 *   Anti-spam 5 s sur les POST /ev (on et off).
 *
 * Fidelite NDG : semantique de modules/android-auto/navfocus-apply.sh +
 * _aa_navfocus.sh du pack NDG (ecriture FIFO uniquement si le helper est
 * charge dans AppProjection — un FIFO sans lecteur bloquerait ; requete
 * D-Bus read-only ask_navi_route_guide_application pour le seed initial).
 * Le patch lui-meme reste la propriete du helper NDG : ce daemon ne fait
 * qu'ecrire la commande et memoriser le choix, rien d'autre.
 *
 * Ecoute UNIQUEMENT 127.0.0.1:8092 (jamais joignable hors de la voiture).
 * Journal : /rw_data/aa/aa_btn.log
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <unistd.h>
#include <fcntl.h>
#include <errno.h>
#include <signal.h>
#include <time.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <dirent.h>
#include <netinet/in.h>
#include <arpa/inet.h>

#ifndef AA_BTN_PORT
#define AA_BTN_PORT  8092
#endif
#ifndef AA_ON_PATH
#define AA_ON_PATH   "/rw_data/aa/bin/aa-on.sh"
#endif
#ifndef AA_OFF_PATH
#define AA_OFF_PATH  "/rw_data/aa/bin/aa-stop-light.sh"
#endif
#ifndef AA_BTN_LOG
#define AA_BTN_LOG   "/rw_data/aa/aa_btn.log"
#endif
#ifndef AA_BRIDGE_PID
#define AA_BRIDGE_PID "/rw_data/aa/bridge.pid"
#endif
#ifndef AA_RELAY_PID
#define AA_RELAY_PID  "/rw_data/aa/aa_relay.pid"
#endif
#ifndef TBT_SCRIPT
#define TBT_SCRIPT    "/rw_data/ndg/tooling/modules/aa-cluster-tbt/tbt-btn.sh"
#endif
#ifndef NDG_CONF
#define NDG_CONF      "/tmp/.ndg_settings.conf"
#endif
#ifndef NF_LIVE
#define NF_LIVE       "/tmp/.ndg_navfocus.json"
#endif
#ifndef NF_FIFO
#define NF_FIFO       "/run/ndg_aa/cmd"
#endif
#ifndef NF_PERSIST
#define NF_PERSIST    "/rw_data/aa/navprio.conf"
#endif
/* v7 : choix du mode au demarrage, persistant (consommateur = aa-boot.sh v7) */
#ifndef BM_PERSIST
#define BM_PERSIST    "/rw_data/aa/bootmode.conf"
#endif
/* v8 : AA automotive (sensor 23 EV) — shim + opt-out persistant */
#ifndef EV_DISABLED
#define EV_DISABLED   "/rw_data/aa/ev/disabled"
#endif
#ifndef EV_ARM
#define EV_ARM        "/rw_data/aa/ev/modules/ev-model/arm.sh"
#endif
#ifndef EV_FEED_PID
#define EV_FEED_PID   "/rw_data/aa/ev/soc-feed.pid"
#endif
#ifndef EV_SPAM_SECONDS
#define EV_SPAM_SECONDS 5
#endif
/* v9 : curseurs d'arrivee (sensor 26) — persistants, appliques au shim EV via son FIFO.
 * 0/0 = pas de cible (Maps garde ses reglages), comme le sens des champs du sensor 26. */
#ifndef EV_FIFO
#define EV_FIFO       "/tmp/ev_aa_model.cmd"
#endif
#ifndef EV_ARRIVAL_CONF
#define EV_ARRIVAL_CONF "/rw_data/aa/ev/arrival.conf"
#endif
#ifndef ARRIVAL_SPAM_SECONDS
#define ARRIVAL_SPAM_SECONDS 1
#endif
#ifndef NF_HELPER_PROC
#define NF_HELPER_PROC "AppProjection"
#endif
#ifndef NF_HELPER_SO
#define NF_HELPER_SO   "ndg_aa_native.so"
#endif
#ifndef NAV_SPAM_SECONDS
#define NAV_SPAM_SECONDS 1
#endif

static volatile sig_atomic_t g_stop = 0;
static time_t g_last_tbt = 0;
static time_t g_last_aa = 0;
static time_t g_last_nav = 0;
static time_t g_last_ev = 0;
static time_t g_last_arr = 0;

static void on_signal(int sig)
{
    (void)sig;
    g_stop = 1;
}

static void logmsg(const char *fmt, ...)
{
    FILE *f = fopen(AA_BTN_LOG, "a");
    if (!f)
        return;
    time_t now = time(NULL);
    struct tm tm;
    gmtime_r(&now, &tm);
    fprintf(f, "%04d-%02d-%02d %02d:%02d:%02d ",
            tm.tm_year + 1900, tm.tm_mon + 1, tm.tm_mday,
            tm.tm_hour, tm.tm_min, tm.tm_sec);
    va_list ap;
    va_start(ap, fmt);
    vfprintf(f, fmt, ap);
    va_end(ap);
    fputc('\n', f);
    fclose(f);
}

static int pid_alive(const char *path)
{
    FILE *f = fopen(path, "r");
    if (!f)
        return 0;
    int pid = 0;
    if (fscanf(f, "%d", &pid) != 1)
        pid = 0;
    fclose(f);
    if (pid <= 0)
        return 0;
    return kill(pid, 0) == 0;
}

/* v8 : etat AA automotive (sensor 23 EV) */
static int ev_app_pid(void)
{
    FILE *pp = popen("pidof AppProjection 2>/dev/null", "r");
    if (!pp)
        return 0;
    int pid = 0;
    if (fscanf(pp, "%d", &pid) != 1)
        pid = 0;
    pclose(pp);
    return pid;
}

static int ev_armed(void)
{
    int pid = ev_app_pid();
    if (pid <= 0)
        return 0;
    char path[64];
    snprintf(path, sizeof(path), "/proc/%d/maps", pid);
    FILE *f = fopen(path, "r");
    if (!f)
        return 0;
    char line[512];
    int found = 0;
    while (fgets(line, sizeof(line), f)) {
        if (strstr(line, "ev_aa_model.so")) {
            found = 1;
            break;
        }
    }
    fclose(f);
    return found;
}

static void write_all(int fd, const char *buf, size_t len)
{
    size_t off = 0;
    while (off < len) {
        ssize_t n = write(fd, buf + off, len - off);
        if (n <= 0)
            return;
        off += (size_t)n;
    }
}

static void reply(int fd, int code, const char *text, const char *body)
{
    char hdr[256];
    int n = snprintf(hdr, sizeof(hdr),
                     "HTTP/1.1 %d %s\r\n"
                     "Content-Type: application/json\r\n"
                     "Content-Length: %zu\r\n"
                     "Connection: close\r\n\r\n",
                     code, text, strlen(body));
    if (n > 0 && (size_t)n < sizeof(hdr)) {
        write_all(fd, hdr, (size_t)n);
        write_all(fd, body, strlen(body));
    }
}

/* ---------------- navprio (v5) ---------------- */

/* valeur AA_NAV_FOCUS dans NDG_CONF ; -1 = absente/invalide */
static int nf_conf_read(void)
{
    FILE *f = fopen(NDG_CONF, "r");
    if (!f)
        return -1;
    char line[256];
    int v = -1;
    while (fgets(line, sizeof(line), f)) {
        int x;
        if (sscanf(line, "AA_NAV_FOCUS=%d", &x) == 1) {
            if (x >= 0 && x <= 3)
                v = x;
            break;
        }
    }
    fclose(f);
    return v;
}

/* choix persiste (/rw_data, survit aux boots) ; -1 = absent */
static int nf_persist_read(void)
{
    FILE *f = fopen(NF_PERSIST, "r");
    if (!f)
        return -1;
    char line[128];
    int v = -1;
    while (fgets(line, sizeof(line), f)) {
        int x;
        if (sscanf(line, " AA_NAV_FOCUS=%d", &x) == 1) {
            if (x >= 0 && x <= 3)
                v = x;
            break;
        }
    }
    fclose(f);
    return v;
}

static void nf_persist_write(int v)
{
    FILE *f = fopen(NF_PERSIST, "w");
    if (!f) {
        logmsg("navprio : ecriture %s impossible: %s", NF_PERSIST, strerror(errno));
        return;
    }
    fprintf(f, "AA_NAV_FOCUS=%d\n", v);
    fclose(f);
}

/* ------- v7 : boot mode persistant (client|ap) ------- */

/* rend 0=ap (defaut), 1=client, -1=absent/illisible */
static int bm_read(void)
{
    FILE *f = fopen(BM_PERSIST, "r");
    if (!f)
        return -1;
    char line[64];
    int v = -1;
    while (fgets(line, sizeof(line), f)) {
        char val[16] = {0};
        if (sscanf(line, " BOOTMODE=%15s", val) == 1) {
            if (!strcmp(val, "client"))
                v = 1;
            else if (!strcmp(val, "ap"))
                v = 0;
            break;
        }
    }
    fclose(f);
    return v;
}

static void bm_write(int client)
{
    FILE *f = fopen(BM_PERSIST, "w");
    if (!f) {
        logmsg("bootmode : ecriture %s impossible: %s", BM_PERSIST, strerror(errno));
        return;
    }
    fprintf(f, "BOOTMODE=%s\n", client ? "client" : "ap");
    fclose(f);
}

/*
 * Re-assert AA_NAV_FOCUS=v dans NDG_CONF SANS ecraser les autres cles
 * (arm.sh et autres reecrivent ce fichier en entier : la cle saute,
 * le GET de la tuile la restaure). Fichier gros (>64 Ko) ou absent des
 * droits pre vus : on n'ecrase pas, on ajoute seulement si absent.
 */
static void nf_conf_assert(int v)
{
    struct stat st;
    if (stat(NDG_CONF, &st) != 0) {
        /* pas encore de fichier (tmpfs vierge) : on le cree minimal */
        FILE *f = fopen(NDG_CONF, "w");
        if (!f)
            return;
        fprintf(f, "AA_NAV_FOCUS=%d\n", v);
        fclose(f);
        chmod(NDG_CONF, 0666);
        logmsg("navprio : %s cree avec AA_NAV_FOCUS=%d", NDG_CONF, v);
        return;
    }
    if (st.st_size > 65536) {
        logmsg("navprio : %s trop gros (%ld o), assert annule", NDG_CONF, (long)st.st_size);
        return;
    }
    FILE *f = fopen(NDG_CONF, "r");
    if (!f)
        return;
    char *buf = malloc((size_t)st.st_size + 2);
    if (!buf) {
        fclose(f);
        return;
    }
    size_t len = fread(buf, 1, (size_t)st.st_size, f);
    fclose(f);
    buf[len] = '\0';

    char *out = malloc((size_t)st.st_size + 64);
    if (!out) {
        free(buf);
        return;
    }
    size_t olen = 0;
    int found = 0, changed = 0;
    char *p = buf;
    while (p && *p) {
        char *nl = strchr(p, '\n');
        size_t ll = nl ? (size_t)(nl - p) : strlen(p);
        if (ll > 5 && strncmp(p, "AA_NAV_FOCUS=", 13) == 0) {
            found = 1;
            int cur = -1;
            if (ll > 13 && p[13] >= '0' && p[13] <= '9')
                cur = p[13] - '0';
            if (cur != v) {
                changed = 1;
                olen += (size_t)snprintf(out + olen, 64, "AA_NAV_FOCUS=%d\n", v);
            } else {
                memcpy(out + olen, p, ll);
                olen += ll;
                out[olen++] = '\n';
            }
        } else {
            memcpy(out + olen, p, ll);
            olen += ll;
            if (nl) {
                out[olen++] = '\n';
            } else if (olen > 0 && out[olen - 1] != '\n') {
                out[olen++] = '\n';
                changed = 1;
            }
        }
        p = nl ? nl + 1 : NULL;
    }
    if (!found) {
        changed = 1;
        olen += (size_t)snprintf(out + olen, 64, "AA_NAV_FOCUS=%d\n", v);
    }
    free(buf);

    if (changed) {
        f = fopen(NDG_CONF, "w");
        if (f) {
            fwrite(out, 1, olen, f);
            fclose(f);
            chmod(NDG_CONF, 0666);
            logmsg("navprio : %s -> AA_NAV_FOCUS=%d (%s)", NDG_CONF, v,
                   found ? "remplace" : "ajoute");
        }
    }
    free(out);
}

/* valeur stricte : chiffres uniquement, 0..3 ; -1 sinon (atoi("abc")=0 est
 * un vrai 0 pour atoi — refuser tout ce qui n'est pas numerique pur) */
static int nf_parse_value(const char *s)
{
    if (!s || !*s)
        return -1;
    for (const char *p = s; *p; p++)
        if (*p < '0' || *p > '9')
            return -1;
    int v = atoi(s);
    return (v >= 0 && v <= 3) ? v : -1;
}

/* pid de AppProjection si ndg_aa_native.so y est mappe, sinon 0 */
static pid_t nf_helper_pid(void)
{
    DIR *d = opendir("/proc");
    if (!d)
        return 0;
    struct dirent *e;
    pid_t found = 0;
    while (!found && (e = readdir(d)) != NULL) {
        const char *s = e->d_name;
        if (s[0] < '0' || s[0] > '9')
            continue;
        char pcomm[320], pmaps[320], comm[64];
        snprintf(pcomm, sizeof(pcomm), "/proc/%s/comm", s);
        int fd = open(pcomm, O_RDONLY);
        if (fd < 0)
            continue;
        ssize_t n = read(fd, comm, sizeof(comm) - 1);
        close(fd);
        if (n <= 0)
            continue;
        comm[n] = '\0';
        if (n > 0 && comm[n - 1] == '\n')
            comm[n - 1] = '\0';
        if (strcmp(comm, NF_HELPER_PROC) != 0)
            continue;
        snprintf(pmaps, sizeof(pmaps), "/proc/%s/maps", s);
        FILE *f = fopen(pmaps, "r");
        if (!f)
            continue;
        char line[512];
        while (fgets(line, sizeof(line), f)) {
            if (strstr(line, NF_HELPER_SO)) {
                found = (pid_t)atoi(s);
                break;
            }
        }
        fclose(f);
    }
    closedir(d);
    return found;
}

/*
 * Qui possede le guidage maintenant ? Requete D-Bus read-only, meme
 * appel que NDG (ask_navi_route_guide_application : 30 voiture, 111 AA,
 * 0 personne). Adresse du bus session : env, fichiers /tmp/session_appmgr*,
 * sinon /proc/<pid>/environ des processus HMI. -1 = inconnu.
 */
static int nf_owner_query(void)
{
    char addr[512] = {0};
    const char *env = getenv("DBUS_SESSION_BUS_ADDRESS");
    if (env && *env) {
        snprintf(addr, sizeof(addr) - 1, "%s", env);
    } else {
        static const char *cands[] = { "/tmp/session_appmgr.env", "/tmp/session_appmgr", NULL };
        for (int i = 0; cands[i] && !addr[0]; i++) {
            FILE *f = fopen(cands[i], "r");
            if (!f)
                continue;
            char line[512];
            while (fgets(line, sizeof(line), f)) {
                char *p = line;
                if (i == 0) { /* .env : ligne DBUS_SESSION_BUS_ADDRESS=... */
                    char *k = strstr(p, "DBUS_SESSION_BUS_ADDRESS=");
                    if (!k)
                        continue;
                    p = k + strlen("DBUS_SESSION_BUS_ADDRESS=");
                }
                size_t l = strlen(p);
                while (l > 0 && (p[l - 1] == '\n' || p[l - 1] == '\r'))
                    p[--l] = '\0';
                if (*p) {
                    snprintf(addr, sizeof(addr) - 1, "%s", p);
                    break;
                }
            }
            fclose(f);
        }
    }
    if (!addr[0]) {
        static const char *procs[] = { "AppProjection", "AppHomeScreen", "AppSetup", NULL };
        for (int i = 0; procs[i] && !addr[0]; i++) {
            char cmd[128];
            snprintf(cmd, sizeof(cmd), "pidof %s", procs[i]);
            FILE *pp = popen(cmd, "r");
            if (!pp)
                continue;
            char pids[256] = {0};
            size_t n = fread(pids, 1, sizeof(pids) - 1, pp);
            pclose(pp);
            if (n == 0)
                continue;
            char *save = NULL;
            for (char *tok = strtok_r(pids, " \t\n", &save);
                 tok && !addr[0]; tok = strtok_r(NULL, " \t\n", &save)) {
                char penv[96];
                snprintf(penv, sizeof(penv), "/proc/%s/environ", tok);
                int fd = open(penv, O_RDONLY);
                if (fd < 0)
                    continue;
                char buf[16384];
                ssize_t r = read(fd, buf, sizeof(buf) - 1);
                close(fd);
                if (r <= 0)
                    continue;
                buf[r] = '\0';
                for (char *q = buf; q < buf + r; q += strlen(q) + 1) {
                    if (strncmp(q, "DBUS_SESSION_BUS_ADDRESS=", 25) == 0) {
                        snprintf(addr, sizeof(addr) - 1, "%s", q + 25);
                        break;
                    }
                }
            }
        }
    }
    if (!addr[0]) {
        logmsg("navprio : bus session introuvable, pas de seed owner");
        return -1;
    }
    setenv("DBUS_SESSION_BUS_ADDRESS", addr, 1);
    FILE *p = popen("dbus-send --session --print-reply --reply-timeout=2000 "
                    "--dest=com.lge.hyundai.avn.appmanager /Information "
                    "com.lge.avn.appmanager.info.ask_navi_route_guide_application "
                    "2>/dev/null", "r");
    if (!p)
        return -1;
    char line[512];
    int owner = -1;
    while (fgets(line, sizeof(line), p)) {
        int x;
        if (sscanf(line, " int32 %d", &x) == 1) {
            owner = x;
            break;
        }
    }
    pclose(p);
    return owner;
}

/*
 * Applique maintenant via le FIFO NDG si (et seulement si) le helper est
 * charge : un FIFO sans lecteur bloquerait ou refuserait l'ecriture.
 * Retour 1 = commande passee, 0 = helper absent/indisponible.
 */
static int nf_fifo_apply(int v)
{
    pid_t hp = nf_helper_pid();
    if (!hp)
        return 0;
    struct stat st;
    if (stat(NF_FIFO, &st) != 0 || !S_ISFIFO(st.st_mode)) {
        logmsg("navprio : helper pid %d mais FIFO %s absent", (int)hp, NF_FIFO);
        return 0;
    }
    int fd = open(NF_FIFO, O_WRONLY | O_NONBLOCK);
    if (fd < 0) {
        logmsg("navprio : FIFO %s non ouvrable: %s", NF_FIFO, strerror(errno));
        return 0;
    }
    char cmd[128];
    int n;
    if (v != 0) {
        int owner = nf_owner_query();
        if (owner >= 0) {
            n = snprintf(cmd, sizeof(cmd), "navfocus owner %d\n", owner);
            write_all(fd, cmd, (size_t)n);
            logmsg("navprio : seed owner %d", owner);
        }
    }
    n = snprintf(cmd, sizeof(cmd), "navfocus %d\n", v);
    write_all(fd, cmd, (size_t)n);
    close(fd);
    logmsg("navprio : navfocus %d passe au helper (pid %d)", v, (int)hp);
    return 1;
}

/* v9 : ecrit une commande dans le FIFO du shim EV si (et seulement si) le FIFO
 * a un lecteur : O_NONBLOCK fait echouer l'open (ENXIO) au lieu de bloquer.
 * Retour 1 = commande passee, 0 = shim non arme / FIFO indisponible. */
static int ev_fifo_write(const char *cmd)
{
    struct stat st;
    if (stat(EV_FIFO, &st) != 0 || !S_ISFIFO(st.st_mode)) {
        logmsg("ev : FIFO %s absent (shim non arme)", EV_FIFO);
        return 0;
    }
    int fd = open(EV_FIFO, O_WRONLY | O_NONBLOCK);
    if (fd < 0) {
        logmsg("ev : FIFO %s non ouvrable: %s", EV_FIFO, strerror(errno));
        return 0;
    }
    write_all(fd, cmd, strlen(cmd));
    close(fd);
    logmsg("ev : FIFO <= %s", cmd);
    return 1;
}

/* v9 : lit /rw_data/aa/ev/arrival.conf ("C D"); 1 si valeurs valides */
static int ev_arrival_read(int *c, int *d)
{
    FILE *f = fopen(EV_ARRIVAL_CONF, "r");
    if (!f)
        return 0;
    int a = -1, b = -1;
    int n = fscanf(f, "%d %d", &a, &b);
    fclose(f);
    if (n != 2 || a < 0 || a > 100 || b < 0 || b > 100)
        return 0;
    *c = a;
    *d = b;
    return 1;
}

/* contenu brut de NF_LIVE pour l'embarquer dans le JSON du GET (ou NULL) */
static void nf_live_body(char *out, size_t cap)
{
    out[0] = '\0';
    FILE *f = fopen(NF_LIVE, "r");
    if (!f)
        return;
    char buf[512];
    size_t n = fread(buf, 1, sizeof(buf) - 1, f);
    fclose(f);
    buf[n] = '\0';
    char *q = buf;
    while (*q == ' ' || *q == '\t' || *q == '\r' || *q == '\n')
        q++;
    if (*q != '{') {
        logmsg("navprio : %s invalide, ignore", NF_LIVE);
        return;
    }
    /* referme le JSON eventuellement tronque */
    char *end = q + strlen(q);
    while (end > q && (end[-1] == '\n' || end[-1] == '\r' || end[-1] == ' '))
        *--end = '\0';
    if (end > q && end[-1] != '}')
        snprintf(end, 4, "}");
    snprintf(out, cap, "%s", q);
}

int main(void)
{
    signal(SIGINT, on_signal);
    signal(SIGTERM, on_signal);
    signal(SIGPIPE, SIG_IGN);
    signal(SIGCHLD, SIG_IGN);

    int s = socket(AF_INET, SOCK_STREAM, 0);
    if (s < 0) {
        logmsg("socket: %s", strerror(errno));
        return 1;
    }
    int one = 1;
    setsockopt(s, SOL_SOCKET, SO_REUSEADDR, &one, sizeof(one));

    struct sockaddr_in a;
    memset(&a, 0, sizeof(a));
    a.sin_family = AF_INET;
    a.sin_port = htons(AA_BTN_PORT);
    a.sin_addr.s_addr = htonl(INADDR_LOOPBACK);

    if (bind(s, (struct sockaddr *)&a, sizeof(a)) < 0) {
        logmsg("bind 127.0.0.1:%d: %s", AA_BTN_PORT, strerror(errno));
        return 1;
    }
    if (listen(s, 4) < 0) {
        logmsg("listen: %s", strerror(errno));
        return 1;
    }
    logmsg("aa_btn_daemon v8 demarre sur 127.0.0.1:%d", AA_BTN_PORT);

    /* v7 : restitution du mode de demarrage (log seulement — l'actionneur
     * est aa-boot.sh au prochain boot) */
    {
        int bm = bm_read();
        if (bm == 1)
            logmsg("demarrage : bootmode=client (persiste)");
        else if (bm == 0)
            logmsg("demarrage : bootmode=ap (persiste)");
        else
            logmsg("demarrage : bootmode absent, defaut ap");
    }

    /* restitution du choix au demarrage (tmpfs perdu au boot) */
    {
        int pv = nf_persist_read();
        if (pv >= 0) {
            nf_conf_assert(pv);
            logmsg("demarrage : navprio restitue %d", pv);
        }
    }

    while (!g_stop) {
        int fd = accept(s, NULL, NULL);
        if (fd < 0) {
            if (errno == EINTR)
                continue;
            continue;
        }
        char req[1024];
        memset(req, 0, sizeof(req));
        ssize_t r = read(fd, req, sizeof(req) - 1);
        (void)r;

        char method[8] = {0}, path[256] = {0};
        if (sscanf(req, "%7s %255s", method, path) != 2) {
            reply(fd, 400, "Bad Request", "{\"ok\":false,\"error\":\"bad request\"}\n");
            close(fd);
            continue;
        }

        if (!strcmp(method, "GET") && !strcmp(path, "/health")) {
            reply(fd, 200, "OK", "{\"ok\":true}\n");
        } else if (!strcmp(method, "GET") && !strcmp(path, "/navprio")) {
            int pv = nf_persist_read();
            if (pv >= 0)
                nf_conf_assert(pv);
            int set = (pv >= 0) ? pv : nf_conf_read();
            if (set < 0)
                set = 0;
            pid_t hp = nf_helper_pid();
            char live[600];
            nf_live_body(live, sizeof(live));
            char body[768];
            snprintf(body, sizeof(body),
                     "{\"ok\":true,\"set\":%d,\"helper\":%s,\"live\":%s}\n",
                     set, hp ? "true" : "false",
                     live[0] ? live : "null");
            reply(fd, 200, "OK", body);
        } else if (!strcmp(method, "POST") &&
                   (!strcmp(path, "/navprio") ||
                    !strncmp(path, "/navprio?value=", 15))) {
            int v = -1;
            if (strlen(path) > 15)
                v = nf_parse_value(path + 15);
            if (v < 0) {
                logmsg("POST %s : valeur invalide", path);
                reply(fd, 400, "Bad Request", "{\"ok\":false,\"error\":\"bad value\"}\n");
            } else {
                time_t now = time(NULL);
                if (now - g_last_nav < NAV_SPAM_SECONDS) {
                    logmsg("POST /navprio?value=%d : il y a %ds, no-op", v, (int)(now - g_last_nav));
                    reply(fd, 200, "OK", "{\"ok\":true,\"already\":true}\n");
                } else {
                    g_last_nav = now;
                    nf_persist_write(v);
                    nf_conf_assert(v);
                    pid_t hp = nf_helper_pid();
                    int applied = nf_fifo_apply(v);
                    logmsg("POST /navprio?value=%d : persiste, helper=%d, applied=%d",
                           v, (int)hp, applied);
                    char body[128];
                    snprintf(body, sizeof(body),
                             "{\"ok\":true,\"set\":%d,\"applied\":%s,\"helper\":%s}\n",
                             v, applied ? "true" : "false", hp ? "true" : "false");
                    reply(fd, 200, "OK", body);
                }
            }
        } else if (!strcmp(method, "GET") && !strcmp(path, "/bootmode")) {
            int bm = bm_read();
            if (bm < 0)
                bm = 0;
            char body[96];
            snprintf(body, sizeof(body), "{\"ok\":true,\"mode\":\"%s\"}\n",
                     bm == 1 ? "client" : "ap");
            reply(fd, 200, "OK", body);
        } else if (!strcmp(method, "POST") &&
                   (!strcmp(path, "/bootmode") ||
                    !strncmp(path, "/bootmode?value=", 16))) {
            int client = -1;
            if (!strncmp(path, "/bootmode?value=", 16)) {
                const char *nv = path + 16;
                if (!strcmp(nv, "client"))
                    client = 1;
                else if (!strcmp(nv, "ap"))
                    client = 0;
            }
            if (client < 0) {
                logmsg("POST %s : valeur invalide", path);
                reply(fd, 400, "Bad Request", "{\"ok\":false,\"error\":\"bad value\"}\n");
            } else {
                bm_write(client);
                logmsg("POST /bootmode?value=%s : persiste (applique au prochain boot)",
                       client ? "client" : "ap");
                char body[96];
                snprintf(body, sizeof(body), "{\"ok\":true,\"mode\":\"%s\"}\n",
                         client ? "client" : "ap");
                reply(fd, 200, "OK", body);
            }
        } else if (!strcmp(method, "GET") && !strcmp(path, "/aa")) {
            int on = pid_alive(AA_BRIDGE_PID) || pid_alive(AA_RELAY_PID);
            reply(fd, 200, "OK", on ? "{\"ok\":true,\"aa\":\"on\"}\n"
                                    : "{\"ok\":true,\"aa\":\"off\"}\n");
        } else if (!strcmp(method, "POST") && !strcmp(path, "/aa")) {
            if (pid_alive(AA_BRIDGE_PID) || pid_alive(AA_RELAY_PID)) {
                logmsg("POST /aa : pile AA deja active, no-op");
                reply(fd, 200, "OK", "{\"ok\":true,\"already\":true}\n");
            } else if (access(AA_ON_PATH, X_OK) != 0) {
                logmsg("POST /aa : %s absent ou non executable", AA_ON_PATH);
                reply(fd, 500, "Server Error", "{\"ok\":false,\"error\":\"aa-on.sh absent\"}\n");
            } else {
                pid_t p = fork();
                if (p == 0) {
                    setsid();
                    int dn = open("/dev/null", O_RDWR);
                    if (dn >= 0) {
                        dup2(dn, 0);
                        dup2(dn, 1);
                        dup2(dn, 2);
                        if (dn > 2)
                            close(dn);
                    }
                    execl("/bin/sh", "sh", "-c",
                          "exec " AA_ON_PATH " >> " AA_BTN_LOG " 2>&1",
                          (char *)0);
                    _exit(127);
                }
                logmsg("POST /aa : lancement %s (pid %d)", AA_ON_PATH, (int)p);
                reply(fd, 202, "Accepted", "{\"ok\":true,\"queued\":true}\n");
            }
        } else if (!strcmp(method, "POST") && !strcmp(path, "/aa/stop")) {
            time_t now = time(NULL);
            if (now - g_last_aa < 3) {
                logmsg("POST /aa/stop : deja lance il y a %ds, no-op", (int)(now - g_last_aa));
                reply(fd, 200, "OK", "{\"ok\":true,\"already\":true}\n");
            } else if (!pid_alive(AA_BRIDGE_PID) && !pid_alive(AA_RELAY_PID)) {
                logmsg("POST /aa/stop : pile AA deja arretee, no-op");
                reply(fd, 200, "OK", "{\"ok\":true,\"already\":true}\n");
            } else if (access(AA_OFF_PATH, X_OK) != 0) {
                logmsg("POST /aa/stop : %s absent ou non executable", AA_OFF_PATH);
                reply(fd, 500, "Server Error", "{\"ok\":false,\"error\":\"aa-stop-light.sh absent\"}\n");
            } else {
                g_last_aa = now;
                pid_t p = fork();
                if (p == 0) {
                    setsid();
                    int dn = open("/dev/null", O_RDWR);
                    if (dn >= 0) {
                        dup2(dn, 0);
                        dup2(dn, 1);
                        dup2(dn, 2);
                        if (dn > 2)
                            close(dn);
                    }
                    execl("/bin/sh", "sh", "-c",
                          "exec " AA_OFF_PATH " >> " AA_BTN_LOG " 2>&1",
                          (char *)0);
                    _exit(127);
                }
                logmsg("POST /aa/stop : lancement %s (pid %d)", AA_OFF_PATH, (int)p);
                reply(fd, 202, "Accepted", "{\"ok\":true,\"queued\":true}\n");
            }
        } else if (!strcmp(method, "GET") && !strcmp(path, "/tbt")) {
            /* status : 1 ligne JSON produite par tbt-btn.sh status */
            int pfd[2];
            if (pipe(pfd) != 0) {
                logmsg("GET /tbt : pipe: %s", strerror(errno));
                reply(fd, 500, "Server Error", "{\"ok\":false,\"error\":\"pipe\"}\n");
            } else {
                pid_t p = fork();
                if (p == 0) {
                    close(pfd[0]);
                    dup2(pfd[1], 1);
                    dup2(pfd[1], 2);
                    close(pfd[1]);
                    int dn = open("/dev/null", O_RDWR);
                    if (dn >= 0) {
                        dup2(dn, 0);
                        if (dn > 2)
                            close(dn);
                    }
                    execl("/bin/sh", "sh", "-c",
                          "exec " TBT_SCRIPT " status", (char *)0);
                    _exit(127);
                }
                close(pfd[1]);
                char out[1024];
                size_t off = 0;
                ssize_t n;
                while (off < sizeof(out) - 1 &&
                       (n = read(pfd[0], out + off, sizeof(out) - 1 - off)) > 0)
                    off += (size_t)n;
                close(pfd[0]);
                while (off > 0 && (out[off - 1] == '\n' || out[off - 1] == '\r'))
                    out[--off] = '\0';
                out[off] = '\0';
                if (off == 0)
                    reply(fd, 500, "Server Error", "{\"ok\":false,\"error\":\"status\"}\n");
                else
                    reply(fd, 200, "OK", out);
            }
        } else if (!strcmp(method, "POST") &&
                   (!strcmp(path, "/tbt/start") || !strcmp(path, "/tbt/stop"))) {
            const char *act = strcmp(path, "/tbt/start") == 0 ? "start" : "stop";
            time_t now = time(NULL);
            if (now - g_last_tbt < 5) {
                logmsg("POST /tbt/%s : deja lance il y a %ds, no-op", act, (int)(now - g_last_tbt));
                reply(fd, 200, "OK", "{\"ok\":true,\"already\":true}\n");
            } else if (access(TBT_SCRIPT, R_OK) != 0) {
                logmsg("POST /tbt/%s : %s absent", act, TBT_SCRIPT);
                reply(fd, 500, "Server Error", "{\"ok\":false,\"error\":\"tbt-btn.sh absent\"}\n");
            } else {
                g_last_tbt = now;
                pid_t p = fork();
                if (p == 0) {
                    setsid();
                    int dn = open("/dev/null", O_RDWR);
                    if (dn >= 0) {
                        dup2(dn, 0);
                        dup2(dn, 1);
                        dup2(dn, 2);
                        if (dn > 2)
                            close(dn);
                    }
                    char cmd[512];
                    snprintf(cmd, sizeof(cmd),
                             "exec " TBT_SCRIPT " %s >> " AA_BTN_LOG " 2>&1", act);
                    execl("/bin/sh", "sh", "-c", cmd, (char *)0);
                    _exit(127);
                }
                logmsg("POST /tbt/%s : lancement " TBT_SCRIPT " (pid %d)", act, (int)p);
                char body[64];
                snprintf(body, sizeof(body), "{\"ok\":true,\"tbt\":\"%s\"}\n", act);
                reply(fd, 202, "Accepted", body);
            }
        } else if (!strcmp(method, "GET") && !strcmp(path, "/ev")) {
            /* v8 : etat AA automotive — shim charge ? opt-out pose ? feeder vivant ? */
            int armed = ev_armed();
            int dis = access(EV_DISABLED, F_OK) == 0;
            int feed = pid_alive(EV_FEED_PID);
            int ac = 0, ad = 0;
            ev_arrival_read(&ac, &ad);   /* 0/0 = non regle -> Maps garde ses reglages */
            char body[256];
            snprintf(body, sizeof(body),
                     "{\"ok\":true,\"ev\":\"%s\",\"armed\":%s,\"disabled\":%s,\"feeder\":%s,"
                     "\"arrival\":{\"charger\":%d,\"dest\":%d}}\n",
                     dis ? "disabled" : (armed ? "armed" : "off"),
                     armed ? "true" : "false",
                     dis ? "true" : "false",
                     feed ? "true" : "false",
                     ac, ad);
            reply(fd, 200, "OK", body);
        } else if (!strcmp(method, "POST") &&
                   (!strcmp(path, "/ev/on") || !strcmp(path, "/ev/off"))) {
            /* v8 : ON = retire l'opt-out + arme (idempotent) ; OFF = opt-out +
             * kill feeder + desarmement propre (NDG_REVERT=1, pointeurs restaures,
             * rien ne redemarre). La garde ev-auto-arm.sh partage ces chemins. */
            const char *act = strcmp(path, "/ev/on") == 0 ? "on" : "off";
            time_t now = time(NULL);
            if (now - g_last_ev < EV_SPAM_SECONDS) {
                logmsg("POST /ev/%s : deja lance il y a %ds, no-op", act,
                       (int)(now - g_last_ev));
                reply(fd, 200, "OK", "{\"ok\":true,\"already\":true}\n");
            } else if (act[1] == 'n' && access(EV_ARM, R_OK) != 0) {
                logmsg("POST /ev/on : %s absent", EV_ARM);
                reply(fd, 500, "Server Error",
                      "{\"ok\":false,\"error\":\"arm.sh absent\"}\n");
            } else {
                g_last_ev = now;
                pid_t p = fork();
                if (p == 0) {
                    setsid();
                    int dn = open("/dev/null", O_RDWR);
                    if (dn >= 0) {
                        dup2(dn, 0);
                        dup2(dn, 1);
                        dup2(dn, 2);
                        if (dn > 2)
                            close(dn);
                    }
                    /* env pose via setenv : "exec VAR=v cmd" n'est pas supporte
                     * par dash/ash (vu au banc : "exec: EV_AA_CAR=... not found") */
                    if (act[1] == 'n') {
                        setenv("EV_AA_CAR", "ioniq5", 1);
                        setenv("EV_AA_CAPACITY_WH", "72600", 1);
                        execl("/bin/sh", "sh", "-c",
                              "rm -f " EV_DISABLED
                              "; exec sh " EV_ARM " >> " AA_BTN_LOG " 2>&1",
                              (char *)0);
                    } else {
                        setenv("EV_AA_REVERT", "1", 1);
                        setenv("EV_AA_WAIT", "10", 1);
                        execl("/bin/sh", "sh", "-c",
                              "touch " EV_DISABLED
                              "; kill $(cat " EV_FEED_PID " 2>/dev/null) 2>/dev/null"
                              "; exec sh " EV_ARM " >> " AA_BTN_LOG " 2>&1",
                              (char *)0);
                    }
                    _exit(127);
                }
                logmsg("POST /ev/%s : lancement (pid %d)", act, (int)p);
                char body[64];
                snprintf(body, sizeof(body), "{\"ok\":true,\"ev\":\"%s\"}\n", act);
                reply(fd, 202, "Accepted", body);
            }
        } else if (!strcmp(method, "POST") &&
                   (!strcmp(path, "/arrival") || !strncmp(path, "/arrival?value=", 15))) {
            /* v9 : cibles d'arrivee du sensor 26, ex POST /arrival?value=20x60
             * (20 % mini aux bornes, 60 % vise a destination). 0x0 = efface la
             * cible (Maps reprend ses reglages). Persiste dans EV_ARRIVAL_CONF,
             * applique tout de suite au FIFO du shim s'il tourne. Le feeder v2.1
             * re-applique la cible persistante a chaque (re)arm du shim. */
            int c = -1, d = -1;
            if (!strncmp(path, "/arrival?value=", 15))
                sscanf(path + 15, "%dx%d", &c, &d);
            time_t now = time(NULL);
            if (c < 0 || c > 100 || d < 0 || d > 100) {
                logmsg("POST %s : valeur invalide (attendu CxD, 0..100)", path);
                reply(fd, 400, "Bad Request", "{\"ok\":false,\"error\":\"bad value\"}\n");
            } else if (now - g_last_arr < ARRIVAL_SPAM_SECONDS) {
                reply(fd, 200, "OK", "{\"ok\":true,\"already\":true}\n");
            } else {
                g_last_arr = now;
                if (c == 0 && d == 0) {
                    unlink(EV_ARRIVAL_CONF);
                    logmsg("POST /arrival : 0x0 -> cible effacee (Maps reprend ses reglages)");
                } else {
                    FILE *f = fopen(EV_ARRIVAL_CONF, "w");
                    if (f) {
                        fprintf(f, "%d %d\n", c, d);
                        fclose(f);
                    } else {
                        logmsg("POST /arrival : ecriture %s impossible: %s",
                               EV_ARRIVAL_CONF, strerror(errno));
                    }
                }
                char cmd[48];
                snprintf(cmd, sizeof(cmd), "arrival %d %d\n", c, d);
                int applied = ev_fifo_write(cmd);
                logmsg("POST /arrival : chargeur=%d dest=%d applied=%d", c, d, applied);
                char body[128];
                snprintf(body, sizeof(body),
                         "{\"ok\":true,\"arrival\":{\"charger\":%d,\"dest\":%d},\"applied\":%s}\n",
                         c, d, applied ? "true" : "false");
                reply(fd, 200, "OK", body);
            }
        } else {
            reply(fd, 404, "Not Found", "{\"ok\":false,\"error\":\"not found\"}\n");
        }
        close(fd);
    }

    close(s);
    logmsg("aa_btn_daemon arrete");
    return 0;
}
