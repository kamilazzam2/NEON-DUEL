# NEON DUEL

Game light-cycle duel dua pemain untuk FPGA Zynq-7000. Kedua pemain bergerak terus, meninggalkan jejak, dan harus menghindari dinding maupun jejak. Pemain pertama yang memperoleh tiga kemenangan ronde menjadi juara. Ronde seri tidak menambah skor dan bisa membuat jumlah ronde lebih dari lima.

Mesin game dijelaskan dalam VHDL di Programmable Logic (PL). Aplikasi C pada prosesor ARM di Processing System (PS) membaca keadaan game melalui AXI GPIO, menggambar arena di terminal UART, dan meneruskan input keyboard. Tampilan berbasis karakter/warna ANSI dapat dibuka lewat PuTTY.

## Status versi ini

**Baseline source dari dokumen rancangan, bukan salinan terverifikasi dari workspace Vivado/Vitis terbaru.** Kode VHDL dan C dipisahkan dari dokumen `Ide_FinPro_PSD_NeonDuel_Zybo.md`. Tidak ada klaim bahwa masalah boot/layar kosong pada board sudah diperbaiki.

- Tersedia: 9 modul VHDL, 3 testbench, aplikasi C, dua profil constraints, dan panduan integrasi.
- Pemisahan source dan kelengkapan paket diperiksa secara statis; simulasi HDL, build Vitis, sintesis dan pengujian board belum dijalankan ulang untuk paket ini.
- File `system.bd`, export `system_bd.tcl`, wrapper dan linker script aktual harus diambil dari proyek lokal atau dihasilkan lewat alur yang dijelaskan. File tersebut tidak dipalsukan dalam paket ini.
- Model board fisik belum dikonfirmasi. **ZYBO original dan Zybo Z7-10 memakai preset PS serta constraints berbeda.** Pilih satu yang sesuai papan sebelum implementasi.
- Jika source lokal kelompok sudah lebih baru, gunakan source lokal tersebut untuk menggantikan baseline ini setelah dibandingkan.

## Fitur yang dirancang

- Arena 32 × 32, isi sel 2 bit, kebutuhan data 256 byte sebelum alokasi blok BRAM.
- Dua pemain melalui empat tombol board atau keyboard terminal.
- Bot berbasis aturan: membandingkan jalur lurus/kiri/kanan, tanpa pelatihan machine learning.
- Kecepatan bertahap, turbo dan pause.
- Skor melalui LED serta status melalui RGB pada board yang memilikinya.
- Pengolahan gerakan P1 dan P2 oleh dua instance `move_logic`; akses satu port baca BRAM tetap dijadwalkan bergantian.

## Perangkat dan tools

| Kebutuhan | Keterangan |
|---|---|
| Board | ZYBO original atau Zybo Z7-10; harus dikonfirmasi |
| Chip | Target rancangan XC7Z010CLG400-1 |
| Hardware tools | Vivado, versi pengerjaan sebelumnya 2026.1 |
| Software tools | Vitis, versi yang cocok dengan hardware export |
| Terminal | PuTTY/Tera Term, 115200 baud, 8N1, flow control None |
| Kabel | USB data ke port USB JTAG/UART |
| Bahasa | VHDL-93 dan C standalone/bare-metal |

## Struktur source

| Lokasi | Isi |
|---|---|
| `hardware/src/` | Mesin game VHDL |
| `hardware/sim/` | Testbench gerakan, bot dan integrasi |
| `hardware/constraints/` | XDC original dan Z7-10; gunakan hanya satu |
| `hardware/bd/` | Tempat menyimpan Block Design aktual dan export Tcl |
| `hardware/scripts/` | Penambahan source, simulasi dan ekspor BD |
| `software/src/main.c` | Renderer terminal dan input keyboard |
| `software/vitis/` | Petunjuk menyimpan konfigurasi Vitis yang portabel |
| `docs/` | Panduan hardware, software, protokol, status dan commit |

## Modul PL

| File | Fungsi |
|---|---|
| `duel_pkg.vhd` | Tipe, konstanta, fungsi alamat dan arah |
| `move_logic.vhd` | Arah, posisi berikutnya, deteksi batas |
| `btn_conditioner.vhd` | Sinkronisasi tombol, debounce, pulsa |
| `speed_timer.vhd` | Tick gerakan sesuai level kecepatan |
| `arena_ram.vhd` | Memori arena baca sinkron |
| `ai_bot.vhd` | Penelusuran tiga kandidat arah |
| `duel_controller.vhd` | FSM game, tabrakan, ronde dan skor |
| `rgb_status.vhd` | Status LED RGB untuk board yang mendukung |
| `neon_duel.vhd` | Integrasi modul PL, dimasukkan ke Block Design |

**Top implementasi sistem lengkap adalah `system_wrapper`, bukan `neon_duel`.** Bus `ps_cmd`, `ps_ram`, `ps_status` dan `ps_info` terhubung internal ke AXI GPIO, bukan menjadi pin luar board.

## Kontrol

| Input | Fungsi |
|---|---|
| BTN3 / BTN2 | P1 belok kiri / kanan |
| BTN1 / BTN0 | P2 belok kiri / kanan |
| Tombol saat layar awal | Mulai |
| SW0 | Dua pemain / bot |
| SW1 | Bot mudah / sulit |
| SW2 | Turbo |
| SW3 | Pause |
| A / D | P1 kiri / kanan lewat UART |
| J / L | P2 kiri / kanan lewat UART |
| Spasi / Enter | Mulai |
| P | Toggle pause dari keyboard |
| R | Gambar ulang arena |

## Menjalankan

1. Konfirmasi board dan gunakan preset board resmi Digilent yang sesuai.
2. Ikuti [panduan Vivado](docs/VIVADO.md), gunakan satu XDC yang tepat, dan buat Block Design lengkap.
3. Buat wrapper, set top `system_wrapper`, jalankan simulasi, sintesis, implementasi dan bitstream.
4. Export XSA terbaru dengan bitstream, lalu ikuti [panduan Vitis/PuTTY](docs/VITIS_PUTTY.md).
5. Pastikan aplikasi mencapai `main()` sebelum memeriksa tampilan terminal.
6. Catat pengujian aktual di [status validasi](docs/STATUS.md).

## Testbench

`tb_move_logic`: 36 kombinasi gerakan. `tb_ai_bot`: tiga skenario pemilihan arah. `tb_neon_duel`: start, BRAM, tabrakan, skor dan pause. Testbench integrasi memakai clock simulasi yang dipercepat; bukan frekuensi board.

Di Vivado, jalankan `hardware/scripts/run_sim.tcl` dari Tcl Console sesuai [panduan simulasi](docs/TESTING.md). Runner GHDL opsional tersedia; memerlukan instalasi GHDL sendiri.

## Dokumentasi lain

- [Pilihan board dan perbedaan pin](docs/BOARD_SELECTION.md)
- [Peta komunikasi PS–PL](docs/PROTOCOL.md)
- [Kendala dan diagnosis](docs/TROUBLESHOOTING.md)
- [Pembagian commit dan push manual](docs/COMMIT_PUSH.md)
- [Asal source dan perubahan paket](docs/PROVENANCE.md)

## Kontributor dan lisensi

Isi nama anggota serta pembagian kontribusi setelah disepakati kelompok. Paket ini tidak mengarang kontribusi tiap anggota. Lisensi distribusi proyek belum dipilih; menambahkan repository bukan otomatis memberikan lisensi open-source.

## Referensi

- [Digilent Master XDC](https://github.com/Digilent/digilent-xdc)
- [Digilent board definitions](https://github.com/Digilent/vivado-boards)
- [Zybo Z7 manual](https://digilent.com/reference/_media/reference/programmable-logic/zybo-z7/zybo-z7_rm.pdf)
- [AMD documentation](https://docs.amd.com/)
