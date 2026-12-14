% A2_RLA_reference.m - Reference MATLAB de A2 (relaxed look-ahead, D1=5, D2=3, LA=1)
%   e(n) = d(n) - w(n-D2)' x(n)           (chemin FIR avec poids retardes de D2)
%   w(n+1) = w(n) + mu*e(n-D1)*x(n-D1)    (mise a jour avec erreur et entree retardees de D1)
% Fix16,14, arrondi au plus proche + saturation. DONNEES PROVISOIRES.
% Sorties : A2_weights.csv, comparaison avec A2_RLA_D1_5_D2_3_signals.csv, ecart de poids A1/A2.
here = fileparts(mfilename('fullpath'));
T  = readtable(fullfile(here,'A2_RLA_D1_5_D2_3_signals.csv'));
Ns = height(T); N = 5; D1 = 5; D2 = 3;
X  = round(T.input*2^14); D = round(T.reference*2^14);
rs  = @(v,sh) sign(v).*floor(abs(v)/2^sh + 0.5);
sat = @(v) min(max(v,-32768),32767);
w = zeros(1,N); y = zeros(Ns,1); e = y; g = y; W = zeros(Ns,N); XV = zeros(Ns,N);
for n = 1:Ns
  xv = zeros(1,N);
  for k = 0:N-1, if n-k >= 1, xv(k+1) = X(n-k); end, end
  XV(n,:) = xv; W(n,:) = w;
  if n-D2 >= 1, wu = W(n-D2,:); else, wu = zeros(1,N); end
  y(n) = sat(rs(wu*xv',14));
  e(n) = sat(D(n)-y(n));
  g(n) = rs(e(n),2);
  if n-D1 >= 1, gu = g(n-D1); xu = XV(n-D1,:); else, gu = 0; xu = zeros(1,N); end
  w = sat(rs(w*2^14 + gu*xu,14));
end
W = W/2^14; y = y/2^14; e = e/2^14;
writematrix([(0:Ns-1)' W], fullfile(here,'A2_weights.csv'));
Ee = max(abs(e-T.e_mc)); Ey = max(abs(y-T.y_mc)); Ew = max(max(abs(W-[T.w0 T.w1 T.w2 T.w3 T.w4])));
mse = @(a,b) mean(e(a:b).^2);
Ge  = 10*log10(mse(1,200)/mse(1801,2000));
fprintf('A2 : Emax y=%g e=%g w=%g | MSE debut %.4g fin %.4g | Ge = %.2f dB\n',Ey,Ee,Ew,mse(1,200),mse(1801,2000),Ge);
fprintf('w final = %s\n', mat2str(W(end,:),6));
f1 = fullfile(here,'..','A1','A1_weights.csv');
if exist(f1,'file')
  W1 = readmatrix(f1); dw = norm(W1(end,2:end)-W(end,:));
  fprintf('Delta w final ||wA1-wA2||_2 = %.4g\n',dw);
  writematrix([(0:Ns-1)' vecnorm(W1(:,2:end)-W,2,2)], fullfile(here,'A1_A2_delta_w.csv'));
end
