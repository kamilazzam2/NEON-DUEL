# File Vitis yang perlu dipertahankan

software/src/main.c adalah program game dari baseline rancangan. Nama file bisa berbeda dari helloworld.c pada workspace lokal. Jika memakai Hello World template, ganti isi helloworld.c ATAU ganti file menjadi main.c; jangan biarkan keduanya mendefinisikan main().

Dari workspace lokal yang telah diperiksa, simpan file tambahan berikut bila sudah tersedia:
- lscript.ld aktual ke software/vitis/lscript.ld.
- CMakeLists.txt dan UserConfig.cmake yang memang diedit kelompok ke software/vitis/, setelah path absolut dibersihkan.
- Helper C/header yang telah diubah dan masih digunakan ke software/src/.
- launch configuration sebagai software/vitis/launch.example.json, dengan path portabel serta board/profile yang terdokumentasi. Jangan mengarang schema launch.json. File lokal asli _ide/ tetap diabaikan.

xparameters.h, BSP libraries, ps7_init.tcl, FSBL dan konfigurasi DDR dihasilkan dari XSA yang tepat; jangan menggantinya dengan file board lain atau menulis alamat memori sembarangan. Hasil ELF dari workspace lama tidak membuktikan konfigurasi baru cocok.

File tambahan aktual tersebut belum tersedia dalam paket awal. Tambahkan sebagai commit setelah source utama dan validasi profile hardware.
