# Block Design aktual

Folder ini sengaja belum berisi `system.bd`/`system_bd.tcl`: file aktual tidak tersedia saat penyusunan. Jangan menganggap README ini menggantikan Block Design.

Ekspor dari proyek Vivado kelompok:
1. Buka proyek yang benar, lalu buka `system.bd` dan Validate Design.
2. Jalankan script ekspor sesuai `docs/VIVADO.md`.
3. Commit `system.bd`, `system_bd.tcl`, dan `board_profile.txt` yang dihasilkan sebagai commit terpisah setelah profile board diperiksa.
4. Periksa export Tcl untuk path source; arahkan ke source dalam repo bila masih merujuk folder Windows lama.

Wrapper yang dikelola Vivado boleh dihasilkan ulang lewat Create HDL Wrapper. Top implementasi harus `system_wrapper`.
