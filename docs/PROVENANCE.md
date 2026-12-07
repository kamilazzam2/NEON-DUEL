# Asal source paket

Source VHDL/C baseline diambil dari code block dalam `Ide_FinPro_PSD_NeonDuel_Zybo.md` (dokumen rancangan 1 Desember 2026). Paket disusun 7 Desember 2026.

File source baseline tidak dimaksudkan sebagai snapshot workspace Windows terbaru. Debugging sebelumnya memperlihatkan aplikasi berhasil dikompilasi tetapi eksekusi ARM/tampilan terminal masih bermasalah; penyebabnya belum dikonfirmasi. Jangan menuliskan semua fitur sudah terbukti di board.

Tambahan paket: README, dokumentasi, runner simulasi, script untuk menambahkan source dan ekspor BD, pembagian commit, .gitignore, .gitattributes, serta XDC original berdasarkan pemetaan resmi Digilent. XDC Z7-10 diambil dari baseline dan pemetaan sinyalnya dibandingkan dengan Master XDC resmi.

Sumber pemetaan pin:
- https://github.com/Digilent/digilent-xdc/blob/master/Zybo-Master.xdc
- https://github.com/Digilent/digilent-xdc/blob/master/Zybo-Z7-Master.xdc

Tidak disertakan: bitstream/XSA/ELF hasil board yang sudah diuji, `system.bd` aktual, export Tcl BD aktual, linker script aktual dan konfigurasi launch aktual. File ini harus diekspor/disalin dari proyek pengguna; ELF tidak dapat menggantikan source C atau Block Design.

Jika memakai file lokal yang lebih baru, ganti file baseline yang bersesuaian, periksa diff, lalu catat perubahan dan hasil pengujian. Jangan menimpa seluruh workspace Vivado/Vitis dengan paket ini.
