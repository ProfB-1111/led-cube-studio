/* =====================================================================
 *  LED_Cube_Player_V2.c
 *  Animation player + live-stream receiver for the 8x8x8 LED cube
 *  STC12C5A60S2 @ 22.1184 MHz, common-cathode cube (AOSD32334C layer FETs)
 *
 *  TWO MODES
 *    PLAY : plays the animation stored in flash at ANIM_BASE (0x2000),
 *           looping forever. With no animation stored, sweeps the layers.
 *    LIVE : shows frames streamed over the serial port (LED Cube Studio).
 *           Falls back to PLAY 2 s after the last live frame.
 *
 *  This firmware is never edited by hand to change animations:
 *  LED Cube Studio appends the animation to this program's hex file.
 *
 *  ANIMATION BLOCK (flash, little-endian)
 *    0x2000  "CUBE"            magic
 *    0x2004  version (1)
 *    0x2005  frame count (uint16)
 *    0x2007  flags (reserved)
 *    0x2010  frame 0: duration ms (uint16) + 64 bytes raw frame
 *            frame 1 ...       (66 bytes per frame, up to 806 frames)
 *
 *  RAW FRAME: 64 bytes = 8 layers x 8 bytes, byte = layer*8 + chain*2 + chip
 *    chip 0/1 = first/second 595 of the chain, bit n = output Qn, 1 = LED on
 *    (layer 0 = P2.0). Voxel -> bit mapping is done by LED Cube Studio.
 *
 *  SERIAL, 115200 8N1 (Timer 1 in 1T mode)
 *    A5 'F' <64 bytes> <sum>  show a frame (sum = ('F' + bytes) & 0xFF)
 *    A5 'P'                    ping, reply "CUBE-PLAYER V2 frames=N"
 *    A5 'R'                    resume stored animation now
 *    A5 'B' 'I' 'S' 'P'        clear the cube, wait 500 ms, reset into the
 *                              STC bootloader (LED Cube Studio "Flash to
 *                              cube"; no power cycle needed)
 *
 *  V2: added the 'B' (boot to ISP) command; ID string is now "PLAYER V2".
 *
 *  BUILD
 *    sdcc -mmcs51 --code-size 0x2000 LED_Cube_Player_V2.c
 *    packihx LED_Cube_Player_V2.ihx > LED_Cube_Player_V2.hex
 *  (--code-size makes the linker fail if code would reach the animation)
 * ===================================================================== */

#include <8051.h>
#include <stdint.h>

#define LAYER_ON   1        /* N-channel layer FETs: gate high = on      */
#define COLUMN_ON  1        /* 595 output high sources the anode column  */

#define ANIM_BASE       0x2000
#define ANIM_FRAMES     0x2010
#define FRAME_BYTES     64
#define FRAME_STRIDE    66
#define LIVE_TIMEOUT_MS 2000
#define DEMO_MS         200

/* ---- pins (traced) ---- */
__sbit __at (0x94) DATA_A;     /* P1.4  chain A: U7  -> U8  */
__sbit __at (0x96) DATA_B;     /* P1.6  chain B: U9  -> U10 */
__sbit __at (0x97) DATA_C;     /* P1.7  chain C: U12 -> U13 */
__sbit __at (0x87) DATA_D;     /* P0.7  chain D: U14 -> U15 */
__sbit __at (0xB7) SHIFT_CLK;  /* P3.7 */
__sbit __at (0xB6) LATCH;      /* P3.6 */
#define LAYER_PORT P2

/* ---- STC12 extra SFRs ---- */
__sfr __at (0x8E) AUXR;        /* bit 6 T1x12: timer 1 at 1T */
__sfr __at (0x93) P0M1;
__sfr __at (0x94) P0M0;
__sfr __at (0x91) P1M1;
__sfr __at (0x92) P1M0;
__sfr __at (0x95) P2M1;
__sfr __at (0x96) P2M0;
__sfr __at (0xB1) P3M1;
__sfr __at (0xB2) P3M0;
__sfr __at (0xC7) IAP_CONTR;   /* 0x60 = SWBS|SWRST: software reset into ISP */

#if COLUMN_ON
  #define COL_XOR 0x00
#else
  #define COL_XOR 0xFF
#endif

/* ---- buffers ---- */
__idata volatile uint8_t frame[FRAME_BYTES];   /* what the ISR shows   */
__xdata uint8_t stage[FRAME_BYTES];            /* next frame           */

#define RX_SIZE 128
#define RX_MASK (RX_SIZE - 1)
__xdata volatile uint8_t rx_buf[RX_SIZE];
volatile uint8_t rx_head = 0;
uint8_t rx_tail = 0;
volatile __bit tx_busy = 0;

volatile uint8_t  layer = 0;
volatile uint16_t ms_ticks = 0;

/* =====================================================================
 *  Timer 0, every 1 ms: multiplex one layer (125 Hz full refresh)
 * ===================================================================== */
#define T0_RELOAD (65536 - 1843)   /* 22.1184 MHz / 12 = 1843.2 counts/ms */

void timer0_isr(void) __interrupt(1)
{
    uint8_t a1, b1, c1, d1, a0, b0, c0, d0, i;
    __idata volatile uint8_t *f;

    TH0 = T0_RELOAD >> 8;
    TL0 = T0_RELOAD & 0xFF;

    LAYER_PORT = LAYER_ON ? 0x00 : 0xFF;           /* blank while shifting */

    f = &frame[layer << 3];
    a1 = f[1] ^ COL_XOR;  b1 = f[3] ^ COL_XOR;  c1 = f[5] ^ COL_XOR;  d1 = f[7] ^ COL_XOR;
    a0 = f[0] ^ COL_XOR;  b0 = f[2] ^ COL_XOR;  c0 = f[4] ^ COL_XOR;  d0 = f[6] ^ COL_XOR;

    for (i = 0; i < 8; i++) {                       /* second chip first */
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

#if LAYER_ON
    LAYER_PORT = (uint8_t)(1 << layer);
#else
    LAYER_PORT = (uint8_t)~(1 << layer);
#endif
    layer = (layer + 1) & 7;
    ms_ticks++;
}

/* =====================================================================
 *  UART, 115200 baud: Timer 1 mode 2 at 1T, 22118400 / 32 / 6 = 115200
 * ===================================================================== */
void uart_isr(void) __interrupt(4)
{
    if (RI) {
        RI = 0;
        rx_buf[rx_head] = SBUF;
        rx_head = (rx_head + 1) & RX_MASK;
    }
    if (TI) {
        TI = 0;
        tx_busy = 0;
    }
}

void uart_char(char c)
{
    while (tx_busy) ;
    tx_busy = 1;
    SBUF = c;
}

void uart_str(const char *s)
{
    while (*s) uart_char(*s++);
}

void uart_u16(uint16_t n)
{
    char d[5];
    uint8_t k = 0;
    do { d[k++] = '0' + (n % 10); n /= 10; } while (n);
    while (k) uart_char(d[--k]);
}

/* =====================================================================
 *  Helpers
 * ===================================================================== */
uint16_t ticks(void)
{
    uint16_t t;
    EA = 0;  t = ms_ticks;  EA = 1;
    return t;
}

void commit_stage(void)                 /* stage -> display, atomically */
{
    uint8_t i;
    EA = 0;
    for (i = 0; i < FRAME_BYTES; i++) frame[i] = stage[i];
    EA = 1;
}

/* ---- stored animation ---- */
uint16_t anim_count = 0;                /* 0 = none stored */
uint16_t play_index = 0;
uint16_t play_start = 0;
uint16_t play_dur   = 0;

void anim_check(void)
{
    __code uint8_t *h = (__code uint8_t *)ANIM_BASE;
    anim_count = 0;
    if (h[0] == 'C' && h[1] == 'U' && h[2] == 'B' && h[3] == 'E' && h[4] == 1)
        anim_count = h[5] | ((uint16_t)h[6] << 8);
}

void show_play_frame(void)              /* load frame play_index */
{
    uint8_t i;
    if (anim_count) {
        __code uint8_t *p = (__code uint8_t *)ANIM_FRAMES + (uint16_t)play_index * FRAME_STRIDE;
        play_dur = p[0] | ((uint16_t)p[1] << 8);
        if (play_dur == 0) play_dur = 1;
        p += 2;
        for (i = 0; i < FRAME_BYTES; i++) stage[i] = p[i];
    } else {                            /* demo: one full layer at a time */
        play_dur = DEMO_MS;
        for (i = 0; i < FRAME_BYTES; i++)
            stage[i] = ((i >> 3) == (uint8_t)(play_index & 7)) ? 0xFF : 0x00;
    }
    commit_stage();
    play_start = ticks();
}

void next_play_frame(void)
{
    play_index++;
    if (anim_count ? (play_index >= anim_count) : (play_index >= 8)) play_index = 0;
    show_play_frame();
}

/* =====================================================================
 *  Serial command parser
 * ===================================================================== */
#define MODE_PLAY 0
#define MODE_LIVE 1
uint8_t  mode = MODE_PLAY;
uint16_t live_last = 0;

void start_play(void)
{
    mode = MODE_PLAY;
    play_index = 0;
    show_play_frame();
}

void send_id(void)
{
    uart_str("CUBE-PLAYER V2 frames=");
    uart_u16(anim_count);
    uart_str("\r\n");
}

#define ST_SYNC 0
#define ST_CMD  1
#define ST_DATA 2
#define ST_SUM  3
#define ST_BOOT 4
uint8_t st = ST_SYNC;
uint8_t n_rx = 0;
uint8_t sum = 0;

/* Blank the cube, wait 500 ms, then reset into the bootloader (does not
 * return). The wait gives the Studio time to reopen the port at 2400 baud
 * and start sending 0x7F, which the bootloader looks for right after reset. */
void boot_to_isp(void)
{
    uint16_t n;
    uint8_t i;
    EA = 0;
    LAYER_PORT = LAYER_ON ? 0x00 : 0xFF;
    DATA_A = 0; DATA_B = 0; DATA_C = 0; DATA_D = 0;
    for (i = 0; i < 16; i++) { SHIFT_CLK = 1; SHIFT_CLK = 0; }
    LATCH = 1;  LATCH = 0;              /* all columns off while in ISP */
    for (n = 0; n < 500; n++) {         /* timer 0 still runs: 1 overflow = 1 ms */
        TF0 = 0;
        while (!TF0) ;
        TH0 = T0_RELOAD >> 8;
        TL0 = T0_RELOAD & 0xFF;
    }
    IAP_CONTR = 0x60;                   /* SWBS + SWRST */
    for (;;) ;
}

__code const char boot_key[3] = { 'I', 'S', 'P' };

void parse_byte(uint8_t c)
{
    switch (st) {
    case ST_SYNC:
        if (c == 0xA5) st = ST_CMD;
        break;
    case ST_CMD:
        st = ST_SYNC;
        if (c == 'F')      { st = ST_DATA; n_rx = 0; sum = 'F'; }
        else if (c == 'P') send_id();
        else if (c == 'R') start_play();
        else if (c == 'B') { st = ST_BOOT; n_rx = 0; }
        else if (c == 0xA5) st = ST_CMD;          /* repeated sync byte */
        break;
    case ST_DATA:
        stage[n_rx++] = c;
        sum += c;
        if (n_rx == FRAME_BYTES) st = ST_SUM;
        break;
    case ST_SUM:
        st = ST_SYNC;
        if (c == sum) {
            commit_stage();
            mode = MODE_LIVE;
            live_last = ticks();
        }
        break;
    case ST_BOOT:
        if (c != boot_key[n_rx]) { st = (c == 0xA5) ? ST_CMD : ST_SYNC; break; }
        if (++n_rx == 3) boot_to_isp();
        break;
    }
}

/* =====================================================================
 *  Main
 * ===================================================================== */
void main(void)
{
    LAYER_PORT = LAYER_ON ? 0x00 : 0xFF;

    /* push-pull: P2 (layer gates), P1.4/6/7 + P0.7 (595 data), P3.6/7 */
    P2M1 = 0x00;    P2M0 = 0xFF;
    P1M1 &= ~0xD0;  P1M0 |= 0xD0;
    P0M1 &= ~0x80;  P0M0 |= 0x80;
    P3M1 &= ~0xC0;  P3M0 |= 0xC0;
    SHIFT_CLK = 0;
    LATCH = 0;

    TMOD = 0x21;                    /* T1: 8-bit reload (baud), T0: 16-bit */
    TH0 = T0_RELOAD >> 8;
    TL0 = T0_RELOAD & 0xFF;
    AUXR |= 0x40;                   /* T1x12: timer 1 at 1T -> 115200 */
    SCON = 0x50;                    /* mode 1, receive on */
    TH1 = 0xFA;
    TL1 = 0xFA;
    TR1 = 1;
    PS  = 1;                        /* serial above timer 0: no lost bytes */
    ES  = 1;
    ET0 = 1;
    TR0 = 1;
    EA  = 1;

    anim_check();
    send_id();
    start_play();

    for (;;) {
        while (rx_tail != rx_head) {
            parse_byte(rx_buf[rx_tail]);
            rx_tail = (rx_tail + 1) & RX_MASK;
        }
        if (mode == MODE_LIVE) {
            if ((uint16_t)(ticks() - live_last) >= LIVE_TIMEOUT_MS) start_play();
        } else if ((uint16_t)(ticks() - play_start) >= play_dur) {
            next_play_frame();
        }
    }
}
