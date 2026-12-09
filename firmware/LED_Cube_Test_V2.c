/* =====================================================================
 *  LED_Cube_Test_V2.c
 *  Hardware test for the 8x8x8 LED cube board (STC12C5A60S2, 22.1184 MHz)
 *
 *  WHAT IT DOES (repeats forever, and reports each step on the serial port)
 *    1. LAYERS : lights each whole layer in turn, 1.5 s each
 *    2. COLUMNS: walks one column at a time (all 8 layers of it), 0.7 s each,
 *                through every output of every 74HC595
 *
 *  BOARD WIRING (traced with a meter)
 *    595 shift clock  = P3.7 (STC pin 17)    all eight 595s
 *    595 latch        = P3.6 (STC pin 16)    all eight 595s
 *    595 /OE          = GND (always on)      595 /MR = +5 V
 *    Four chains of two 595s, each with its own data line:
 *      chain A: P1.4 (pin 5)  -> U7  -> U8
 *      chain B: P1.6 (pin 7)  -> U9  -> U10
 *      chain C: P1.7 (pin 8)  -> U12 -> U13
 *      chain D: P0.7 (pin 32) -> U14 -> U15
 *    Layer switches: P2.0 .. P2.7 (pins 21-28)
 *      U1 = layers 1-2, U2 = 3-4, U3 = 5-6, U4 = 7-8
 *
 *  V2: for a COMMON-CATHODE cube. U1-U4 replaced with AOSD32334C dual
 *      N-channel MOSFETs, sources (pins 1, 3) lifted and wired to GND.
 *      A layer is on when its P2 pin is HIGH; the 595s SOURCE current
 *      into the anode columns (output HIGH = LED on). The layer and 595
 *      pins are set to push-pull so the MOSFET gates switch cleanly.
 *
 *  BUILD
 *    sdcc -mmcs51 LED_Cube_Test_V2.c
 *    packihx LED_Cube_Test_V2.ihx > LED_Cube_Test_V2.hex
 *  FLASH
 *    stcgal -P stc12 -p COM9 LED_Cube_Test_V2.hex   (then power-cycle with SW1)
 *  WATCH THE REPORT
 *    python -m serial.tools.miniterm COM9 9600       (Ctrl+] to quit)
 *    Close it before flashing again: only one program can use COM9.
 * ===================================================================== */

#include <8051.h>
#include <stdint.h>

/* ---------------------------------------------------------------------
 *  POLARITY: change these if the test shows nothing or shows it inverted
 * --------------------------------------------------------------------- */
#define LAYER_ON   1   /* level on P2.x that turns a layer ON.  1 = N-channel gate driven high */
#define COLUMN_ON  1   /* level on a 595 output that turns a column ON. 1 = output sources current */

/* Timing */
#define LAYER_TIME_MS   1500
#define COLUMN_TIME_MS  700

/* ---------------------------------------------------------------------
 *  Pins
 * --------------------------------------------------------------------- */
__sbit __at (0x94) DATA_A;     /* P1.4 */
__sbit __at (0x96) DATA_B;     /* P1.6 */
__sbit __at (0x97) DATA_C;     /* P1.7 */
__sbit __at (0x87) DATA_D;     /* P0.7 */
__sbit __at (0xB7) SHIFT_CLK;  /* P3.7 */
__sbit __at (0xB6) LATCH;      /* P3.6 */
#define LAYER_PORT P2

/* STC12 port mode registers (not in 8051.h). Mode: M1=0, M0=1 -> push-pull */
__sfr __at (0x93) P0M1;
__sfr __at (0x94) P0M0;
__sfr __at (0x91) P1M1;
__sfr __at (0x92) P1M0;
__sfr __at (0x95) P2M1;
__sfr __at (0x96) P2M0;
__sfr __at (0xB1) P3M1;
__sfr __at (0xB2) P3M0;

/* ---------------------------------------------------------------------
 *  Frame buffer: frame[layer][byte], 1 = LED on
 *  byte = chain * 2 + chip, chip 0 = first 595 in the chain, 1 = second
 *  bit  = 595 output Q0..Q7
 *    byte 0: U7   byte 1: U8   (chain A)
 *    byte 2: U9   byte 3: U10  (chain B)
 *    byte 4: U12  byte 5: U13  (chain C)
 *    byte 6: U14  byte 7: U15  (chain D)
 * --------------------------------------------------------------------- */
__data volatile uint8_t frame[8][8];
volatile uint8_t  layer = 0;
volatile uint16_t ms_ticks = 0;

#if COLUMN_ON
  #define COL_XOR 0x00
#else
  #define COL_XOR 0xFF
#endif

/* ---------------------------------------------------------------------
 *  Timer 0, every 1 ms: show the next layer (8 layers -> 125 frames/s)
 * --------------------------------------------------------------------- */
/* 22.1184 MHz / 12 = 1.8432 MHz; 1 ms = 1843 counts */
#define T0_RELOAD (65536 - 1843)

void timer0_isr(void) __interrupt(1)
{
    uint8_t a1, b1, c1, d1, a0, b0, c0, d0, i;
    __data volatile uint8_t *f;

    TH0 = T0_RELOAD >> 8;
    TL0 = T0_RELOAD & 0xFF;

    /* all layers off while the columns change */
    LAYER_PORT = LAYER_ON ? 0x00 : 0xFF;

    f = frame[layer];
    a1 = f[1] ^ COL_XOR;  b1 = f[3] ^ COL_XOR;  c1 = f[5] ^ COL_XOR;  d1 = f[7] ^ COL_XOR;
    a0 = f[0] ^ COL_XOR;  b0 = f[2] ^ COL_XOR;  c0 = f[4] ^ COL_XOR;  d0 = f[6] ^ COL_XOR;

    /* second chip of each chain first, MSB first, so Q7 of it is shifted in first */
    for (i = 0; i < 8; i++) {
        DATA_A = (a1 & 0x80) ? 1 : 0;  a1 <<= 1;
        DATA_B = (b1 & 0x80) ? 1 : 0;  b1 <<= 1;
        DATA_C = (c1 & 0x80) ? 1 : 0;  c1 <<= 1;
        DATA_D = (d1 & 0x80) ? 1 : 0;  d1 <<= 1;
        SHIFT_CLK = 1;  SHIFT_CLK = 0;
    }
    for (i = 0; i < 8; i++) {
        DATA_A = (a0 & 0x80) ? 1 : 0;  a0 <<= 1;
        DATA_B = (b0 & 0x80) ? 1 : 0;  b0 <<= 1;
        DATA_C = (c0 & 0x80) ? 1 : 0;  c0 <<= 1;
        DATA_D = (d0 & 0x80) ? 1 : 0;  d0 <<= 1;
        SHIFT_CLK = 1;  SHIFT_CLK = 0;
    }
    LATCH = 1;  LATCH = 0;

    /* this layer on */
#if LAYER_ON
    LAYER_PORT = (uint8_t)(1 << layer);
#else
    LAYER_PORT = (uint8_t)~(1 << layer);
#endif

    layer = (layer + 1) & 7;
    ms_ticks++;
}

/* ---------------------------------------------------------------------
 *  Serial port: 9600 baud, 8N1, Timer 1 (22.1184 MHz / 12 / 32 / 6 = 9600)
 * --------------------------------------------------------------------- */
void uart_init(void)
{
    SCON = 0x50;            /* mode 1, receiver on */
    TH1  = 0xFA;            /* 256 - 6 */
    TL1  = 0xFA;
    TR1  = 1;
}

void uart_char(char c)
{
    TI = 0;
    SBUF = c;
    while (!TI) ;
}

void uart_str(const char *s)
{
    while (*s) uart_char(*s++);
}

void uart_num(uint8_t n)
{
    if (n >= 10) uart_char('0' + n / 10);
    uart_char('0' + n % 10);
}

/* ---------------------------------------------------------------------
 *  Helpers
 * --------------------------------------------------------------------- */
void wait_ms(uint16_t ms)
{
    uint16_t start;
    EA = 0; start = ms_ticks; EA = 1;
    for (;;) {
        uint16_t now;
        EA = 0; now = ms_ticks; EA = 1;
        if ((uint16_t)(now - start) >= ms) break;
    }
}

void clear_frame(void)
{
    uint8_t l, b;
    for (l = 0; l < 8; l++)
        for (b = 0; b < 8; b++)
            frame[l][b] = 0;
}

const char * const chip_name[8] = {
    "A U7 ", "A U8 ", "B U9 ", "B U10", "C U12", "C U13", "D U14", "D U15"
};

/* ---------------------------------------------------------------------
 *  Main
 * --------------------------------------------------------------------- */
void main(void)
{
    uint8_t l, b, bit;

    LAYER_PORT = LAYER_ON ? 0x00 : 0xFF;   /* all layers off */

    /* push-pull outputs: all of P2 (layer gates), P1.4/P1.6/P1.7 and P0.7
       (595 data), P3.6/P3.7 (latch, clock). P3.0/P3.1 (serial) untouched. */
    P2M1 = 0x00;  P2M0 = 0xFF;
    P1M1 &= ~0xD0;  P1M0 |= 0xD0;
    P0M1 &= ~0x80;  P0M0 |= 0x80;
    P3M1 &= ~0xC0;  P3M0 |= 0xC0;

    SHIFT_CLK = 0;
    LATCH = 0;
    clear_frame();

    TMOD = 0x21;            /* timer 1: 8-bit auto-reload (baud), timer 0: 16-bit */
    TH0 = T0_RELOAD >> 8;
    TL0 = T0_RELOAD & 0xFF;
    uart_init();
    ET0 = 1;
    TR0 = 1;
    EA  = 1;

    uart_str("\r\n\r\nLED cube test V2 (common cathode)\r\n");

    for (;;) {
        /* 1. each layer, all 64 columns */
        uart_str("\r\n--- LAYERS ---\r\n");
        for (l = 0; l < 8; l++) {
            clear_frame();
            for (b = 0; b < 8; b++) frame[l][b] = 0xFF;
            uart_str("Layer ");  uart_num(l + 1);
            uart_str("  (P2.");  uart_num(l);  uart_str(")\r\n");
            wait_ms(LAYER_TIME_MS);
        }

        /* 2. each column, all 8 layers */
        uart_str("\r\n--- COLUMNS ---\r\n");
        for (b = 0; b < 8; b++) {
            for (bit = 0; bit < 8; bit++) {
                clear_frame();
                for (l = 0; l < 8; l++) frame[l][b] = (uint8_t)(1 << bit);
                uart_str("Column ");  uart_num(b * 8 + bit + 1);
                uart_str(": chain ");  uart_str(chip_name[b]);
                uart_str(" Q");  uart_num(bit);  uart_str("\r\n");
                wait_ms(COLUMN_TIME_MS);
            }
        }
    }
}
