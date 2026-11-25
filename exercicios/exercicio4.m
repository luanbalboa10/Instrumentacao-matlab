%% Exercício 4 - Simulação analógico vs digital (PI ZN Oscilações contínuas)
clear; clc; close all;

% Parâmetros da planta e da carga
Kp = 3; taup = 8; thetap = 4;
Kl = 2; taul = 2; thetal = 2;
dt = 1; % Período de amostragem

% Sintonias PI (Oscilações contínuas de Ziegler-Nichols)
Kc_a = 0.5670; Ti_a = 11.4000;
Kc_d = 0.5145; Ti_d = 12.6700;

% Passo fino para simular a planta contínua com atrasos reais
h = 0.02;
t = 0:h:120;
N = length(t);

% --- Simulação item (c): degrau de 50% em r(t) (l(t) = 0) ---
[y_a_step, e_a_step] = sim_c4('analog', 'step', t, h, dt, Kc_a, Ti_a, Kc_d, Ti_d, Kp, taup, thetap, Kl, taul, thetal);
[y_d_step, e_d_step] = sim_c4('digital', 'step', t, h, dt, Kc_a, Ti_a, Kc_d, Ti_d, Kp, taup, thetap, Kl, taul, thetal);

fprintf('Item (c) - Erro final (t = 120s): Analógico = %.4f%% | Digital = %.4f%%\n', e_a_step(end), e_d_step(end));

figure('Color', 'w');
plot(t, 50*ones(size(t)), '--k', 'LineWidth', 1.2); hold on;
plot(t, y_a_step, 'b', 'LineWidth', 1.8);
plot(t, y_d_step, 'r', 'LineWidth', 1.8);
grid on;
xlabel('Tempo (s)');
ylabel('Variável controlada c(t) (%)');
title('Exercício 4(c): resposta a degrau de 50% na referência');
legend('Referência (50%)', 'PI Analógico', 'PI Digital (retangular à frente)', 'Location', 'best');
repositoryDir = fileparts(fileparts(mfilename('fullpath')));
outputDir = fullfile(repositoryDir, 'gráficos', 'exercicio4');
if ~isfolder(outputDir)
    mkdir(outputDir);
end
saveas(gcf, fullfile(outputDir, 'exercicio4_degrau_referencia.png'));

% --- Simulação item (d): pulso unitário (10s a 20s) em l(t) (r(t) = 0) ---
[y_a_pul, e_a_pul] = sim_c4('analog', 'pulse', t, h, dt, Kc_a, Ti_a, Kc_d, Ti_d, Kp, taup, thetap, Kl, taul, thetal);
[y_d_pul, e_d_pul] = sim_c4('digital', 'pulse', t, h, dt, Kc_a, Ti_a, Kc_d, Ti_d, Kp, taup, thetap, Kl, taul, thetal);

fprintf('Item (d) - Erro final (t = 120s): Analógico = %.4f | Digital = %.4f\n', e_a_pul(end), e_d_pul(end));

figure('Color', 'w');
plot(t, y_a_pul, 'b', 'LineWidth', 1.8); hold on;
plot(t, y_d_pul, 'r', 'LineWidth', 1.8);
grid on;
xlabel('Tempo (s)');
ylabel('Variável controlada c(t)');
title('Exercício 4(d): Resposta a pulso unitário em l(t) (10s <= t < 20s)');
legend('PI Analógico', 'PI Digital (retangular à frente)', 'Location', 'best');
saveas(gcf, fullfile(outputDir, 'exercicio4_pulso_carga.png'));

function [y, err] = sim_c4(mode, scen, t, h, dt, Kc_a, Ti_a, Kc_d, Ti_d, Kp, taup, thetap, Kl, taul, thetal)
N = length(t);
cp = zeros(1, N);
cl = zeros(1, N);
m_sig = zeros(1, N);
err = zeros(1, N);

int_a = 0;
sum_e_d = 0;
m_dig = 0;

delay_p = round(thetap / h);
sample_step = round(dt / h);

for i = 2:N
    ti = t(i);
    y_prev = cp(i-1) + cl(i-1);

    if strcmp(scen, 'step')
        r_i = 50;
        l_delayed = 0;
    else
        r_i = 0;
        t_l = ti - thetal;
        l_delayed = double(t_l >= 10 && t_l < 20);
    end

    if strcmp(mode, 'analog')
        e_i = r_i - y_prev;
        int_a = int_a + e_i * h;
        m_sig(i) = Kc_a * (e_i + int_a / Ti_a);
    else
        if mod(i-1, sample_step) == 0
            e_k = r_i - y_prev;
            m_dig = Kc_d * e_k + (Kc_d * dt / Ti_d) * sum_e_d;
            sum_e_d = sum_e_d + e_k;
        end
        m_sig(i) = m_dig;
    end

    if i > delay_p
        mp_del = m_sig(i - delay_p);
    else
        mp_del = 0;
    end

    cp(i) = cp(i-1) + h * (-cp(i-1) + Kp * mp_del) / taup;
    cl(i) = cl(i-1) + h * (-cl(i-1) + Kl * l_delayed) / taul;
    err(i) = r_i - (cp(i) + cl(i));
end
y = cp + cl;
end