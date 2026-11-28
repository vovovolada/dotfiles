#!/usr/bin/env python3
import calendar, datetime, os, sys, termios, tty

BLUE = "\033[38;2;91;155;213m"
DIM = "\033[38;2;127;140;153m"
BOLD = "\033[1m"
RST = "\033[0m"
TODAY = "\033[1m\033[48;2;91;155;213m\033[38;2;14;23;34m"

today = datetime.date.today()
y, m = today.year, today.month


def shift(y, m, d):
    m += d
    y += (m - 1) // 12
    return y, (m - 1) % 12 + 1


def render(y, m):
    cal = calendar.Calendar(calendar.MONDAY)
    title = f"{calendar.month_name[m]} {y}"
    out = ["", f"  {BLUE}{BOLD}{title.center(28)}{RST}", ""]
    names = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
    out.append("  " + "".join(f"{DIM if i >= 5 else BLUE}{n:>3} {RST}" for i, n in enumerate(names)))
    for week in cal.monthdays2calendar(y, m):
        cells = []
        for d, wd in week:
            if d == 0:
                cells.append("    ")
            elif (y, m, d) == (today.year, today.month, today.day):
                cells.append(f"{TODAY}{d:>3} {RST}")
            elif wd >= 5:
                cells.append(f"{DIM}{d:>3} {RST}")
            else:
                cells.append(f"{d:>3} ")
        out.append("  " + "".join(cells))
    out += ["", f"  {DIM}arrows: month   t: today   q: close{RST}"]
    return "\n".join(out)


fd = sys.stdin.fileno()
old = termios.tcgetattr(fd)
try:
    tty.setcbreak(fd)
    sys.stdout.write("\033[?25l")
    while True:
        sys.stdout.write("\033[2J\033[H" + render(y, m))
        sys.stdout.flush()
        key = os.read(fd, 8).decode(errors="ignore")
        if key in ("q", "Q", "\x1b", "\x03"):
            break
        if key.startswith("\x1b[") and len(key) >= 3:
            c = key[2]
            if c in "CB":
                y, m = shift(y, m, 1)
            elif c in "DA":
                y, m = shift(y, m, -1)
        elif key in ("l", "L", "n", "N"):
            y, m = shift(y, m, 1)
        elif key in ("h", "H", "p", "P"):
            y, m = shift(y, m, -1)
        elif key in ("t", "T"):
            y, m = today.year, today.month
finally:
    termios.tcsetattr(fd, termios.TCSADRAIN, old)
    sys.stdout.write("\033[?25h")
    sys.stdout.flush()
