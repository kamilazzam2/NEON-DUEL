/* =============================================================================
 * NEON DUEL - aplikasi PS (ARM Cortex-A9, standalone)
 * Tugas PS hanya "monitor": menggambar arena berwarna di terminal & meneruskan
 * tombol keyboard. Seluruh aturan game berjalan di PL (hardware).
 * ===========================================================================*/
#include <stdio.h>
#include <stdint.h>
#include "xparameters.h"
#include "xil_io.h"
#include "sleep.h"
#include "xuartps_hw.h"

#define GPIO0   XPAR_AXI_GPIO_0_BASEADDR    /* ch1: ps_cmd (out), ch2: ps_ram (in)     */
#define GPIO1   XPAR_AXI_GPIO_1_BASEADDR    /* ch1: ps_status (in), ch2: ps_info (in)  */
#define CH1     0x00
#define CH2     0x08

#ifdef STDIN_BASEADDRESS
#define UART_BASE STDIN_BASEADDRESS
#else
#define UART_BASE 0xE0001000U
#endif

/* bit ps_cmd */
#define B_START  (1u << 10)
#define B_PAUSE  (1u << 11)
#define B_P1L    (1u << 12)
#define B_P1R    (1u << 13)
#define B_P2L    (1u << 14)
#define B_P2R    (1u << 15)

enum { PH_TITLE = 0, PH_CLEAR = 1, PH_PLAY = 2, PH_ROUND = 3, PH_MATCH = 4 };

/* warna latar ANSI: kosong, P1 (cyan), P2 (magenta), dinding (putih) */
static const char *COLOR[4] = { "\x1b[40m", "\x1b[46m", "\x1b[45m", "\x1b[47m" };

static uint32_t cmd = 0;

static void cmd_write(void)        { Xil_Out32(GPIO0 + CH1, cmd); }
static uint32_t read_status(void)  { return Xil_In32(GPIO1 + CH1); }
static uint32_t read_info(void)    { return Xil_In32(GPIO1 + CH2); }

static void pulse(uint32_t bit)
{
    cmd |= bit;  cmd_write();
    cmd &= ~bit; cmd_write();
}

static unsigned read_cell(unsigned x, unsigned y)
{
    cmd = (cmd & ~0x3FFu) | (y << 5) | x;
    cmd_write();
    (void)Xil_In32(GPIO0 + CH2);              /* baca dummy: beri waktu latency BRAM */
    return Xil_In32(GPIO0 + CH2) & 3u;
}

/* arena mulai di baris terminal ke-3, 1 sel = 2 karakter */
static void goto_cell(unsigned x, unsigned y) { printf("\x1b[%u;%uH", y + 3, 2 * x + 1); }

static void put_cell(unsigned x, unsigned y, unsigned c)
{
    goto_cell(x, y);
    printf("%s  \x1b[0m", COLOR[c]);
}

static void message(const char *m)
{
    printf("\x1b[36;1H\x1b[0m\x1b[K  %s", m);
    printf("\x1b[37;1H\x1b[K  [A/D] P1 kiri/kanan  [J/L] P2 kiri/kanan  [SPASI] start  [P] pause  [R] gambar ulang");
    fflush(stdout);
}

static void hud(uint32_t st, uint32_t info)
{
    unsigned s1 = (st >> 20) & 3u, s2 = (st >> 22) & 3u, spd = (st >> 29) & 7u;
    printf("\x1b[1;1H\x1b[0m\x1b[K  \x1b[36mP1\x1b[0m %u : %u \x1b[35mP2%s\x1b[0m"
           "   Speed %u/8   %s%s",
           s1, s2, (info & (1u << 16)) ? (info & (1u << 17) ? " (BOT SULIT)" : " (BOT MUDAH)") : "",
           spd + 1, (info & (1u << 18)) ? "TURBO " : "", (info & (1u << 19)) ? "[PAUSE]" : "");
    fflush(stdout);
}

/* gambar seluruh arena dari BRAM (dipakai saat ronde mulai / tombol R) */
static void draw_arena(void)
{
    printf("\x1b[0m\x1b[2J");
    for (unsigned y = 0; y < 32; y++) {
        goto_cell(0, y);
        unsigned last = 99;
        for (unsigned x = 0; x < 32; x++) {
            unsigned c = (x == 0 || x == 31 || y == 0 || y == 31) ? 3 : read_cell(x, y);
            if (c != last) { printf("%s", COLOR[c]); last = c; }
            printf("  ");
        }
        printf("\x1b[0m");
    }
    fflush(stdout);
}

static void title_screen(void)
{
    printf("\x1b[0m\x1b[2J\x1b[6;1H");
    printf("\x1b[36m      _   _ _____ ___  _   _    ____  _   _ _____ _\r\n");
    printf("     | \\ | | ____/ _ \\| \\ | |  |  _ \\| | | | ____| |\r\n");
    printf("\x1b[35m     |  \\| |  _|| | | |  \\| |  | | | | | | |  _| | |\r\n");
    printf("     | |\\  | |__| |_| | |\\  |  | |_| | |_| | |___| |___\r\n");
    printf("\x1b[36m     |_| \\_|_____\\___/|_| \\_|  |____/ \\___/|_____|_____|\x1b[0m\r\n\r\n");
    printf("        Game light-cycle 2 pemain - engine 100%% hardware FPGA\r\n\r\n");
    printf("        SW0 = lawan bot | SW1 = bot sulit | SW2 = turbo | SW3 = pause\r\n\r\n");
    printf("        Tekan tombol apa saja di board atau SPASI untuk mulai!\r\n");
    fflush(stdout);
}

int main(void)
{
    unsigned last_phase = 99, last_mcnt = 0xFFFF;

    cmd = 0;
    cmd_write();
    printf("\x1b[?25l");                          /* sembunyikan kursor */

    while (1) {
        /* ----- keyboard ----- */
        if (XUartPs_IsReceiveData(UART_BASE)) {
            char k = (char)XUartPs_RecvByte(UART_BASE);
            switch (k) {
                case 'a': case 'A': pulse(B_P1L); break;
                case 'd': case 'D': pulse(B_P1R); break;
                case 'j': case 'J': pulse(B_P2L); break;
                case 'l': case 'L': pulse(B_P2R); break;
                case ' ': case '\r': pulse(B_START); break;
                case 'p': case 'P': cmd ^= B_PAUSE; cmd_write(); break;
                case 'r': case 'R': draw_arena(); break;
                default: break;
            }
        }

        /* ----- status dari PL ----- */
        uint32_t st    = read_status();
        uint32_t info  = read_info();
        unsigned phase = (st >> 24) & 7u;
        unsigned mcnt  = info & 0xFFFFu;

        /* langkah baru: gambar 2 kepala motor saja (incremental rendering) */
        if ((phase == PH_PLAY || phase == PH_ROUND) && mcnt != last_mcnt) {
            put_cell(st & 31u,         (st >> 5) & 31u,  1);
            put_cell((st >> 10) & 31u, (st >> 15) & 31u, 2);
            hud(st, info);
            last_mcnt = mcnt;
        }

        /* pergantian fase */
        if (phase != last_phase) {
            unsigned res = (st >> 27) & 3u;
            unsigned s1  = (st >> 20) & 3u;
            switch (phase) {
                case PH_TITLE:
                    title_screen();
                    break;
                case PH_PLAY:
                    draw_arena();
                    hud(st, info);
                    message("FIGHT! Jangan sampai nabrak!");
                    last_mcnt = mcnt;
                    break;
                case PH_ROUND:
                    message(res == 1 ? "\x1b[36mP1 MENANG RONDE INI!\x1b[0m" :
                            res == 2 ? "\x1b[35mP2 MENANG RONDE INI!\x1b[0m" :
                                       "\x1b[33mSERI! Tabrakan kepala!\x1b[0m");
                    break;
                case PH_MATCH:
                    hud(st, info);
                    message(s1 == 3 ? "\x1b[36m*** P1 JUARA! *** Tekan SPASI / tombol untuk main lagi\x1b[0m" :
                                      "\x1b[35m*** P2 JUARA! *** Tekan SPASI / tombol untuk main lagi\x1b[0m");
                    break;
                default:
                    break;
            }
            last_phase = phase;
        }

        usleep(1000);                              /* polling tiap 1 ms */
    }
    return 0;
}
