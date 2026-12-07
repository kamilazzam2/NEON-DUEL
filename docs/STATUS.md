# Status validasi

| Pemeriksaan | Status paket |
|---|---|
| Jumlah dan nama source | Diperiksa statis: 9 VHDL, 3 testbench, 1 C |
| Pemetaan pin dua board | Dibandingkan dengan Master XDC resmi |
| Simulasi HDL ulang | BELUM DIJALANKAN; GHDL/Vivado tidak tersedia di lingkungan penyusunan |
| Kompilasi C dengan BSP aktual | BELUM DIJALANKAN |
| Sintesis/timing/bitstream paket | BELUM DIJALANKAN |
| Pengujian fisik | BELUM DIJALANKAN |
| Model board yang dipakai kelompok | BELUM DIKONFIRMASI |
| Isi remote NEON-DUEL | Koneksi GitHub mengembalikan 404; tidak dapat diperiksa |

Riwayat yang terlihat di percakapan: build Vitis aplikasi sebelumnya berhasil; kemudian debugger menunjukkan eksekusi tak sesuai harapan/Vector Catch dan PuTTY kosong. Hasil itu bukan bukti paket ini sudah bekerja dan bukan bukti pasti kerusakan board.

Saat menguji, catat tanggal, versi tools, model/revisi board, commit, testbench, hasil assertions, LUT/FF/BRAM, WNS/TNS dan perilaku terminal. Jangan mengubah status menjadi PASS tanpa hasil aktual.
