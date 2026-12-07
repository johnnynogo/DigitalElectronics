#include <stdio.h>
#include "system.h"
#include "altera_avalon_pio_regs.h"

int main(void)
{
    int value;
    int f0_sel;

    printf("Lab 6: PWM / PDM DAC\n");

    while (1) {
        printf("Value to convert (0-255): ");
        if (scanf("%d", &value) != 1) {
            printf("Not a number.\n");
            while (getchar() != '\n');
            continue;
        }

        printf("f0 (0=400k, 1=200k, 2=100k, 3=50k): ");
        if (scanf("%d", &f0_sel) != 1) {
            printf("Not a number.\n");
            while (getchar() != '\n');
            continue;
        }

        if (value < 0 || value > 255 || f0_sel < 0 || f0_sel > 3) {
            printf("Not in range.\n");
            continue;
        }

        IOWR_ALTERA_AVALON_PIO_DATA(VALUE_BASE, value);
        IOWR_ALTERA_AVALON_PIO_DATA(F0_SEL_BASE, f0_sel);

        printf("Output: value = %d, f0 setting = %d\n", value, f0_sel);
    }

    return 0;
}