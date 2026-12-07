# Membuat commit dan push NEON-DUEL ke main

Panduan ini untuk Windows memakai Git Bash. Tidak ada script dalam paket yang membuat commit, menghubungi remote untuk push, atau mengubah GitHub secara otomatis. Jalankan sendiri perintah sesuai urutan.

## 1. Kenali isi paket

Paket ini adalah source baseline dari dokumen rancangan yang tersimpan. Workspace terbaru di laptop belum tersedia untuk dibandingkan. Jika file lokal kelompok sudah diperbaiki, gunakan versi lokal yang lebih baru pada lokasi yang sama, lalu sesuaikan dokumentasi. Jangan menimpa perbaikan lokal dengan baseline tanpa membandingkan isinya.

Paket awal belum berisi Block Design asli system.bd dan export Tcl-nya. File asli harus diekspor dari Vivado, sesuai langkah 8 di bawah. Belum ada klaim paket lulus simulasi, build atau berjalan di board. Repo remote mengembalikan 404 pada koneksi saat penyusunan; ini tidak membuktikan repo tidak ada, karena akses private juga bisa memberikan 404.

## 2. Pasang Git dan buka Git Bash

1. Bila Git belum terpasang, unduh dari https://git-scm.com/downloads/win dan install.
2. Buka Start Windows, ketik Git Bash, lalu buka aplikasinya.
3. Ketik:

```bash
git --version
```

Jika muncul versi Git, lanjut. Semua perintah berikut diketik di Git Bash, bukan Tcl Console Vivado atau PuTTY.

## 3. Clone repository yang sudah dibuat

Gunakan folder baru untuk salinan Git. Folder Vivado/Vitis lama tetap menjadi sumber pembanding.

```bash
mkdir -p /c/Users/Insan/Documents/FinproPSD-Git
cd /c/Users/Insan/Documents/FinproPSD-Git
git clone https://github.com/kamilazzam2/NEON-DUEL.git
cd NEON-DUEL
git remote -v
git status
git branch --show-current
git branch -a
```

- Jika folder NEON-DUEL sudah ada, periksa dahulu isinya; jangan menghapusnya agar clone bisa berjalan. Pilih folder induk baru atau gunakan clone yang benar.
- Jika repo kosong dan Git menulis "cloned an empty repository", itu wajar.
- Jika repo private meminta login, gunakan akun GitHub yang memiliki akses. Bila muncul "Repository not found", periksa URL dan akun login.
- Clone sudah membuat remote origin. Tidak perlu git init atau menambahkan origin lagi.

Jika branch aktif main, lanjut. Jika branch main sudah ada di daftar branch tetapi belum aktif, jalankan:

```bash
git switch main
```

Jika hanya ada origin/main, jalankan `git switch --track origin/main`. Jika repository benar-benar baru/kosong atau hanya memiliki branch awal lain, dan belum ada main maupun origin/main, ubah nama branch aktif menjadi main:

```bash
git branch -m main
```

Jangan mengubah nama branch yang berisi pekerjaan lain tanpa memeriksanya.

## 4. Atur identitas commit

Lihat pengaturan yang ada:

```bash
git config user.name
git config user.email
```

Bila belum ada/salah, isi identitas untuk repo ini. Ganti contoh nama dan email berikut dengan identitasmu; gunakan email GitHub yang terverifikasi atau alamat noreply dari GitHub Settings > Emails.

```bash
git config user.name "Azzam Insan Kamil"
git config user.email "GANTI_DENGAN_EMAIL_GITHUB_MU"
```

Jangan jalankan baris email dengan placeholder yang belum diganti.

## 5. Masukkan file ke clone

1. Download NEON_DUEL_Semua_File.zip lalu Extract All di luar folder clone. ZIP berisi README.md, hardware/, software/, docs/ dan konfigurasi Git pada tingkat teratas.
2. Salin isinya ke C:\Users\Insan\Documents\FinproPSD-Git\NEON-DUEL. Hindari susunan NEON-DUEL\NEON-DUEL\hardware.
3. Bila repo sudah berisi README/source, bandingkan sebelum mengganti. File yang sudah ada tidak otomatis merupakan versi lama.
4. Alternatif: ekstrak ZIP bagian 01–06 satu per satu ke root clone. Jangan ekstrak paket lengkap lalu mengulang ZIP bagian setelah mengedit file karena dapat menimpa editmu.
5. Bandingkan hardware/src dan software/src/main.c dengan source terbaru di workspace lokal. Jika yang lokal sudah diperbaiki, salin versi terbaru dan dokumentasikan perubahan. Main di Vitis mungkin masih bernama helloworld.c; simpan isinya sebagai software/src/main.c, hanya satu definisi main.
6. Jalankan:

```bash
git status --short
```

Tidak perlu menyalin folder instalasi Vivado/Vitis, hasil build, BSP, atau isi seluruh .runs/.cache. Daftar pengabaian tersedia pada .gitignore.

## 6. Buat enam commit lokal

Jalankan dari folder root NEON-DUEL. Setelah setiap git add, baca git diff --cached --stat untuk memastikan hanya bagian yang dimaksud masuk. `git diff --cached` memperlihatkan isi perubahan; tekan Q bila tampilan panjang membuka pager. Lanjutkan git commit setelah hasilnya benar.

Jika sebelumnya sudah menambahkan file lain ke staging, periksa `git diff --cached --name-only` dulu. Jangan memasukkan file yang tidak terkait ke commit kelompok berikut.

### Commit 1 — Dokumentasi dan aturan repository

```bash
git add .gitignore .gitattributes README.md docs/PROVENANCE.md docs/STATUS.md docs/COMMIT_PUSH.md docs/FILE_MANIFEST.md
git diff --cached --stat
git diff --cached
git commit -m "docs: add NEON DUEL overview and repository guide"
```

### Commit 2 — Modul dasar hardware

```bash
git add hardware/src/duel_pkg.vhd hardware/src/move_logic.vhd hardware/src/btn_conditioner.vhd hardware/src/speed_timer.vhd hardware/src/arena_ram.vhd hardware/src/rgb_status.vhd
git diff --cached --stat
git diff --cached
git commit -m "feat: add core FPGA modules"
```

### Commit 3 — Mesin game dan komunikasi

```bash
git add hardware/src/ai_bot.vhd hardware/src/duel_controller.vhd hardware/src/neon_duel.vhd docs/PROTOCOL.md
git diff --cached --stat
git diff --cached
git commit -m "feat: add duel controller bot and PS PL interface"
```

### Commit 4 — Testbench dan runner simulasi

```bash
git add hardware/sim hardware/scripts/run_sim.tcl hardware/scripts/run_ghdl.py docs/TESTING.md
git diff --cached --stat
git diff --cached
git commit -m "test: add game testbenches and simulation runners"
```

Pesan ini berarti menambahkan testbench, bukan menyatakan tes sudah lulus. Catat hasil nyata saat dijalankan.

### Commit 5 — Constraints dan integrasi Vivado

```bash
git add hardware/constraints hardware/bd/README.md hardware/scripts/add_sources.tcl hardware/scripts/export_bd.tcl docs/BOARD_SELECTION.md docs/VIVADO.md
git diff --cached --stat
git diff --cached
git commit -m "build: add board profiles and Vivado integration guides"
```

Dua XDC disimpan sebagai alternatif. Hanya satu diaktifkan di Vivado sesuai model papan fisik.

### Commit 6 — Aplikasi ARM dan terminal

```bash
git add software docs/VITIS_PUTTY.md docs/TROUBLESHOOTING.md
git diff --cached --stat
git diff --cached
git commit -m "feat: add ARM UART terminal application"
```

Jika muncul "nothing to commit", periksa apakah file memang sudah sama dengan commit sebelumnya. Jangan membuat commit kosong hanya untuk mempertahankan jumlah enam.

## 7. Periksa hasil lokal

```bash
git status
git log --oneline -8
git branch --show-current
git remote -v
```

Yang diharapkan: branch main; remote origin mengarah ke kamilazzam2/NEON-DUEL; perubahan yang dimaksud sudah menjadi commit. Selesaikan file tersisa bila memang bagian proyek, bukan langsung git add semua. Enam commit ini baru ada di laptop dan belum mengubah GitHub.

## 8. Lengkapi file nyata dari Vivado/Vitis

Untuk menyimpan integrasi yang benar-benar dipakai, buka proyek Vivado lokal dan buka system.bd. Pastikan model board/preset tepat, desain tervalidasi, dan top implementasi system_wrapper.

Di panel Tcl Console Vivado jalankan (sesuaikan path bila foldermu berbeda):

```tcl
source C:/Users/Insan/Documents/FinproPSD-Git/NEON-DUEL/hardware/scripts/export_bd.tcl
```

Script menulis file asli ke hardware/bd. Review output dan path source di export Tcl; jangan biarkan menunjuk source lama yang tidak ada di repo. Lalu di Git Bash:

```bash
git add hardware/bd/system.bd hardware/bd/system_bd.tcl hardware/bd/board_profile.txt
git diff --cached --stat
git diff --cached
git commit -m "build: save actual Zynq block design and board profile"
```

Jika wrapper berisi edit manual, tambahkan wrapper source itu juga; jika dikelola otomatis Vivado, wrapper bisa dibuat ulang. Untuk Vitis, salin lscript.ld aktual, pengaturan build source, dan helper C yang benar-benar masih dipakai ke software/vitis/ dengan petunjuk yang jelas. Jangan mengarang linker script atau menyalin path absolut dari komputer lain. Detail: software/vitis/README.md.

Perbarui docs/STATUS.md dengan board aktual, versi tool, hasil tes dan kendala yang masih ada. Stage file yang diubah dengan nama eksplisit, lalu buat commit dokumentasi. Bila ekspor asli belum dilakukan, repo masih baseline dokumentasi/source dan belum lengkap untuk reproduksi integrasi.

## 9. Push manual setelah diperiksa

Pastikan akun, branch dan URL benar. Jika ada anggota lain yang sudah push, ambil informasi remote dahulu:

```bash
git fetch origin
git status
```

Jika origin/main sudah ada, periksa apakah ada commit remote yang belum masuk ke branch lokal:

```bash
git log --oneline main..origin/main
```

Jika ada output, hentikan langkah push dan integrasikan perubahan bersama anggota kelompok; jangan memakai force push. Jika tidak ada perubahan remote yang tertinggal dan semua commit sudah siap, jalankan sendiri:

```bash
git push -u origin main
```

Satu push ini mengirim seluruh commit lokal yang belum ada di remote, dengan riwayat enam bagian tetap terpisah. Jika diminta login, ikuti login GitHub melalui browser/Git Credential Manager. Password akun biasa bukan password Git HTTPS; jangan memasukkan token ke URL atau source.

Jika push ditolak non-fast-forward, jangan menjalankan git push --force. Periksa commit remote terlebih dahulu. Jika main dilindungi oleh aturan repository, gunakan alur branch/PR yang diminta aturan tersebut.

Setelah push berhasil, buka https://github.com/kamilazzam2/NEON-DUEL, pilih branch main, refresh, lalu periksa README, daftar file dan riwayat commit.

Referensi: https://docs.github.com/en/repositories/creating-and-managing-repositories/cloning-a-repository dan https://docs.github.com/en/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github.
