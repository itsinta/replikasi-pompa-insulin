# Replikasi pompa insulin, Andrikov & Kurbanov (2023)

Paper: Eng. Proc. 2023, 33, 42, https://doi.org/10.3390/engproc2023033042

Repositori ini berisi replikasi model paper, perbandingan empat setelan PID (K0 paper, K1 ZN, K2 CHR, K3 `pidtune`), dan uji ketahanannya.

## Kebutuhan
MATLAB R2021a atau lebih baru, Simulink, dan Control System Toolbox.

## Cara menjalankan
1. Unduh semua file ke satu folder, lalu jadikan folder itu Current Folder di MATLAB.
2. Jalankan `main_replikasi.m` untuk Gambar B, C, D dan perbandingan bentuk PID.
3. Jalankan `main_tuning.m` untuk Gambar E-H, `gain_tuning.csv` (Tabel 4), `Tabel5.csv` (Tabel 5), dan `hasil_robustness.csv`.

Angka cek: `main_replikasi.m` memberi puncak sekitar 187 dan minimum sekitar -1,8. `main_tuning.m` memberi K0 kondisi normal puncak sekitar 218 dan minimum sekitar -23.

## Isi folder
| File | Isi |
|---|---|
| `params.m` | Semua angka model. Nilainya estimasi dari Gambar 1 dan 3 paper. |
| `model_pompa.slx` | Model Simulink loop tertutup, format R2021a |
| `plant_nonlinear.m` | Model pasien nonlinear, persamaan (1) paper. Suku a2 hanya aktif saat z < 0. |
| `main_replikasi.m` | Replikasi Gambar 1 dan 3 paper, RMSE, dan perbandingan bentuk PID |
| `main_tuning.m` | Tuning K0-K3, margin kestabilan, dan uji ketahanan |
| `digitasi_gambar.csv` | Titik hasil digitasi Gambar 1 dan 3 paper |
| `gain_tuning.csv` | Gain dan margin K0-K3 |
| `hasil_robustness.csv` | 20 simulasi: 4 setelan x 5 kondisi |
| `GambarB.png` - `GambarG.png` | Gambar hasil |
| `PID_satu_per_Ti.png`, `PID_ISA.png` | Perbandingan bentuk PID |
| `kurva_reaksi.png` | Respons step untuk menghitung K1 dan K2 |

## Uji noise
Kondisi: `tau = 0.25`, `T_akhir = 30`, `gain_pasien = 1`, sigma 5, 10, 15, dan `seed_noise` 1-10. P, I, D, dan N diambil dari `gain_tuning.csv` (N untuk K3 adalah 111,04, bukan 100).

Hasilnya disimpan sebagai `hasil_noise.csv` dengan kolom `Setelan, sigma, seed, Puncak, Minimum, IAE, Variasi_u`. IAE = `trapz(t,abs(z))` dan Variasi_u = `sum(abs(diff(u)))`. `main_tuning.m` membaca file ini untuk panel noise di Gambar H dan kolom terakhir Tabel 5. Bila file belum ada, bagian itu kosong.

## Catatan
- K3 memakai `pidtune` dengan margin fasa 60 derajat dan frekuensi crossover yang disamakan dengan K0, bukan mode otomatis penuh.
- Satuan waktu jam. Glukosa dan insulin memakai satuan model karena paper tidak menyebutkannya.
- Peringatan "delay time is set to zero" saat `main_tuning.m` berjalan bisa diabaikan.
- Sebagian kode dan parameter awal dibuat dengan bantuan AI. Rinciannya ada di lampiran makalah.
