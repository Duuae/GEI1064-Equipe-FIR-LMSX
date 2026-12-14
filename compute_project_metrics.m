% compute_project_metrics.m - recalcule validation, convergence et gains a partir des CSV (01_CSV)
% Lancer depuis 02_MATLAB_VALIDATION. DONNEES PROVISOIRES.
here = fileparts(mfilename('fullpath')); csvd = fullfile(here,'..','01_CSV');
arch = {'A1_LMS','A2_RLA_D1_5_D2_3','A3_RLA_Retimed'}; lat = [0 0 2];
fprintf('--- A0 ---\n');
T0 = readtable(fullfile(csvd,'A0_FIR_signals.csv'));
d0 = abs(T0.y_matlab - T0.y_mc);
fprintf('A0 Emax_y=%g MAE_y=%g MSE_y=%g\n', max(d0), mean(d0), mean(d0.^2));
for k = 1:3
  T = readtable(fullfile(csvd,[arch{k} '_signals.csv'])); L = lat(k);
  vn = T.Properties.VariableNames;
  ym = T.(vn{contains(vn,'y_matlab')}); em = T.(vn{contains(vn,'e_matlab')});
  n = height(T)-L; dy = abs(ym(1:n)-T.y_mc(1+L:n+L)); de = abs(em(1:n)-T.e_mc(1+L:n+L));
  W = readtable(fullfile(csvd,[arch{k} '_weights.csv']));
  wm = W{:,2:6}; wc = W{:,7:11}; dw = max(max(abs(wm-wc)));
  mse = @(a,b) mean(em(a:b).^2); Ge = 10*log10(mse(1,200)/mse(1801,2000));
  fprintf('%s lat=%d Emax_y=%g MAE_y=%g MSE_y=%g Emax_e=%g max|dw|=%g MSE_start=%.4g MSE_ss=%.4g Ge=%.2f dB\n', ...
    arch{k},L,max(dy),mean(dy),mean(dy.^2),max(de),dw,mse(1,200),mse(1801,2000),Ge);
end
A1 = readtable(fullfile(csvd,'A1_LMS_weights.csv')); A2 = readtable(fullfile(csvd,'A2_RLA_D1_5_D2_3_weights.csv'));
fprintf('||w_A1-w_A2||_2 final = %.4g\n', norm(A1{end,2:6}-A2{end,2:6}));
Ln = readlines(fullfile(csvd,'timing_comparison.csv')); t = zeros(4,1);   % critical_path_ns, lignes A0..A3
for k = 1:4, p = split(Ln(k+1),','); t(k) = str2double(p(3)); end
G = @(a,b) 100*(a-b)/a; F = @(a,b) 100*(1/b-1/a)/(1/a);
fprintf('G_CP RLA(A1->A2)=%.1f%%  RET(A2->A3)=%.1f%%  TOTAL(A1->A3)=%.1f%%\n',G(t(2),t(3)),G(t(3),t(4)),G(t(2),t(4)));
fprintf('G_f  RLA=%.1f%%  RET=%.1f%%  TOTAL=%.1f%%\n',F(t(2),t(3)),F(t(3),t(4)),F(t(2),t(4)));
