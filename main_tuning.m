%% main_tuning.m - Orang 2: tuning K0-K3 dan margin kestabilan
% Letakkan satu folder dengan params.m, lalu tekan Run.
% Bagian ini TIDAK memakai Simulink. Satuan waktu: jam.
clear; close all; clc

%% Langkah 1. Baca angka model dan atur delay
params                  % membaca a1, b1, b2, b3, x0, Kp, Ki, Kd, N, dst.
tau = 0.25;             % delay nominal (jam); di params.m nilainya 0

%% Langkah 2. Respons step: ambil R, L, dan a
G = tf(a1*x0*b3, [1 b2 a1*x0*b1], 'InputDelay', tau);
[y, t] = step(G, 0:0.001:30);
[R, i] = max(gradient(y, t));   % kemiringan maksimum
L = t(i) - y(i)/R;              % perpotongan garis singgung dengan sumbu waktu
a = R*L;
fprintf('R = %.4f, L = %.3f jam, a = %.4f\n\n', R, L, a);

figure; hold on; grid on
plot(t, y, 'b', 'LineWidth', 1.5)
plot(t, R*(t - L), 'r--', 'LineWidth', 1.2)
xlim([0 10]); ylim([-0.1 0.6])
xlabel('Waktu (jam)'); ylabel('Respons step G')
legend('Respons step', 'Garis singgung', 'Location', 'northwest')
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, 'kurva_reaksi.png', 'Resolution', 300)

%% Langkah 3. Hitung gain K0-K3 (bentuk paralel)
nama = {'K0 Paper'; 'K1 ZN'; 'K2 CHR'; 'K3 pidtune'};
gP = zeros(4,1);  gI = zeros(4,1);  gD = zeros(4,1);  gN = zeros(4,1);

% K0: setelan paper, langsung dari params.m
gP(1) = Kp;  gI(1) = Ki;  gD(1) = Kd;  gN(1) = N;

% K1: Ziegler-Nichols
K = 1.2/a;   Ti = 2*L;    Td = 0.5*L;
gP(2) = K;   gI(2) = K/Ti;  gD(2) = K*Td;  gN(2) = N;

% K2: CHR, gangguan beban, overshoot 0%
K = 0.95/a;  Ti = 2.4*L;  Td = 0.42*L;
gP(3) = K;   gI(3) = K/Ti;  gD(3) = K*Td;  gN(3) = N;

% K3: autotuning MATLAB
opsi = pidtuneOptions('PhaseMargin', 60, 'DesignFocus', 'disturbance-rejection');

% Mode otomatis penuh: hanya dicetak sebagai bukti, tidak dipakai
Cauto = pidtune(G, 'PIDF', opsi);
[~, ~, ~, wcAuto] = margin(G*Cauto);
fprintf('pidtune otomatis: P = %.4g, I = %.4g, D = %.4g, wc = %.4g rad/jam\n', ...
    Cauto.Kp, Cauto.Ki, Cauto.Kd, wcAuto);

% Yang dipakai: crossover disamakan dengan K0 supaya kecepatannya sebanding
[~, ~, ~, wc0] = margin(G*pid(Kp, Ki, Kd, 1/N));
C3 = pidtune(G, 'PIDF', wc0, opsi);
gP(4) = C3.Kp;  gI(4) = C3.Ki;  gD(4) = C3.Kd;
if C3.Tf > 0
    gN(4) = 1/C3.Tf;
else
    gN(4) = N;          % tanpa filter: pakai N = 100 agar bisa dibaca Simulink
end

%% Langkah 5. Margin kestabilan dan Gambar G
PM = zeros(4,1);  GM_dB = zeros(4,1);  wc = zeros(4,1);
w = logspace(-2, 1, 1000);
warna = {'b', 'r', 'm', 'k'};
figure
for k = 1:4
    C = pid(gP(k), gI(k), gD(k), 1/gN(k));
    [Gm, Pm, ~, Wcp] = margin(G*C);
    PM(k) = Pm;  GM_dB(k) = 20*log10(Gm);  wc(k) = Wcp;

    [m, p] = bode(G*C, w);
    m = 20*log10(squeeze(m));  p = squeeze(p);
    p = p - 360*round((p(1) + 90)/360);     % samakan acuan fasa
    subplot(2,1,1); semilogx(w, m, warna{k}, 'LineWidth', 1.3); hold on
    subplot(2,1,2); semilogx(w, p, warna{k}, 'LineWidth', 1.3); hold on
end
subplot(2,1,1); grid on; ylabel('Magnitudo (dB)')
plot([w(1) w(end)], [0 0], 'k:')
label = cell(4,1);
for k = 1:4
    label{k} = sprintf('%s (PM %.0f derajat)', nama{k}, PM(k));
end
legend(label, 'Location', 'northeast')
subplot(2,1,2); grid on; ylabel('Fasa (derajat)'); xlabel('Frekuensi (rad/jam)')
plot([w(1) w(end)], [-180 -180], 'k:')
for k = 1:4
    plot(wc(k), PM(k) - 180, [warna{k} 'o'], 'MarkerFaceColor', warna{k})
end
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, 'GambarG.png', 'Resolution', 300)

%% Langkah 4. Simpan gain (Tabel 4), kirim ke Orang 3
T = table(nama, gP, gI, gD, gN, PM, GM_dB, wc, 'VariableNames', ...
    {'Setelan', 'P', 'I', 'D', 'N', 'PM_derajat', 'GM_dB', 'wc_rad_per_jam'});
disp(T)
writetable(T, 'gain_tuning.csv')

%% Langkah 6-7. Simulasi Simulink: normal, gain pasien, dan delay
% Butuh model_pompa.slx di folder yang sama. Total 4 setelan x 5 kondisi.
model = 'model_pompa';
load_system(model)

kondisi = {'Normal'; 'Gain 0,5'; 'Gain 1,5'; 'Delay 0'; 'Delay 0,5'};
ujiGain = [1    0.5  1.5  1  1  ];
ujiTau  = [0.25 0.25 0.25 0  0.5];

Setelan = cell(20,1);  Kondisi = cell(20,1);
Puncak = zeros(20,1);  t_puncak = zeros(20,1);  Minimum = zeros(20,1);
IAE = zeros(20,1);     Variasi_u = zeros(20,1);
u_min = zeros(20,1);   u_maks = zeros(20,1);
normal = cell(4,1);    % menyimpan kurva kondisi normal untuk Gambar E dan F

b = 0;
for j = 1:5
    for k = 1:4
        params                          % kembalikan semua nilai, lalu isi ulang
        Kp = gP(k);  Ki = gI(k);  Kd = gD(k);  N = gN(k);
        tau = ujiTau(j);  gain_pasien = ujiGain(j);  T_akhir = 30;

        out = sim(model);
        tz = out.z_out.Time;  z = squeeze(out.z_out.Data);
        tu = out.u_out.Time;  u = squeeze(out.u_out.Data);

        b = b + 1;
        [Puncak(b), i] = max(z);
        t_puncak(b)  = tz(i);
        Minimum(b)   = min(z);
        IAE(b)       = trapz(tz, abs(z));
        Variasi_u(b) = sum(abs(diff(u)));
        u_min(b) = min(u);  u_maks(b) = max(u);
        Setelan{b} = nama{k};  Kondisi{b} = kondisi{j};

        if j == 1
            normal{k} = struct('tz', tz, 'z', z, 'tu', tu, 'u', u);
        end
        if b == 1 && (abs(Puncak(1) - 218.8) > 11 || abs(Minimum(1) + 22.9) > 2)
            error('K0 tidak cocok: puncak %.1f (acuan 219), minimum %.1f (acuan -23).', ...
                Puncak(1), Minimum(1));
        end
    end
end

H = table(Setelan, Kondisi, Puncak, t_puncak, Minimum, IAE, Variasi_u, u_min, u_maks);
disp(H)
writetable(H, 'hasil_robustness.csv')

%% Gambar E: glukosa, kondisi normal
figure; hold on; grid on
for k = 1:4
    plot(normal{k}.tz, normal{k}.z, warna{k}, 'LineWidth', 1.5)
end
xlim([0 15]); xlabel('Waktu (jam)'); ylabel('Deviasi glukosa z')
legend(nama, 'Location', 'northeast')
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, 'GambarE.png', 'Resolution', 300)

%% Gambar F: sinyal insulin, kondisi normal
figure; hold on; grid on
for k = 1:4
    plot(normal{k}.tu, normal{k}.u, warna{k}, 'LineWidth', 1.5)
end
xlim([0 15]); xlabel('Waktu (jam)'); ylabel('Sinyal insulin u')
legend(nama, 'Location', 'northeast')
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, 'GambarF.png', 'Resolution', 300)

%% Langkah 8. Gambar H dan Tabel 5
% Panel noise terisi otomatis bila hasil_noise.csv (dari Orang 3) ada di folder.
% Kolom wajib: Setelan, sigma, seed, Puncak, Minimum, IAE, Variasi_u
mIAE = reshape(IAE, 4, 5);              % baris = K0-K3, kolom = 5 kondisi
mMin = reshape(Minimum, 4, 5);
mVar = reshape(Variasi_u, 4, 5);

adaNoise = isfile('hasil_noise.csv');
sg = [0 5 10 15];
nIAE = nan(4,4);  nVar = nan(4,4);      % rata-rata 10 ulangan
nIAE(:,1) = mIAE(:,1);  nVar(:,1) = mVar(:,1);
if adaNoise
    S = readtable('hasil_noise.csv');
    for k = 1:4
        for q = 2:4
            baris = strncmp(S.Setelan, nama{k}, 2) & S.sigma == sg(q);
            nIAE(k,q) = mean(S.IAE(baris));
            nVar(k,q) = mean(S.Variasi_u(baris));
        end
    end
end

sumbuX = {[0.5 1 1.5], [0 0.25 0.5], sg, [0.5 1 1.5], [0 0.25 0.5], sg};
dataY  = {mIAE(:,[2 1 3]), mIAE(:,[4 1 5]), nIAE, ...
          mMin(:,[2 1 3]), mMin(:,[4 1 5]), nVar};
labelX = {'Gain pasien (kali normal)', 'Delay (jam)', 'Noise sensor \sigma'};
labelY = {'IAE', 'IAE', 'IAE', 'z minimum', 'z minimum', 'Variasi insulin'};

figure('Position', [100 100 1150 620])
for p = 1:6
    subplot(2,3,p); hold on; grid on; box on
    for k = 1:4
        plot(sumbuX{p}, dataY{p}(k,:), [warna{k} 'o-'], 'LineWidth', 1.4, ...
            'MarkerFaceColor', warna{k}, 'MarkerSize', 4)
    end
    xticks(sumbuX{p}); xlabel(labelX{mod(p-1,3)+1}); ylabel(labelY{p})
    if p == 6, set(gca, 'YScale', 'log'); end
    if p == 1, legend(nama, 'Location', 'northeast', 'FontSize', 8); end
end
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, 'GambarH.png', 'Resolution', 300)

Tabel5 = table(nama, Puncak(1:4), Minimum(1:4), IAE(1:4), PM, GM_dB, Variasi_u(1:4), ...
    mIAE(:,2), mIAE(:,5), nVar(:,3)./nVar(:,1), 'VariableNames', ...
    {'Setelan', 'Puncak', 'Minimum', 'IAE', 'PM_derajat', 'GM_dB', 'Variasi_u', ...
     'IAE_gain_05', 'IAE_delay_05', 'Rasio_variasi_noise10'});
disp(Tabel5)
writetable(Tabel5, 'Tabel5.csv')
if ~adaNoise
    disp('hasil_noise.csv belum ada: panel noise dan kolom terakhir Tabel 5 masih kosong.')
end

params                  % kembalikan semua nilai ke setelan awal
