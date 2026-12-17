# Integrasi Vivado

## Sebelum mulai

Konfirmasi papan lewat silkscreen/foto. Pilih ZYBO original atau Zybo Z7-10 secara benar, bukan hanya memilih chip xc7z010. Pasang Digilent board files sesuai versi Vivado. Simpan source dalam repository; buat output project di folder build/ lokal.

## Tambah source

Create Project > RTL Project > Boards > pilih board aktual. Tambahkan 9 hardware/src/*.vhd sebagai Design Sources, 3 hardware/sim/*.vhd sebagai Simulation Sources. Tambahkan HANYA SATU XDC yang cocok. Alternatif: pada proyek ber-preset board yang benar, set NEON_BOARD lalu source hardware/scripts/add_sources.tcl. Script ini belum menjalankan Vivado pada lingkungan penyusunan; periksa hasil di GUI.

## Block Design system

1. Create Block Design: system. Add ZYNQ7 Processing System, Run Block Automation dengan board preset yang sesuai.
2. Konfigurasikan FCLK_CLK0 100 MHz dan M_AXI_GP0 aktif. Pastikan UART yang terhubung USB bridge aktif sesuai board preset. Jangan menyalin konfigurasi DDR board lain.
3. Add AXI GPIO bernama axi_gpio_0: dual-channel, width 32; channel 1 all outputs, channel 2 all inputs.
4. Add AXI GPIO bernama axi_gpio_1: dual-channel, kedua channel width 32 all inputs.
5. Run Connection Automation untuk kedua S_AXI. Pastikan clock AXI, M_AXI_GP0_ACLK, SmartConnect/Interconnect dan reset terhubung.
6. Add Module: neon_duel. Generic CLK_HZ = 100000000.

| Sumber | Tujuan |
|---|---|
| PS/FCLK_CLK0 | neon_duel_0/clk dan seluruh clock AXI terkait |
| reset/peripheral_aresetn | neon_duel_0/rstn dan reset periferal terkait |
| axi_gpio_0/gpio_io_o | neon_duel_0/ps_cmd |
| neon_duel_0/ps_ram | axi_gpio_0/gpio2_io_i |
| neon_duel_0/ps_status | axi_gpio_1/gpio_io_i |
| neon_duel_0/ps_info | axi_gpio_1/gpio2_io_i |

7. External-kan btn, sw, led; gunakan nama persis tersebut. Hanya untuk Z7-10 external-kan led6_r, led6_g, led6_b. Pada original biarkan output RGB internal tidak terhubung.
8. DDR dan FIXED_IO dari PS diexternal-kan lewat Block Automation. ps_* dan rstn tetap internal.
9. Address Editor: assign alamat kedua AXI GPIO; nanti pastikan macro alamat pada xparameters.h sesuai.
10. Validate Design, Save, Generate Output Products, Create HDL Wrapper (Let Vivado manage).
11. Set system_wrapper sebagai synthesis top. Periksa:
```tcl
get_property top [get_filesets sources_1]
```
Hasilnya harus system_wrapper. Jangan synthesize neon_duel sendirian sebagai top implementasi.
12. Run Synthesis > Implementation > Generate Bitstream. Periksa DRC dan timing. Export Hardware, Include bitstream, menghasilkan XSA terbaru.

## Simpan Block Design aktual untuk commit

Dengan system.bd terbuka, jalankan (ubah path repo):
```tcl
source C:/path/NEON-DUEL/hardware/scripts/export_bd.tcl
```
Script menyimpan system.bd, system_bd.tcl dan board_profile.txt dalam hardware/bd. Ini ekspor dari proyek asli; paket awal tidak menyertakan file fiktif. Periksa source path pada Tcl export agar menunjuk repo, bukan folder download lama. Commit file hasil ekspor setelah direview.

Wrapper dapat dihasilkan ulang, tetapi jika wrapper berisi edit manual, simpan source wrapper tersebut di hardware/bd dan dokumentasikan. Screenshot BD saja tidak menggantikan file .bd/Tcl.
