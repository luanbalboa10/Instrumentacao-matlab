% Exercício 3(c) - simulação em malha fechada
clear; clc; close all;

% Parâmetros FOPDT do item (a) (em segundos e %/%)
K = 0.30;
tau = 7.80;
theta = 2.50;

% Modelo FOPDT com atraso aproximado por Padé de primeira ordem
s = tf('s');
processModel = tf(K, [tau, 1], 'InputDelay', theta);

% 1. Ziegler-Nichols (curva de reação)
Kc_zn = 1.2 * tau / (K * theta);
Ti_zn = 2.0 * theta;
Td_zn = 0.5 * theta;
C_zn = pid(Kc_zn, Kc_zn/Ti_zn, Kc_zn*Td_zn);

% 2. ITAE (set-point)
r_ratio = theta / tau;
Kc_it = (0.965 / K) * (r_ratio^(-0.855));
Ti_it = tau / (0.796 - 0.147 * r_ratio);
Td_it = 0.308 * tau * (r_ratio^(0.929));
C_it = pid(Kc_it, Kc_it/Ti_it, Kc_it*Td_it);

% 3. Síntese direta (tau_c = 1000 s)
tau_c = 1000;
Kc_sd = (2 * tau + theta) / (2 * K * (tau_c + theta));
Ti_sd = tau + 0.5 * theta;
Td_sd = (tau * theta) / (2 * tau + theta);
C_sd = pid(Kc_sd, Kc_sd/Ti_sd, Kc_sd*Td_sd);

% Malhas fechadas
T_zn = feedback(C_zn * processModel, 1);
T_it = feedback(C_it * processModel, 1);
T_sd = feedback(C_sd * processModel, 1);

% Janela rápida para ZN e ITAE (0 a 60 s)
t_fast = linspace(0, 60, 3001);
sp_10C = 10 * ones(size(t_fast)); % 10 ºC = 10% na escala 0-100 ºC

figure('Color', 'w');
plot(t_fast, sp_10C, '--k', 'LineWidth', 1.2); hold on;
plot(t_fast, lsim(T_zn, sp_10C, t_fast), 'b', 'LineWidth', 1.8);
plot(t_fast, lsim(T_it, sp_10C, t_fast), 'r', 'LineWidth', 1.8);
grid on;
xlabel('Tempo (s)');
ylabel('Temperatura (°C)');
title('Malha fechada - Ziegler-Nichols vs ITAE (degrau de 10 °C)');
legend('Setpoint (10 °C)', 'PID Ziegler-Nichols', 'PID ITAE (SP)', 'Location', 'best');
repositoryDir = fileparts(fileparts(mfilename('fullpath')));
outputDir = fullfile(repositoryDir, 'gráficos', 'exercicio3');
if ~isfolder(outputDir)
    mkdir(outputDir);
end
saveas(gcf, fullfile(outputDir, 'exercicio3_zn_itae.png'));

% Janela longa para Síntese Direta com tau_c = 1000 s (0 a 4000 s)
t_slow = linspace(0, 4000, 4001);
sp_slow = 10 * ones(size(t_slow));

figure('Color', 'w');
plot(t_slow, sp_slow, '--k', 'LineWidth', 1.2); hold on;
plot(t_slow, lsim(T_sd, sp_slow, t_slow), 'g', 'LineWidth', 1.8);
grid on;
xlabel('Tempo (s)');
ylabel('Temperatura (°C)');
title('Malha fechada - Síntese direta (\tau_c = 1000 s)');
legend('Setpoint (10 °C)', 'PID síntese direta (\tau_c = 1000 s)', 'Location', 'best');
saveas(gcf, fullfile(outputDir, 'exercicio3_sintese_direta.png'));