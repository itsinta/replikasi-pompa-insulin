# Replikasi Kontrol PID Pompa Insulin

Replikasi paper Andrikov & Kurbanov (2023), Eng. Proc. 33, 42.
https://doi.org/10.3390/engproc2023033042

## Kebutuhan
MATLAB 24.1.0.2537033 (R2024a) dan Simulink.
Control System Toolbox dibutuhkan untuk bagian tuning.

## Cara menjalankan
1. Unduh semua file ke satu folder.
2. Buka folder itu sebagai Current Folder di MATLAB.
3. Jalankan `main_replikasi` untuk membuat Gambar B, C, dan D.

## Isi file
- `params.m`: semua parameter model (estimasi dari grafik paper)
- `plant_nonlinear.m`: model pasien nonlinear
- `model_pompa.slx`: model Simulink dengan PID
- `main_replikasi.m`: membuat gambar dan menghitung RMSE
- `digitasi_gambar.csv`: titik data dari Gambar 1 dan 3 paper

Kode ini disusun dengan bantuan AI.
