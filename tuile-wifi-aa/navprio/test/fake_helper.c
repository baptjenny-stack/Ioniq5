/* Faux helper NDG pour banc PC : process nomme AppProjection qui mmap un
 * fichier nomme ndg_aa_native.so (le chemin apparait dans /proc/self/maps),
 * puis dort. Compile et copie sous le nom AppProjection. */
#include <stdio.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <unistd.h>
#include <string.h>
#include <sys/stat.h>
int main(void) {
    const char *p = "/tmp/ndgtest/bin/ndg_aa_native.so";
    int fd = open(p, O_RDONLY);
    if (fd < 0) { perror("open"); return 1; }
    struct stat st; fstat(fd, &st);
    void *m = mmap(NULL, st.st_size ? (size_t)st.st_size : 4096, PROT_READ,
                   MAP_PRIVATE, fd, 0);
    if (m == MAP_FAILED) { perror("mmap"); return 1; }
    for (;;) sleep(3600);
    return 0;
}
