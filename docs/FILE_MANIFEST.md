# Daftar file dan pembagian commit

Semua path relatif terhadap root repository NEON-DUEL. ZIP bagian saling melengkapi dan tidak berisi .git. Paket lengkap memiliki isi gabungan keenam ZIP.

| Bagian | Kelompok | Jumlah file |
|---|---|---|
| 01 | Dokumentasi dan aturan repository | 7 |
| 02 | Modul dasar FPGA | 6 |
| 03 | Mesin game dan protokol PS–PL | 4 |
| 04 | Testbench dan runner simulasi | 6 |
| 05 | Constraints dan integrasi Vivado | 7 |
| 06 | Aplikasi ARM dan terminal UART | 4 |

## 01. Dokumentasi dan aturan repository

- `.gitignore`
- `.gitattributes`
- `README.md`
- `docs/PROVENANCE.md`
- `docs/STATUS.md`
- `docs/COMMIT_PUSH.md`
- `docs/FILE_MANIFEST.md`

## 02. Modul dasar FPGA

- `hardware/src/duel_pkg.vhd`
- `hardware/src/move_logic.vhd`
- `hardware/src/btn_conditioner.vhd`
- `hardware/src/speed_timer.vhd`
- `hardware/src/arena_ram.vhd`
- `hardware/src/rgb_status.vhd`

## 03. Mesin game dan protokol PS–PL

- `hardware/src/ai_bot.vhd`
- `hardware/src/duel_controller.vhd`
- `hardware/src/neon_duel.vhd`
- `docs/PROTOCOL.md`

## 04. Testbench dan runner simulasi

- `hardware/sim/tb_move_logic.vhd`
- `hardware/sim/tb_ai_bot.vhd`
- `hardware/sim/tb_neon_duel.vhd`
- `hardware/scripts/run_sim.tcl`
- `hardware/scripts/run_ghdl.py`
- `docs/TESTING.md`

## 05. Constraints dan integrasi Vivado

- `hardware/constraints/zybo_original.xdc`
- `hardware/constraints/zybo_z7_10.xdc`
- `hardware/bd/README.md`
- `hardware/scripts/add_sources.tcl`
- `hardware/scripts/export_bd.tcl`
- `docs/BOARD_SELECTION.md`
- `docs/VIVADO.md`

## 06. Aplikasi ARM dan terminal UART

- `software/src/main.c`
- `software/vitis/README.md`
- `docs/VITIS_PUTTY.md`
- `docs/TROUBLESHOOTING.md`

## File aktual yang perlu dilengkapi dari laptop

- hardware/bd/system.bd: Block Design asli, bukan screenshot.
- hardware/bd/system_bd.tcl: ekspor Tcl dari Block Design tersebut.
- hardware/bd/board_profile.txt: board, chip, versi tool dan top aktual.
- Wrapper source jika mengandung edit manual; wrapper otomatis dapat dibuat ulang.
- software/vitis/lscript.ld aktual serta pengaturan build/helper yang masih diperlukan.
- Hasil uji board dan simulasi untuk memperbarui docs/STATUS.md.

Langkah ekspor dan commit lanjutan ada pada docs/COMMIT_PUSH.md. Bitstream, XSA, ELF dan BOOT.bin adalah keluaran build; tidak dimasukkan ke commit source awal. Jika ingin membagikan biner yang sudah diuji, gunakan release dan tulis board/versi/commit asalnya.

Source hardware/src, hardware/sim dan software/src/main.c di paket awal merupakan baseline rancangan yang belum dikompilasi ulang. Tidak ada klaim seluruh proyek lokal atau hasil perbaikannya sudah disalin.
