/* isoc23 compat: glibc >= 2.38 headers redirect sscanf/strtol/vsscanf to __isoc23_*
   names; the car glibc 2.25 lacks them -> dlopen NULL. Define them here, resolved
   against plain glibc 2.25 symbols (__isoc99_vsscanf exists since glibc 2.7).
   No glibc headers included on purpose: they are the redirect source. */
#include <stdarg.h>

extern long strtol (const char *n, char **e, int b);
extern int __isoc99_vsscanf (const char *__restrict s, const char *__restrict f,
                             __gnuc_va_list ap);

int __isoc23_sscanf (const char *s, const char *f, ...)
{
    va_list ap; int r;
    va_start (ap, f);
    r = __isoc99_vsscanf (s, f, ap);
    va_end (ap);
    return r;
}

long __isoc23_strtol (const char *n, char **e, int b)
{
    return strtol (n, e, b);
}
