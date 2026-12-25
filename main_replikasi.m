clear; close all; clc
params
d = readtable('digitasi_gambar.csv');
ambil = @(nama) d(strcmp(d.kurva, nama), :);

t  = (0:0.01:24)';
op = odeset('RelTol',1e-8,'AbsTol',1e-8);
[~, s] = ode45(@(t,s) plant_nonlinear(t,s,a1,a2,a3,b1,b2,x0,Q,K_makan), t, [0;0], op);
lin    = @(t,s) [-a1*x0*s(2) + a3*Q*exp(-K_makan*t); b1*s(1) - b2*s(2)];
[~, l] = ode45(lin, t, [0;0], op);

pz = ambil('Gambar1_z');  pz1 = ambil('Gambar1_z1');
figure; hold on; grid on
plot(t, s(:,1), 'b', t, l(:,1), 'r', 'LineWidth', 1.5)
plot(pz.waktu_jam, pz.nilai, 'b.', pz1.waktu_jam, pz1.nilai, 'r.')
xlabel('Waktu (jam)'); ylabel('Deviasi glukosa z')
legend('z nonlinear','z_1 linear','z paper','z_1 paper','Location','southeast')
exportgraphics(gcf, 'GambarC.png', 'Resolution', 300)

%% Gambar D: pasien dengan pompa dan orang sehat
[~, h] = ode45(@(t,s) plant_nonlinear(t,s,a1,a2,a3,b1_sehat,b2,x0,Q,K_makan), t, [0;0], op);
out = sim('model_pompa');
tz  = out.z_out.Time;  z = squeeze(out.z_out.Data);
[puncak, i] = max(z);
fprintf('Puncak %.1f pada jam %.2f, minimum %.1f\n', puncak, tz(i), min(z));
fprintf('Puncak sehat %.1f\n', max(h(:,1)));

pp = ambil('Gambar3_patient_IP');  ph = ambil('Gambar3_healthy');
[tu, iu] = unique(tz);
rmse = sqrt(mean((interp1(tu, z(iu), pp.waktu_jam) - pp.nilai).^2))

figure; hold on; grid on
plot(tz, z, 'b', t + t0, h(:,1), 'g', 'LineWidth', 1.5)
plot(pp.waktu_jam, pp.nilai, 'b.', ph.waktu_jam, ph.nilai, 'g.')
xlim([0 T_akhir]); xlabel('Waktu (jam)'); ylabel('Deviasi glukosa z')
legend('dengan pompa','sehat','dengan pompa (paper)','sehat (paper)')
exportgraphics(gcf, 'GambarD.png', 'Resolution', 300)

%% Gambar B: tangkapan model Simulink
open_system('model_pompa')
print('-smodel_pompa', '-dpng', '-r300', 'GambarB.png')

%% Perbandingan bentuk PID (garis biru = hasil Gambar D)
% Bentuk I = 1/Ti
Ki = 1/0.0333;  Kd = 0.0058;
out = sim('model_pompa');
figure; hold on; grid on
plot(tz, z, 'b', 'LineWidth', 1.5)
plot(out.z_out.Time, squeeze(out.z_out.Data), 'r', 'LineWidth', 1.5)
xlim([0 15]); xlabel('Waktu (jam)'); ylabel('Deviasi glukosa z')
title('Bentuk PID: I = 1/Ti (berosilasi)')
legend('Cocok dengan paper', 'I = 1/Ti', 'Location', 'best')
exportgraphics(gcf, 'PID_satu_per_Ti.png', 'Resolution', 300)

% Bentuk ISA, hanya 4,2 jam karena ayunannya terus membesar
Ki = 18/0.0333;  Kd = 18*0.0058;  T_akhir = 4.2;
out = sim('model_pompa');
figure; hold on; grid on
plot(tz, z, 'b', 'LineWidth', 1.5)
plot(out.z_out.Time, squeeze(out.z_out.Data), 'r', 'LineWidth', 1.5)
xlim([0 4.2]); xlabel('Waktu (jam)'); ylabel('Deviasi glukosa z')
title('Bentuk PID: ISA (tidak stabil)')
legend('Cocok dengan paper', 'ISA', 'Location', 'southwest')
exportgraphics(gcf, 'PID_ISA.png', 'Resolution', 300)

params   % kembalikan semua nilai ke setelan paper