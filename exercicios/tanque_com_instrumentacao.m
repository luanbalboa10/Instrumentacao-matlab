% Exercício 5 - Simulação completa (analógico, digital trapezoidal e SLC-500)

clear; clc; close all;

% Dados físicos e nominais
D = 1;
A = (pi*D^2)/4;
rho_a = 1010;
rho_b = 990;
rho = 1000;

Km = 25;
tau_m = 0.5;

Kv = 2.40153E-5;
Cv = 846;
g = 9.81;
Kat = 0.01;
tau_at = 4;

Qa_nom = 0.02;
Qb_nom = Qa_nom;
Qs_nom = (rho_a*Qa_nom + rho_b*Qb_nom)/rho;
h_nom = 2;
h_med_nom = Km*h_nom;
X_nom = Qs_nom/(Kv*Cv*sqrt(g*h_nom));
mv_nom = X_nom/Kat;

% Linearização em torno do ponto nominal
dQs_dmv = Kv*Cv*Kat*sqrt(g*h_nom);
dQs_dh = Qs_nom/(2*h_nom);
tau_1 = A/dQs_dh;                     % Constante de tempo dominante (~78.54s)
Kp_mag = abs(Km * (-dQs_dmv/dQs_dh)); % Ganho estático em módulo (~2.25 %/%)

% Item (a): síntese direta / lambda
theta_eff = tau_at + tau_m;           % Atraso/dinâmica rápida equivalente (4.5s)
tau_c = 25;
Kc_a = tau_1 / (Kp_mag * (tau_c + theta_eff));
Ti_a = tau_1;

% Item (c): dt = 10% da constante de tempo dominante
dt = 0.1 * tau_1;

% Sintonia com tempo morto adicional de dt/2
theta_eff_2 = theta_eff + dt/2;
Kc_2 = tau_1 / (Kp_mag * (tau_c + theta_eff_2));
Ti_2 = tau_1;

fprintf('Item (a): Kc = %.4f, Ti = %.4f s\n', Kc_a, Ti_a);
fprintf('Item (c): dt = %.4f s\n', dt);
fprintf('Item (d) + dt/2: Kc = %.4f, Ti = %.4f s\n\n', Kc_2, Ti_2);

T_end = 600;
h_step = 0.05;
t = 0:h_step:T_end;

repositoryDir = fileparts(fileparts(mfilename('fullpath')));
outputDir = fullfile(repositoryDir, 'gráficos', 'exercicio5');
if ~isfolder(outputDir)
    mkdir(outputDir);
end

cenarios = {'qa', 'href'};
for c_idx = 1:numel(cenarios)
    scen = cenarios{c_idx};
    [hmed_ana, iae_ana] = run_ex5('analog',       Kc_a, Ti_a, t, h_step, dt, scen, ...
        A, rho_a, rho_b, rho, Km, tau_m, Kv, Cv, g, Kat, tau_at, Qa_nom, Qb_nom, h_nom, h_med_nom, mv_nom);
    [hmed_dt1, iae_dt1] = run_ex5('dig_trap',     Kc_a, Ti_a, t, h_step, dt, scen, ...
        A, rho_a, rho_b, rho, Km, tau_m, Kv, Cv, g, Kat, tau_at, Qa_nom, Qb_nom, h_nom, h_med_nom, mv_nom);
    [hmed_dt2, iae_dt2] = run_ex5('dig_trap',     Kc_2, Ti_2, t, h_step, dt, scen, ...
        A, rho_a, rho_b, rho, Km, tau_m, Kv, Cv, g, Kat, tau_at, Qa_nom, Qb_nom, h_nom, h_med_nom, mv_nom);
    [hmed_sl1, iae_sl1] = run_ex5('dig_slc500',   Kc_a, Ti_a, t, h_step, dt, scen, ...
        A, rho_a, rho_b, rho, Km, tau_m, Kv, Cv, g, Kat, tau_at, Qa_nom, Qb_nom, h_nom, h_med_nom, mv_nom);
    [hmed_sl2, iae_sl2] = run_ex5('dig_slc500',   Kc_2, Ti_2, t, h_step, dt, scen, ...
        A, rho_a, rho_b, rho, Km, tau_m, Kv, Cv, g, Kat, tau_at, Qa_nom, Qb_nom, h_nom, h_med_nom, mv_nom);

    fprintf('=== Cenário: %s ===\n', scen);
    fprintf('  Analógico (item b)       : IAE = %.2f\n', iae_ana);
    fprintf('  Dig. Trap (sint. a)     : IAE = %.2f\n', iae_dt1);
    fprintf('  Dig. Trap (sint. +dt/2) : IAE = %.2f\n', iae_dt2);
    fprintf('  SLC-500   (sint. a)     : IAE = %.2f\n', iae_sl1);
    fprintf('  SLC-500   (sint. +dt/2) : IAE = %.2f\n', iae_sl2);

    figure('Color', 'w');
    plot(t, hmed_ana, 'k', 'LineWidth', 1.8); hold on;
    plot(t, hmed_dt1, 'b--', 'LineWidth', 1.5);
    plot(t, hmed_sl1, 'r:', 'LineWidth', 1.8);
    grid on;
    xlabel('Tempo (s)');
    ylabel('Nível medido h_{med} (%)');
    title(sprintf('Exercício 5 - Cenário %s (Sintonias da alínea a)', scen));
    legend('PI Analógico', 'PI Digital Trapezoidal', 'PI SLC-500', 'Location', 'best');
    saveas(gcf, fullfile(outputDir, sprintf('exercicio5_%s.png', scen)));
end

function [h_med, iae] = run_ex5(mode, Kc, Ti, t, h_step, dt, scen, ...
    A, rho_a, rho_b, rho, Km, tau_m, Kv, Cv, g, Kat, tau_at, Qa_nom, Qb_nom, h_nom, h_med_nom, mv_nom)

N = length(t);
h = zeros(1, N);
h_med = zeros(1, N);
mv = zeros(1, N);

h(1) = h_nom;
h_med(1) = h_med_nom;
mv(1) = mv_nom;
mv_eff = mv_nom;

int_a = 0;
prev_e_a = 0;
I_trap = 0;
prev_e_trap = 0;
sum_e_slc = 0;
mv_hold = mv_nom;
k_samp = 0;

for i = 2:N
    ti = t(i);
    if strcmp(scen, 'qa')
        Qa_curr = Qa_nom * (1 + 0.10*(ti >= 60));
        href_m  = h_nom;
    else
        Qa_curr = Qa_nom;
        href_m  = h_nom * (1 + 0.10*(ti >= 60));
    end
    hmed_ref = Km * href_m;

    if strcmp(mode, 'analog')
        e_curr = hmed_ref - h_med(i-1);
        int_a = int_a + 0.5*h_step*(e_curr + prev_e_a);
        prev_e_a = e_curr;
        mv_cmd = mv_nom - Kc*(e_curr + (1/Ti)*int_a);
        mv(i) = min(max(mv_cmd, 0), 100);
    else
        if ti >= (k_samp + 1)*dt - 1e-12
            k_samp = k_samp + 1;
            e_k = hmed_ref - h_med(i-1);
            if strcmp(mode, 'dig_trap')
                I_trap = I_trap + 0.5*dt*(e_k + prev_e_trap);
                prev_e_trap = e_k;
                mv_cmd = mv_nom - Kc*(e_k + (1/Ti)*I_trap);
            else % dig_slc500
                e_slc = h_med(i-1) - hmed_ref;
                sum_e_slc = sum_e_slc + e_slc;
                mv_cmd = mv_nom + Kc*(e_slc + (dt/Ti)*sum_e_slc);
            end
            mv_hold = min(max(mv_cmd, 0), 100);
        end
        mv(i) = mv_hold;
    end

    % Integração RK4 para a dinâmica não-linear (válvula + tanque + medidor)
    f = @(st, qa_v, mv_v) [ ...
        ((rho_a/rho)*qa_v + (rho_b/rho)*Qb_nom - Kv*Cv*(Kat*st(3))*sqrt(g*max(st(1), 1e-6))) / A; ...
        (Km*st(1) - st(2)) / tau_m; ...
        (mv_v - st(3)) / tau_at ...
        ];

    st0 = [h(i-1); h_med(i-1); mv_eff];
    k1 = f(st0, Qa_curr, mv(i));
    k2 = f(st0 + 0.5*h_step*k1, Qa_curr, mv(i));
    k3 = f(st0 + 0.5*h_step*k2, Qa_curr, mv(i));
    k4 = f(st0 + h_step*k3, Qa_curr, mv(i));
    st1 = st0 + (h_step/6)*(k1 + 2*k2 + 2*k3 + k4);

    h(i) = st1(1);
    h_med(i) = st1(2);
    mv_eff = st1(3);
end

href_vec = Km * h_nom * (1 + 0.10*strcmp(scen, 'href')*(t >= 60));
iae = trapz(t, abs(href_vec - h_med));
end