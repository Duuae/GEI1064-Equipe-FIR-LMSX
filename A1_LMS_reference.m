% A1_LMS_reference.m - Reference MATLAB de A1 (FIR-LMS, N=5, mu=0.25, Fix16,14)
% Emulation entiere exacte : arrondi au plus proche (egalite vers l'infini), saturation 16 bits.
% DONNEES PROVISOIRES (a refaire avec le jeu officiel du prof).
% Sortie : A1_weights.csv (n, w0..w4), comparaison avec A1_LMS_signals.csv (modele Model Composer).
here = fileparts(mfilename('fullpath'));
T  = readtable(fullfile(here,'A1_LMS_signals.csv'));
Ns = height(T); N = 5;
X  = round(T.input*2^14); D = round(T.reference*2^14);
rs  = @(v,sh) sign(v).*floor(abs(v)/2^sh + 0.5);
sat = @(v) min(max(v,-32768),32767);
w = zeros(1,N); y = zeros(Ns,1); e = y; W = zeros(Ns,N);
for n = 1:Ns
  xv = zeros(1,N);
  for k = 0:N-1, if n-k >= 1, xv(k+1) = X(n-k); end, end
  W(n,:) = w;
  y(n) = sat(rs(w*xv',14));
  e(n) = sat(D(n)-y(n));
  g    = rs(e(n),2);                         % mu = 0.25 -> decalage de 2 bits
  w    = sat(rs(w*2^14 + g*xv,14));
end
W = W/2^14; y = y/2^14; e = e/2^14;
writematrix([(0:Ns-1)' W], fullfile(here,'A1_weights.csv'));
Ee = max(abs(e-T.e_mc)); Ey = max(abs(y-T.y_mc)); Ew = max(max(abs(W-[T.w0 T.w1 T.w2 T.w3 T.w4])));
mse = @(a,b) mean(e(a:b).^2);
Ge  = 10*log10(mse(1,200)/mse(1801,2000));
fprintf('A1 : Emax y=%g e=%g w=%g | MSE debut %.4g fin %.4g | Ge = %.2f dB\n',Ey,Ee,Ew,mse(1,200),mse(1801,2000),Ge);
fprintf('w final = %s\n', mat2str(W(end,:),6));
