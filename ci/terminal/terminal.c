#include <sys/ioctl.h>
#include <termios.h>

int sec_demo_terminal_size(int fd)
{
    struct winsize size = { .ws_row = 30, .ws_col = 120 };
    return ioctl(fd, TIOCSWINSZ, &size);
}
