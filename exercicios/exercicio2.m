clear; clc; close all;

% Parâmetros do modelo FOPDT (em minutos)
Kp = 0.60;
tau = 3.38;
theta = 2.22;

% Modelo FOPDT: G(s) = Kp*exp(-theta*s)/(tau*s + 1)
s = tf('s');
plantModel = Kp * exp(-theta*s) / (tau*s + 1);

% 1. Sintonia pela curva de reação (Ziegler-Nichols malha aberta)
Kc_r = 1.2 * tau / (Kp * theta);
Ti_r = 2.0 * theta;
Td_r = 0.5 * theta;
C_reacao = pid(Kc_r, Kc_r/Ti_r, Kc_r*Td_r);

% 2. Sintonia pelas oscilações contínuas (Ziegler-Nichols malha fechada)
% Determinação numérica de omega_u e Kcu
f_phase = @(omega) atan(tau*omega) + theta*omega - pi;
omega_u = fzero(f_phase, 0.8);
Pu = 2*pi / omega_u;
Kcu = sqrt(1 + (tau*omega_u)^2) / Kp;

Kc_o = 0.60 * Kcu;
Ti_o = 0.50 * Pu;
Td_o = 0.125 * Pu;
C_oscilacao = pid(Kc_o, Kc_o/Ti_o, Kc_o*Td_o);

% Malha fechada (unitária para variação incremental em %)
T_reacao    = feedback(C_reacao * plantModel, 1);
T_oscilacao = feedback(C_oscilacao * plantModel, 1);

% Entrada: degrau de 10% em t = 1 min
t = linspace(0, 40, 2001);
u_sp = 10 * (t >= 1);

y_reacao    = lsim(T_reacao, u_sp, t);
y_oscilacao = lsim(T_oscilacao, u_sp, t);

% Plotagem do gráfico
figure('Color', 'w');
plot(t, u_sp, '--k', 'LineWidth', 1.2); hold on;
plot(t, y_reacao, 'b', 'LineWidth', 1.8);
plot(t, y_oscilacao, 'r', 'LineWidth', 1.8);
grid on;
xlabel('Tempo (min)');
ylabel('Variação de T_{2,medido} (%)');
title('Resposta em malha fechada - degrau de 10% no setpoint em t = 1 min');
legend('Setpoint (+10%)', 'PID curva de reação', 'PID oscilações contínuas', 'Location', 'best');
repositoryDir = fileparts(fileparts(mfilename('fullpath')));
outputDir = fullfile(repositoryDir, 'gráficos', 'exercicio2');
if ~isfolder(outputDir)
    mkdir(outputDir);
end
saveas(gcf, fullfile(outputDir, 'resposta_malha_fechada.png'));
