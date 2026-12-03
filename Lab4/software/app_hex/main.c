#include "system.h"
#include "sys/alt_stdio.h"
#include "altera_avalon_pio_regs.h"

unsigned char table[16]={0x40, 0x79, 0x24, 0x30, 0x19, 0x12, 0x02, 0x78, 0x00, 0x10, 0x08, 0x03, 0x46, 0x21, 0x06, 0x0e};

void display(unsigned char bcd) {
    IOWR_ALTERA_AVALON_PIO_DATA(HEX4_BASE, table[bcd&0x0f]&0x7f);
}

int main () {
    int flag;
    while (1) {
        flag = IORD_ALTERA_AVALON_PIO_DATA(SWITCHES_BASE);
        display(flag >> 4);
    }
}