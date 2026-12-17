%Model acoustic pressure amplification in a Helmholtz resonator
% and estimate electrical power harvested via a coupled piezoelectric transducer.

clear; clc; close all;

%% 1. Physical & Acoustic Parameters
c = 343;            % Speed of sound in air (m/s)
rho = 1.225;        % Air density (kg/m^3)
p_in = 2.0;         % Incident acoustic pressure amplitude (Pa, ~100 dB SPL)

% Helmholtz Resonator Geometry
r_neck = 0.005;     % Neck radius (m) -> 5 mm
A_neck = pi * r_neck^2;
L_neck = 0.015;     % Physical neck length (m) -> 15 mm
L_eff  = L_neck + 1.7 * r_neck; % Effective neck length with end correction (m)
V_cav  = 1.0e-4;    % Cavity volume (m^3) -> 100 cm^3

% Resonant Frequency (Hz)
f0 = (c / (2 * pi)) * sqrt(A_neck / (V_cav * L_eff));
w0 = 2 * pi * f0;

% Quality Factor & Damping (typical acoustic resonator Q ~ 10 to 30)
Q = 15;
zeta = 1 / (2 * Q);

%% 2. Frequency Sweep (Acoustic Pressure Amplification)
f = linspace(100, 1000, 1000);
w = 2 * pi * f;

% Normalized frequency response of Helmholtz resonator cavity pressure
H_mag = 1 ./ sqrt((1 - (w./w0).^2).^2 + (2 * zeta * (w./w0)).^2);
P_cav = p_in * H_mag; % Amplified pressure inside cavity (Pa)

%% 3. Piezoelectric Transducer & Load Circuit Model
d_eff = 2.5e-4;     % Effective piezoelectric pressure-to-voltage sensitivity (V/Pa)
C_p   = 25e-9;      % Piezoelectric capacitance (F) -> 25 nF
R_load = 1 ./ (w0 * C_p); % Optimal impedance-matched load resistor at f0 (Ohms)

% Open-circuit voltage & RMS harvested power across matched resistive load
V_oc = d_eff * P_cav;
Z_c  = 1 ./ (w * C_p);
V_load_rms = (V_oc / sqrt(2)) .* (R_load ./ sqrt(R_load^2 + Z_c.^2));
P_harvest_uW = (V_load_rms.^2 ./ R_load) * 1e6; % Power in microwatts (uW)

[P_max, idx_max] = max(P_harvest_uW);
f_peak = f(idx_max);

%% 4. Display Key Results
fprintf('--- Helmholtz-Piezo Harvester Results ---\n');
fprintf('Theoretical Resonant Frequency (f0): %.2f Hz\n', f0);
fprintf('Peak Cavity Pressure at Resonance:   %.2f Pa (Gain = %.1fx)\n', max(P_cav), max(H_mag));
fprintf('Matched Load Resistance (R_opt):     %.1f kOhm\n', R_load/1e3);
fprintf('Max Harvested Power (at %.1f Hz):    %.2f uW\n', f_peak, P_max);

%% 5. Plots
figure('Color', 'w', 'Position', [100, 100, 900, 400]);

subplot(1, 2, 1);
plot(f, P_cav, 'b', 'LineWidth', 1.8); hold on;
xline(f0, '--r', sprintf('f_0 = %.1f Hz', f0), 'LabelVerticalAlignment', 'bottom');
grid on;
xlabel('Frequency (Hz)');
ylabel('Cavity Pressure Amplitude (Pa)');
title('Acoustic Pressure Amplification');

subplot(1, 2, 2);
plot(f, P_harvest_uW, 'Color', [0.1 0.6 0.3], 'LineWidth', 1.8); hold on;
plot(f_peak, P_max, 'ro', 'MarkerFaceColor', 'r');
text(f_peak + 15, P_max, sprintf('Max: %.2f \\muW', P_max), 'FontSize', 9);
grid on;
xlabel('Frequency (Hz)');
ylabel('Harvested Power (\muW)');
title('Impedance-Matched Electrical Power');