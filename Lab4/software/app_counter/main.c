#include "system.h"
#include "altera_avalon_pio_regs.h"

unsigned char table[16] = {0x40, 0x79, 0x24, 0x30, 0x19, 0x12, 0x02, 0x78,
                           0x00, 0x10, 0x08, 0x03, 0x46, 0x21, 0x06, 0x0e};

int main(void)
{
    unsigned int count = 0;
    unsigned int keys;
    unsigned int now;
    unsigned int prev = 1;              // KEY(2) released = 1 (active-low)

    while (1) {
        keys = IORD_ALTERA_AVALON_PIO_DATA(KEYS_BASE);
        now  = keys & 0x1;              // bit 0 = KEY(2)

        if (prev == 1 && now == 0) {    // 1 -> 0: KEY(2) just pressed
            if (count < 255) {
                count++;
            }
        }
        prev = now;                     // remember for next loop

        if ((keys & 0x2) == 0) {        // bit 1 = KEY(3), 0 = pressed
            count = 0;
        }

        IOWR_ALTERA_AVALON_PIO_DATA(HEX4_BASE, table[count & 0x0F]);         // low digit
        IOWR_ALTERA_AVALON_PIO_DATA(HEX5_BASE, table[(count >> 4) & 0x0F]);  // high digit
    }
}