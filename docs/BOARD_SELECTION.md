# Pilih board sebelum implementasi

Zynq-7000 adalah keluarga chip; Zynq-7010 adalah anggota keluarga tersebut. Nama keluarga tidak menentukan apakah papan merupakan ZYBO original atau Zybo Z7-10.

| Pilihan | Preset board Vivado | XDC yang digunakan |
|---|---|---|
| ZYBO original | Zybo | `hardware/constraints/zybo_original.xdc` |
| Zybo Z7-10 | Zybo Z7-10 | `hardware/constraints/zybo_z7_10.xdc` |

Aktifkan hanya SATU XDC. Mengganti XDC saja tidak mengubah konfigurasi DDR/clock/MIO pada PS. Jika board berbeda, gunakan preset PS yang benar, buat ulang hardware/bitstream/XSA, dan perbarui platform Vitis.

Perbedaan pin tombol penting:

| Port | Original | Z7-10 |
|---|---|---|
| btn[0] | R18 | K18 |
| btn[1] | P16 | P16 |
| btn[2] | V16 | K19 |
| btn[3] | Y16 | Y16 |

ZYBO original tidak menyediakan RGB LED yang sama. Pada BD original, jangan buat port `led6_r/g/b` menjadi external. Output tersebut boleh tetap tidak terhubung; skor/status tetap terlihat pada empat LED dan terminal. Jangan memaksakan constraint RGB Z7-10 ke pin original: beberapa pin dipakai fungsi lain.

Clock mesin game berasal dari FCLK_CLK0 PS = 100 MHz, bukan port clock board tersendiri. Generic CLK_HZ harus sesuai. Bus ps_cmd/ps_ram/ps_status/ps_info dan reset dari PS tetap internal.

Pastikan nama port external adalah `btn`, `sw`, `led` (dan `led6_r/g/b` hanya Z7-10); hapus suffix otomatis jika ada agar sesuai XDC.
