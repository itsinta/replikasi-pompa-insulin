%% params.m - semua angka model, dipakai oleh semua skrip dan Simulink
% Satuan waktu: jam. Nilai model = ESTIMASI dari Gambar 1 dan 3 paper
% (paper tidak mencantumkan nilainya). Ganti di sini bila hasil Orang 3 berbeda.

%% 1. Model pasien
a1       = 0.03;    % pengaruh insulin terhadap penurunan glukosa
a2       = 1;       % pemulihan glukosa, hanya aktif saat z < 0 (asumsi)
a3       = 1;       % pengaruh makanan (konvensi, yang teramati a3*Q = 400)
b1       = 0.01;    % respons insulin alami, pasien diabetes
b1_sehat = 0.8;     % respons insulin alami, orang sehat
b2       = 2;       % laju hilangnya insulin (1/jam)
b3       = 1;       % pengaruh insulin dari pompa
x0       = 4;       % glukosa puasa

%% 2. Makanan: P(t) = Q*exp(-K_makan*(t - t0)) untuk t >= t0
Q        = 400;     % jumlah makanan
K_makan  = 1;       % laju penyerapan (1/jam)
t0       = 1;       % waktu makan (jam), sesuai Gambar 3

%% 3. PID K0, bentuk Parallel (setelan paper, hlm. 8)
Kp       = 18;
Ki       = 0.0333;  % nilai Ti paper, dimasukkan langsung sebagai gain I
Kd       = 0.0058;  % nilai Td paper, dimasukkan langsung sebagai gain D
N        = 100;     % filter derivatif (asumsi)

%% 4. Uji ketahanan (untuk replikasi: biarkan 0, 0, dan 1)
tau         = 0;      % delay insulin (jam); perbandingan tuning memakai 0.25
sigma_noise = 0;      % simpangan baku noise sensor; uji: 5, 10, 15
gain_pasien = 1;      % pengali respons insulin; uji: 0.5 dan 1.5
Ts_noise    = 5/60;   % noise berubah tiap 5 menit
seed_noise  = 1;

%% 5. Simulasi
T_akhir  = 15;      % lama simulasi (jam), sesuai Gambar 3
