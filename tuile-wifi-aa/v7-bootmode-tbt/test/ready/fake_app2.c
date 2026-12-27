#include <fcntl.h>
#include <sys/mman.h>
#include <unistd.h>
#include <stdio.h>

/* fake AppProjection pour le banc ready.sh : reste vivant ; si argv[1] est
 * donne, mmap ce fichier — /proc/PID/maps contient alors son chemin, qui
 * simule le helper aa_nav.so (la garde grep "aa_nav.so" dans maps). */
int main(int argc, char **argv)
{
    if (argc > 1) {
        int fd = open(argv[1], O_RDONLY);
        if (fd >= 0) {
            void *p = mmap(NULL, 4096, PROT_READ, MAP_PRIVATE, fd, 0);
            if (p == (void *)-1)
                perror("mmap");
        } else {
            perror("open");
        }
    }
    for (;;)
        pause();
    return 0;
}
