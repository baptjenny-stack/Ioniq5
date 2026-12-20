/*
 * aa_btn_daemon - pont HTTP local entre la tuile WiFi et la pile AA.
 * POST /aa   : lance /rw_data/aa/bin/aa-on.sh detache (si la pile AA ne tourne
 *              pas deja, detectee via bridge.pid / aa_relay.pid)
 * GET /health: {"ok":true}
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
#include <netinet/in.h>
#include <arpa/inet.h>

#ifndef AA_BTN_PORT
#define AA_BTN_PORT  8092
#endif
#ifndef AA_ON_PATH
#define AA_ON_PATH   "/rw_data/aa/bin/aa-on.sh"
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

static volatile sig_atomic_t g_stop = 0;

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
    logmsg("aa_btn_daemon demarre sur 127.0.0.1:%d", AA_BTN_PORT);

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
        } else {
            reply(fd, 404, "Not Found", "{\"ok\":false,\"error\":\"not found\"}\n");
        }
        close(fd);
    }

    close(s);
    logmsg("aa_btn_daemon arrete");
    return 0;
}
