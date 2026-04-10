/*
 * MATRIX Digital Rain Screensaver for TRS-80
 *
 * Compile with z88dk:
 *   zcc +trs80 -subtype=disk -create-app -o matrix matrix.c
 *
 * Transfer the resulting MATRIX.CMD to TRS-IO SD card.
 * Run from TRSDOS/LDOS: MATRIX
 */

#include <stdlib.h>
#include <string.h>

/*
 * Avoid pulling classic stdio / command-line redirection startup glue.
 * This prevents unresolved symbols like open/close/__sgoioblk on some
 * z88dk TRS-80 target configurations.
 */
#pragma output CLIB_FOPEN_MAX = 0
#pragma output CRT_ENABLE_STDIO = 0
#pragma output CRT_ENABLE_COMMANDLINE = 1
#pragma output CRT_COMMANDLINE_REDIRECTION = 0

#define VIDRAM      ((unsigned char *)0x3C00)
#define COLS        64
#define ROWS        16
#define SCREEN_SZ   (COLS * ROWS)

#define NUM_DROPS   COLS
#define TRAIL_MIN   12
#define TRAIL_MAX   20
#define MUTATIONS   32
#define FRAME_DELAY 700

static int  head[NUM_DROPS];
static int  tail[NUM_DROPS];
static unsigned char spd[NUM_DROPS];
static unsigned char cnt[NUM_DROPS];

/*
 * Read the TRS-80 keyboard matrix (memory-mapped at 0x3800).
 * Addresses 0x3801..0x3880 each correspond to one keyboard row;
 * a set bit means a key in that row is pressed.
 */
static unsigned char any_key(void)
{
    unsigned char *kb = (unsigned char *)0x3800;
    unsigned char i, result = 0;

    for (i = 0; i < 8; i++)
        result |= kb[(unsigned int)1 << i];

    return result;
}

static unsigned char rand_char(void)
{
    return (unsigned char)((rand() % 90) + 33);
}

static void init_drop(unsigned char col)
{
    unsigned char trail = (rand() % (TRAIL_MAX - TRAIL_MIN + 1)) + TRAIL_MIN;

    head[col] = -((rand() % ROWS) + 1);
    tail[col] = head[col] - (int)trail;
    spd[col]  = (unsigned char)((rand() % 3) + 1);
    cnt[col]  = spd[col];
}

static void plot(unsigned char col, int row, unsigned char ch)
{
    if (row >= 0 && row < ROWS)
        VIDRAM[row * COLS + col] = ch;
}

static void print_at(unsigned int pos, const char *s)
{
    while (*s && pos < SCREEN_SZ)
        VIDRAM[pos++] = (unsigned char)*s++;
}

static void delay(unsigned int n)
{
    volatile unsigned int i;
    for (i = 0; i < n; i++)
        ;
}

int main(void)
{
    unsigned char i, j;
    int y, d;
    unsigned int seed = 0;

    /* --- Title screen --- */

    memset(VIDRAM, ' ', SCREEN_SZ);
    print_at(7 * COLS + 23, "*** THE MATRIX ***");
    print_at(9 * COLS + 24, "PRESS ANY KEY...");

    /* Spin until keypress; the count becomes the RNG seed */
    while (!any_key())
        seed++;
    srand(seed);

    /* Debounce */
    while (any_key())
        ;
    delay(10000);

    /* --- Initialise --- */

    memset(VIDRAM, ' ', SCREEN_SZ);

    for (i = 0; i < NUM_DROPS; i++)
        init_drop(i);

    /* --- Main loop --- */

    for (;;) {
        for (i = 0; i < NUM_DROPS; i++) {
            if (--cnt[i])
                continue;
            cnt[i] = spd[i];

            head[i]++;
            tail[i]++;

            /* Bright head: full block character (191) */
            plot(i, head[i], 176);

            /* Convert previous head into a random trail character */
            plot(i, head[i] - 1, rand_char());

            /* Erase tail */
            plot(i, tail[i], ' ');

            if (tail[i] >= ROWS)
                init_drop(i);
        }

        /* Mutate random characters inside visible trails */
        for (j = 0; j < MUTATIONS; j++) {
            i = (unsigned char)(rand() % NUM_DROPS);
            d = head[i] - tail[i];
            if (d > 2) {
                y = tail[i] + 1 + (rand() % (d - 1));
                if (y < head[i])
                    plot(i, y, rand_char());
            }
        }

        delay(FRAME_DELAY);

        if (any_key())
            break;
    }

    /* --- Exit screen --- */

    memset(VIDRAM, ' ', SCREEN_SZ);
    print_at(7 * COLS + 21, "THE MATRIX HAS YOU...");

    return 0;
}
