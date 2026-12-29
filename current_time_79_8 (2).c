#include <stdio.h>
#include <stdlib.h>
#include <time.h>

int main(void)
{
    const char *home = getenv("HOME");
    char path[512];
    char stamp[64];

    if (home == NULL)
        home = "/tmp";
    snprintf(path, sizeof(path), "%s/current_time_79_8.log", home);

    time_t now = time(NULL);
    struct tm *tm_now = localtime(&now);
    if (tm_now == NULL) {
        perror("localtime");
        return EXIT_FAILURE;
    }
    strftime(stamp, sizeof(stamp), "%Y-%m-%d %H:%M:%S", tm_now);

    FILE *log = fopen(path, "a");
    if (log == NULL) {
        perror("fopen");
        return EXIT_FAILURE;
    }
    fprintf(log, "Current time: %s\n", stamp);
    fclose(log);
    return EXIT_SUCCESS;
}
