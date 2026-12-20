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

#define SES_SAMPLE_MS (30LL * 1000)
#define SES_MAX_BYTES (8LL * 1024 * 1024)
#define SES_RESUME_MS (30LL * 60 * 1000)
#define SES_KW_STALE_MS (120LL * 1000)
#define SES_KEEP_DEFAULT 10
#define SES_NAME_MAX 96
#define SES_LIST_MAX 64

static const char *g_ses_dir = "/voicememo/battmon";
static int g_ses_keep = SES_KEEP_DEFAULT;
static int g_ses_fd = -1;
static char g_ses_file[SES_NAME_MAX] = "";
static bool g_ses_active = false;
static bool g_ses_capped = false;
static int64_t g_ses_start_wall = 0;
static int64_t g_ses_last_wall = 0;
static int64_t g_ses_last_flush_mono = 0;
static int64_t g_ses_last_kw_mono = 0;
static int64_t g_ses_bytes = 0;

static void ses_dir_path(char *out, size_t n)
{
    snprintf(out, n, "%s/sessions", g_ses_dir);
}

static void ses_file_path(const char *name, char *out, size_t n)
{
    snprintf(out, n, "%s/sessions/%s", g_ses_dir, name);
}

static void ses_state_path(char *out, size_t n)
{
    snprintf(out, n, "%s/session.state", g_ses_dir);
}

static void ses_write_state(bool active, int64_t start_wall, int64_t last_wall)
{
    char path[512], tmp[540], buf[256];
    ses_state_path(path, sizeof(path));
    snprintf(tmp, sizeof(tmp), "%s.tmp", path);
    snprintf(buf, sizeof(buf),
             "active=%d start_ms=%lld last_ms=%lld capped=%d file=%s\n",
             active ? 1 : 0, (long long)start_wall, (long long)last_wall,
             g_ses_capped ? 1 : 0, g_ses_file);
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
                           int64_t *last_wall, char *file, size_t fn)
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
    g_ses_bytes = 0;
    char hdr[144];
    snprintf(hdr, sizeof(hdr),
             "# battmon-session v2 start_epoch_ms=%lld mode=DC "
             "fields=t_rel_s,soc_pct,kw_dc,batt_min_c\n",
             (long long)g_ses_start_wall);
    (void)ses_append_line(hdr);
    ses_write_state(true, g_ses_start_wall, g_ses_last_wall);
    fprintf(stderr, "battery_daemon: DC session started %s (start %lld)\n",
            g_ses_file, (long long)g_ses_start_wall);
    fflush(stderr);
    ses_prune();
}

static void ses_resume_session(int64_t now_mono, const char *file,
                               int64_t st_start, int64_t st_last)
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
    ses_write_state(false, g_ses_start_wall, g_ses_last_wall);
    fprintf(stderr, "battery_daemon: DC session %s %s (%lld bytes)\n",
            g_ses_file, why, (long long)g_ses_bytes);
    fflush(stderr);
}

static void ses_tick(const stats_input_t *in)
{
    bool dc_fresh = in->charging && in->charge_kw_valid;
    if (in->charge_kw_valid) g_ses_last_kw_mono = in->now_ms;

    if (in->charging) {
        bool kw_gone = in->now_ms - g_ses_last_kw_mono > SES_KW_STALE_MS;
        if (!g_ses_active) {
            if (dc_fresh) {
                bool st_active = false;
                int64_t st_start = 0, st_last = 0;
                char file[SES_NAME_MAX] = "";
                bool have = ses_read_state(&st_active, &st_start, &st_last,
                                           file, sizeof(file));
                if (have && st_active && file[0] &&
                    wall_ms() - st_last <= SES_RESUME_MS)
                    ses_resume_session(in->now_ms, file, st_start, st_last);
                else
                    ses_new_session(in->now_ms);
            }
        } else if (!in->charging || kw_gone) {
            ses_end_session(kw_gone ? "closed (DC power silent)" : "ended");
        } else if (in->charge_kw_valid && !g_ses_capped &&
                   in->now_ms - g_ses_last_flush_mono >= SES_SAMPLE_MS) {
            g_ses_last_flush_mono = in->now_ms;
            int64_t rel = wall_ms() - g_ses_start_wall;
            if (rel < 0) rel = 0;
            char line[96];
            snprintf(line, sizeof(line), "%.1f,%.1f,%.1f,%.1f\n",
                     (double)rel / 1000.0,
                     in->soc_valid ? in->soc_pct : -1.0,
                     in->charge_kw_valid ? in->charge_kw : -1.0,
                     in->batt_valid ? in->batt_min_c : -1.0);
            if (ses_append_line(line)) {
                g_ses_last_wall = wall_ms();
                ses_write_state(true, g_ses_start_wall, g_ses_last_wall);
            }
        }
    } else {
        if (g_ses_active) {
            ses_end_session("ended");
        } else {
            /* one-shot housekeeping: a state file left active=1 must only
             * expire when the silence exceeds the resume gap.  Right after
             * boot the charge frames have not arrived yet, so clearing on
             * sight would destroy a legitimate resume (seen in testing). */
            static bool cleaned = false;
            if (!cleaned) {
                cleaned = true;
                bool st_active = false;
                int64_t st_start = 0, st_last = 0;
                char file[SES_NAME_MAX] = "";
                if (ses_read_state(&st_active, &st_start, &st_last,
                                   file, sizeof(file)) && st_active &&
                    wall_ms() - st_last > SES_RESUME_MS)
                    ses_write_state(false, st_start, st_last);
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
    if (!f || strncmp(f, "session_", 8) != 0) return false;
    if (strstr(f, "/") || strstr(f, "..")) return false;
    size_t n = strlen(f);
    if (n < 12 || n >= SES_NAME_MAX || strcmp(f + n - 4, ".csv") != 0) return false;
    for (size_t i = 0; i < n; i++) {
        char c = f[i];
        if (!(c == '_' || c == '.' || (c >= '0' && c <= '9'))) return false;
    }
    return true;
}

typedef struct {
    int64_t start;
    int64_t last_rel;
    int samples;
    double kw_max;
} ses_scan_t;

static void ses_scan_line(const char *line, ses_scan_t *s)
{
    if (line[0] == '#') {
        long long hs = 0;
        if (sscanf(line, "# battmon-session v%*d start_epoch_ms=%lld", &hs) == 1)
            s->start = hs;
        return;
    }
    double t = -1, soc = -1, kw = -1, temp = -1;
    if (sscanf(line, "%lf,%lf,%lf,%lf", &t, &soc, &kw, &temp) != 4 || t < 0)
        return;
    s->samples++;
    if (t > s->last_rel) s->last_rel = (int64_t)t;
    if (kw > s->kw_max) s->kw_max = kw;
}

/* stream-scan a session file in 16 KB chunks; false if unreadable */
static bool ses_scan_file(const char *path, ses_scan_t *s)
{
    int f = open(path, O_RDONLY);
    if (f < 0) return false;
    memset(s, 0, sizeof(*s));
    s->kw_max = -1;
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
        if (!ses_valid_name(de->d_name)) continue;
        if (n < max) {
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
        int n3 = snprintf(out + off, sizeof(out) - off,
                          "%s{\"file\":\"%s\",\"active\":%s,"
                          "\"start_epoch_ms\":%lld,\"duration_s\":%lld,"
                          "\"samples\":%d,\"kw_max\":%.1f}",
                          emitted ? "," : "", names[i],
                          active ? "true" : "false",
                          (long long)s.start, (long long)s.last_rel,
                          s.samples, s.kw_max);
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
        if (!ses_valid_name(want_file)) {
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
    char st_file[SES_NAME_MAX] = "";
    (void)ses_read_state(&st_active, &st_start, &st_last,
                         st_file, sizeof(st_file));

    size_t off = 0;
    int emitted = 0;
    char *p = csv;
    while (p && *p) {
        char *nl = strchr(p, '\n');
        size_t linelen = nl ? (size_t)(nl - p) : strlen(p);
        if (linelen > 0 && linelen < 96) {
            char line[96];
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
            } else {
                double t = -1, soc = -1, kw = -1, temp = -1;
                if (sscanf(line, "%lf,%lf,%lf,%lf",
                           &t, &soc, &kw, &temp) == 4 && t >= 0) {
                    int n4 = snprintf(out + off, cap - off,
                                      "%s[%d.0,%.1f,%.1f,%.1f]",
                                      emitted ? "," : "", (int)t, soc, kw, temp);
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
    int n5 = snprintf(out + off, cap - off,
                      "],\"count\":%d,\"start_epoch_ms\":%lld}\n",
                      emitted, (long long)start);
    if (n5 > 0 && (size_t)n5 < cap - off) off += (size_t)n5;

    /* prepend the fixed head; samples array started as "[" */
    const char *head_fmt =
        "{\"ok\":true,\"exists\":true,\"file\":\"%s\",\"active\":%s,"
        "\"capped\":%s,\"start_epoch_ms\":%lld,\"sample_interval_s\":%d,"
        "\"samples\":[";
    char *full = malloc(off + 640);
    if (!full) {
        free(out);
        http_reply_raw(fd, 500,
                       "{\"ok\":false,\"error\":\"out of memory\"}\n",
                       strlen("{\"ok\":false,\"error\":\"out of memory\"}\n"));
        return;
    }
    int hn = snprintf(full, off + 640, head_fmt,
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