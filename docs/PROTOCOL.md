# Komunikasi PS–PL

Peta berikut mengikuti source baseline, bukan alamat AXI hasil desain lokal yang belum diekspor. GPIO di sini merupakan periferal AXI internal; bus ps_* bukan pin fisik board.

## Channel dan register

| Periferal | Channel | Arah dari ARM | Offset data | Isi |
|---|---|---|---|---|
| axi_gpio_0 | 1 | Tulis | 0x00 | ps_cmd, 32 bit |
| axi_gpio_0 | 2 | Baca | 0x08 | ps_ram, 32 bit |
| axi_gpio_1 | 1 | Baca | 0x00 | ps_status, 32 bit |
| axi_gpio_1 | 2 | Baca | 0x08 | ps_info, 32 bit |

Alamat dasarnya mengikuti Address Editor dan xparameters.h hasil platform aktual. main.c memakai XPAR_AXI_GPIO_0_BASEADDR dan XPAR_AXI_GPIO_1_BASEADDR. Cocokkan nama macro bila versi BSP menghasilkan nama berbeda. Arah channel dikonfigurasi di IP AXI GPIO: GPIO0 channel 1 all outputs, tiga channel lainnya all inputs.

## ps_cmd

| Bit | Makna |
|---|---|
| 9:0 | Alamat sel arena: y × 32 + x |
| 10 | Start, dideteksi pada rising edge |
| 11 | Pause dari keyboard, berupa level |
| 12 | P1 belok kiri, rising edge |
| 13 | P1 belok kanan, rising edge |
| 14 | P2 belok kiri, rising edge |
| 15 | P2 belok kanan, rising edge |
| 31:16 | Tidak digunakan, tulis nol |

Fungsi pulse() menaikkan lalu menurunkan bit perintah. Pause digabung dengan SW3 menggunakan OR; pause keyboard tidak membatalkan SW3 yang masih aktif.

## ps_ram

Bit 1:0 berisi nilai sel, bit 31:2 nol. Sel 0 = kosong, 1 = jejak P1, 2 = jejak P2. Renderer menampilkan tepi arena sebagai dinding. Port baca arena_ram sinkron terhadap clock; FSM dan bot juga memakai port yang sama melalui mux. Interface baseline belum memiliki register ready/busy atau snapshot arena untuk ARM. Baca dummy pada read_cell() tidak membuktikan bahwa pembacaan selalu konsisten saat game memperbarui BRAM; hal ini perlu diuji pada integrasi aktual.

## ps_status

| Bit | Makna |
|---|---|
| 4:0 | P1 x |
| 9:5 | P1 y |
| 14:10 | P2 x |
| 19:15 | P2 y |
| 21:20 | Skor P1 |
| 23:22 | Skor P2 |
| 26:24 | Fase: TITLE=0, CLEAR=1, PLAY=2, ROUND=3, MATCH=4 |
| 28:27 | Hasil ronde: 0 belum ada, 1 P1, 2 P2, 3 seri |
| 31:29 | Level kecepatan |

## ps_info

| Bit | Makna |
|---|---|
| 15:0 | Penghitung langkah |
| 16 | Mode bot |
| 17 | Bot sulit |
| 18 | Turbo |
| 19 | Pause efektif |
| 31:20 | Nol |

LED[1:0] menampilkan skor P1; LED[3:2] skor P2. LED berupa angka biner, bukan satu lampu untuk satu kemenangan.
