#include "system.h"
#include "sys/alt_stdio.h"
#include "altera_avalon_pio_regs.h"

int main () {
    int flag;
    alt_putstr("Led and switch test\n");
    while (1) {
        flag = IORD_ALTERA_AVALON_PIO_DATA(SWITCHES_BASE);
        IOWR_ALTERA_AVALON_PIO_DATA(LEDS_BASE, flag & 0xff);
    }
}
