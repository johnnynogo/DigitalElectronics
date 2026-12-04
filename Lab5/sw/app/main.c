/*
 * Lab 5 - Do it yourself
 *  - 15 approximations of e, each timed with the performance counter
 *  - "dIGELn" on HEX5..HEX0, rotating every 0.5 s:
 *      KEY(2) -> rotate right, KEY(1) -> rotate left, no key -> still
 */
#include <stdio.h>
#include "system.h"
#include "altera_avalon_pio_regs.h"
#include "altera_avalon_timer_regs.h"
#include "altera_avalon_performance_counter.h"
#include "sys/alt_irq.h"

#define N_ITER 15

/* 7-segment codes, active-low, bit0 = a ... bit6 = g */
#define SEG_d 0x21
#define SEG_I 0x79
#define SEG_G 0x42
#define SEG_E 0x06
#define SEG_L 0x47
#define SEG_n 0x2B

static const unsigned char word[6] = { SEG_d, SEG_I, SEG_G, SEG_E, SEG_L, SEG_n };

volatile int key_edge = 0;   /* written by button ISR: bit0 = KEY(1), bit1 = KEY(2) */
volatile int offset   = 0;   /* rotation position, 0..5 */

/* ---------- display ---------- */
static void show_word(int off)
{
    /* HEX5 shows word[(0+off)%6], HEX4 word[(1+off)%6], ... HEX0 word[(5+off)%6] */
    IOWR_ALTERA_AVALON_PIO_DATA(HEX5_BASE, word[(0 + off) % 6]);
    IOWR_ALTERA_AVALON_PIO_DATA(HEX4_BASE, word[(1 + off) % 6]);
    IOWR_ALTERA_AVALON_PIO_DATA(HEX3_BASE, word[(2 + off) % 6]);
    IOWR_ALTERA_AVALON_PIO_DATA(HEX2_BASE, word[(3 + off) % 6]);
    IOWR_ALTERA_AVALON_PIO_DATA(HEX1_BASE, word[(4 + off) % 6]);
    IOWR_ALTERA_AVALON_PIO_DATA(HEX0_BASE, word[(5 + off) % 6]);
}

/* ---------- timer: every 0.5 s ---------- */
static void timer_isr(void *context)
{
    IOWR_ALTERA_AVALON_TIMER_STATUS(TIMER_0_BASE, 0x00);   /* clear interrupt */

    if (key_edge & 0x2)            /* KEY(2) last pressed: rotate right */
        offset = (offset + 5) % 6;
    else if (key_edge & 0x1)       /* KEY(1) last pressed: rotate left  */
        offset = (offset + 1) % 6;
    /* no key pressed yet: stay still */

    show_word(offset);
}

static void init_timer(void)
{
    IOWR_ALTERA_AVALON_TIMER_CONTROL(TIMER_0_BASE, ALTERA_AVALON_TIMER_CONTROL_STOP_MSK);
    IOWR_ALTERA_AVALON_TIMER_STATUS(TIMER_0_BASE, 0x00);

    /* 0.5 s * 50 MHz = 25 000 000 = 0x017D7840 */
    IOWR_ALTERA_AVALON_TIMER_PERIODL(TIMER_0_BASE, 0x7840);
    IOWR_ALTERA_AVALON_TIMER_PERIODH(TIMER_0_BASE, 0x017D);

    if (alt_ic_isr_register(TIMER_0_IRQ_INTERRUPT_CONTROLLER_ID, TIMER_0_IRQ,
                            timer_isr, NULL, NULL) == 0)
        printf("Timer ISR registered\n");

    IOWR_ALTERA_AVALON_TIMER_CONTROL(TIMER_0_BASE,
        ALTERA_AVALON_TIMER_CONTROL_ITO_MSK |
        ALTERA_AVALON_TIMER_CONTROL_CONT_MSK |
        ALTERA_AVALON_TIMER_CONTROL_START_MSK);
}

/* ---------- buttons ---------- */
static void button_isr(void *context)
{
    int edges = IORD_ALTERA_AVALON_PIO_EDGE_CAP(KEYS_BASE);
    IOWR_ALTERA_AVALON_PIO_EDGE_CAP(KEYS_BASE, 0x3);       /* clear */

    if (edges & 0x2)       key_edge = 0x2;   /* KEY(2) */
    else if (edges & 0x1)  key_edge = 0x1;   /* KEY(1) */
}

static void init_buttons(void)
{
    IOWR_ALTERA_AVALON_PIO_EDGE_CAP(KEYS_BASE, 0x3);

    if (alt_ic_isr_register(KEYS_IRQ_INTERRUPT_CONTROLLER_ID, KEYS_IRQ,
                            button_isr, NULL, NULL) == 0)
        printf("Button ISR registered\n");

    IOWR_ALTERA_AVALON_PIO_IRQ_MASK(KEYS_BASE, 0x3);
}

/* ---------- main ---------- */
int main(void)
{
    alt_irq_context context;
    long cycles;
    int n, i;

    printf("Lab 5 - approximations of e\n");

    context = alt_irq_disable_all();
    show_word(0);
    init_timer();
    init_buttons();
    alt_irq_enable_all(context);

    for (n = 0; n < N_ITER; n++)
    {
        double e, term;

        /* interrupts off only during the measured section */
        context = alt_irq_disable_all();

        PERF_RESET(PERFORMANCE_COUNTER_0_BASE);
        PERF_START_MEASURING(PERFORMANCE_COUNTER_0_BASE);
        PERF_BEGIN(PERFORMANCE_COUNTER_0_BASE, 1);

        e = 0.0;
        term = 1.0;                    /* 1/0! */
        for (i = 0; i <= n; i++)
        {
            if (i > 0)
                term = term / i;       /* 1/i! = (1/(i-1)!) / i */
            e += term;
        }

        PERF_END(PERFORMANCE_COUNTER_0_BASE, 1);
        PERF_STOP_MEASURING(PERFORMANCE_COUNTER_0_BASE);

        alt_irq_enable_all(context);

        cycles = (long)perf_get_section_time((void *)PERFORMANCE_COUNTER_0_BASE, 1);
        printf("n=%2d  e=%.10f  time=%ld cycles (%ld us)\n",
               n, e, cycles, cycles / 50);
    }

    while (1);   /* rotation continues under interrupts */
    return 0;
}