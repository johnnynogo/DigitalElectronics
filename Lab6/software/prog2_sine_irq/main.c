#include <stdio.h>
#include "system.h"
#include "altera_avalon_pio_regs.h"
#include "altera_avalon_timer_regs.h"
#include "sys/alt_irq.h"
#include "sinus.h"                 /* 20-sample sine table, offset 127 */

#define N_SAMPLES 20

static volatile int idx = 0;       /* next sample to send */

/* ---------- timer interrupt: runs once per timer period ---------- */
static void timer_isr(void *context)
{
    /* clear the timeout flag, otherwise the interrupt fires again at once */
    IOWR_ALTERA_AVALON_TIMER_STATUS(TIMER_0_BASE, 0);

    /* send the current sample to both converters */
    IOWR_ALTERA_AVALON_PIO_DATA(VALUE_BASE, samples[idx]);

    /* step through the table cyclically */
    idx++;
    if (idx >= N_SAMPLES) {
        idx = 0;
    }
}

/* ---------- set the timer to interrupt at freq_hz ---------- */
static void set_timer_freq(int freq_hz)
{
    /* the timer counts period..0, i.e. period + 1 clocks per interrupt */
    unsigned int period = TIMER_0_FREQ / freq_hz - 1;

    IOWR_ALTERA_AVALON_TIMER_CONTROL(TIMER_0_BASE, ALTERA_AVALON_TIMER_CONTROL_STOP_MSK);
    IOWR_ALTERA_AVALON_TIMER_PERIODL(TIMER_0_BASE, period & 0xFFFF);
    IOWR_ALTERA_AVALON_TIMER_PERIODH(TIMER_0_BASE, period >> 16);
    IOWR_ALTERA_AVALON_TIMER_CONTROL(TIMER_0_BASE,
          ALTERA_AVALON_TIMER_CONTROL_ITO_MSK     /* interrupt on timeout */
        | ALTERA_AVALON_TIMER_CONTROL_CONT_MSK    /* reload and keep running */
        | ALTERA_AVALON_TIMER_CONTROL_START_MSK); /* start counting */
}

/* ---------- one-time setup ---------- */
static void init_timer(void)
{
    int test;

    IOWR_ALTERA_AVALON_TIMER_CONTROL(TIMER_0_BASE, ALTERA_AVALON_TIMER_CONTROL_STOP_MSK);
    IOWR_ALTERA_AVALON_TIMER_STATUS(TIMER_0_BASE, 0);

    test = alt_ic_isr_register(TIMER_0_IRQ_INTERRUPT_CONTROLLER_ID, TIMER_0_IRQ,
                               timer_isr, NULL, NULL);
    if (test == 0) {
        printf("Timer interrupt routine registered\n");
    } else {
        printf("Could not register timer interrupt\n");
    }

    set_timer_freq(100);
}

/* ---------- read one integer, discarding bad input ---------- */
static int read_int(const char *prompt, int *out)
{
    printf("%s", prompt);
    if (scanf("%d", out) != 1) {
        while (getchar() != '\n');   /* throw away the rest of the line */
        return 0;
    }
    return 1;
}

int main(void)
{
    int f0_sel;
    int freq_hz;

    printf("Lab 6: sine output\n");
    IOWR_ALTERA_AVALON_PIO_DATA(F0_SEL_BASE, 0);   /* start at 400 kHz */
    init_timer();                                  /* start at 100 Hz */

    while (1) {
        if (!read_int("f0 (0=400k, 1=200k, 2=100k, 3=50k): ", &f0_sel) ||
            !read_int("Timer frequency in Hz (100-1000): ", &freq_hz)) {
            printf("Not a number.\n");
            continue;
        }

        if (f0_sel < 0 || f0_sel > 3 || freq_hz < 100 || freq_hz > 1000) {
            printf("Not in range.\n");
            continue;
        }

        IOWR_ALTERA_AVALON_PIO_DATA(F0_SEL_BASE, f0_sel);
        set_timer_freq(freq_hz);
        printf("f0 setting = %d, timer = %d Hz\n", f0_sel, freq_hz);
    }

    return 0;
}