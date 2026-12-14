% GEI1064 - Projet - A0 : FIR de reference (5 coefficients)
% DONNEES PROVISOIRES (Lab A2). A remplacer par les donnees officielles.
% Usage : 1) executer ce script  2) simuler A0_FIR.slx  3) reexecuter ce script
% Ne pas ajouter "clear all" : y_mc (sortie du modele) serait efface.
clc; close all;

%% Donnees (meme generation que le Lab A2)
rng(2026);
h  = [0.5976; 0.02873; -0.1360; 0.02210; 0.00964];
Ns = 2000;  N = 5;  SNR = 10;
d     = 0.5*sign(2*randn(Ns,1)+1);                      % signal desire d(n)
noise = randn(Ns,1)*10^(-SNR);                          % bruit, comme au Lab A2
x     = filter(h,1,d) + noise;                          % entree x(n)

%% Coefficients PROVISOIRES : LMS du Lab A2 (300 echantillons, mu = 0.25)
w = zeros(N,1);  xv = zeros(N,1);
for n = 1:300
    xv = [x(n); xv(1:end-1)];
    w  = w + 0.25*(d(n) - w.'*xv)*xv;
end

%% Quantification Fix16,14 (arrondi + saturation, comme les Gateway In)
q  = @(v) min(max(round(v*2^14), -2^15), 2^15-1)/2^14;
xq = q(x);
wq = q(w);
y_matlab = filter(wq, 1, xq);                           % x(n) = 0 pour n < 0

%% Variables pour Model Composer (blocs From Workspace / Constant)
x_ts = [(0:Ns-1)' xq];

fid = fopen('A0_FIR_coefficients.csv','w');
fprintf(fid,'k,w_float,w_fix16_14\n');
fprintf(fid,'%d,%.12f,%.12f\n', [(0:N-1); w.'; wq.']);
fclose(fid);
fprintf('Coefficients (Fix16,14) :\n'); fprintf('  w%d = %.12f\n', [(0:N-1); wq.']);

%% Validation (seulement apres la simulation du modele)
if ~exist('y_mc','var')
    disp('y_mc absent : simuler A0_FIR.slx, puis reexecuter ce script.');
    return
end
y_mc = double(y_mc(:));

% Latence L : decalage qui minimise l'erreur
Lmax = 10;  err = inf(Lmax+1,1);
for L = 0:Lmax
    M = min(Ns, numel(y_mc)-L);
    err(L+1) = mean(abs(y_matlab(1:M) - y_mc(1+L:M+L)));
end
[~,i] = min(err);  L = i-1;
M  = min(Ns, numel(y_mc)-L);
ym = y_matlab(1:M);  yc = y_mc(1+L:M+L);  dy = ym - yc;

fprintf('Latence L_A0 = %d cycle(s), %d echantillons compares\n', L, M);
fprintf('Emax,y = %.6e\nMAE_y  = %.6e\nMSE_y  = %.6e\n', max(abs(dy)), mean(abs(dy)), mean(dy.^2));

fid = fopen('A0_FIR_signals.csv','w');
fprintf(fid,'n,input,reference,y_matlab,y_mc,error_matlab,error_mc,abs_diff\n');
fprintf(fid,'%d,%.12f,%.12f,%.12f,%.12f,%.12f,%.12f,%.12e\n', ...
    [(0:M-1); xq(1:M).'; d(1:M).'; ym.'; yc.'; (d(1:M)-ym).'; (d(1:M)-yc).'; abs(dy).']);
fclose(fid);

figure;
subplot(2,1,1); plot(0:199, ym(1:200), 0:199, yc(1:200), '--');
legend('MATLAB','Model Composer'); xlabel('n'); ylabel('y(n)'); title('A0 : sorties (200 premiers echantillons)');
subplot(2,1,2); plot(0:M-1, abs(dy));
xlabel('n'); ylabel('|\Delta y(n)|'); title('A0 : ecart absolu');
saveas(gcf,'A0_FIR_validation.png');
