% chapter11_analysis.m - Chapitre 11 : mise a l'echelle, quantification et bruit d'approximation (A3 fige)
% Reference haute precision A3_HIGH_PRECISION (double), statistiques/covariance des noeuds, dynamique,
% decision de bits entiers, configurations P0/P1/P2 (TRUNC/ROUND, saturation/wrap-around), metriques.
% A3 = A2 retarde (equivalence demontree) : la numerique est celle de A2 avec D1=5, D2=3, mu=0.25.
% DONNEES PROVISOIRES. Sorties dans ../01_CSV.
here = fileparts(mfilename('fullpath')); csvd = fullfile(here,'..','01_CSV');
T  = readtable(fullfile(csvd,'A2_RLA_D1_5_D2_3_signals.csv'));
x  = T.input; d = T.reference; Ns = numel(x); D1 = 5; D2 = 3; mu = 0.25;
%% 1. Reference haute precision
HP = struct('name','HP','hp',true); H = rla_sim(x,d,HP,D1,D2,mu);
%% 2. Statistiques et covariance des noeuds
names = {'x','d','y','e','mue'};
Z = [H.x H.d H.y H.e H.g];
for k=0:4, names{end+1} = sprintf('p%d',k); Z = [Z H.p(:,k+1)]; end %#ok<AGROW>
names{end+1} = 'aFIR'; Z = [Z H.a];
for k=0:4, names{end+1} = sprintf('dw%d',k); Z = [Z H.dw(:,k+1)]; end %#ok<AGROW>
for k=0:4, names{end+1} = sprintf('w%d',k); Z = [Z H.W(:,k+1)]; end %#ok<AGROW>
zm = mean(Z,1); K = cov(Z); sd = sqrt(diag(K))'; Rr = K ./ max(sd'*sd, eps);
mn = min(Z,[],1); mx = max(Z,[],1); ma = max(abs(Z),[],1);
fid = fopen(fullfile(csvd,'chapter11_statistics.csv'),'w'); fprintf(fid,'signal,mean,variance,std,min,max,max_abs\n');
for i=1:numel(names), fprintf(fid,'%s,%.6g,%.6g,%.6g,%.6g,%.6g,%.6g\n',names{i},zm(i),K(i,i),sd(i),mn(i),mx(i),ma(i)); end
fclose(fid);
fid = fopen(fullfile(csvd,'chapter11_covariance.csv'),'w'); fprintf(fid,'row_signal,column_signal,covariance,correlation\n');
for i=1:numel(names), for j=1:numel(names), fprintf(fid,'%s,%s,%.6g,%.6g\n',names{i},names{j},K(i,j),Rr(i,j)); end, end
fclose(fid);
fid = fopen(fullfile(csvd,'chapter11_signal_ranges.csv'),'w'); fprintf(fid,'signal,min,max,max_abs,reference\n');
for i=1:numel(names), fprintf(fid,'%s,%.6g,%.6g,%.6g,A3_HIGH_PRECISION\n',names{i},mn(i),mx(i),ma(i)); end
fclose(fid);
%% 3. Decision sur les bits entiers (delta = 4 : couvre 99,99 % d'une gaussienne)
delta = 4;
groups = {'entree_desire (x,d)',{'x','d'}; 'sortie_erreur (y,e,mue)',{'y','e','mue'}; 'produits (p0..p4)',{'p0','p1','p2','p3','p4'}; ...
          'accumulation FIR (aFIR)',{'aFIR'}; 'increments (dw0..dw4)',{'dw0','dw1','dw2','dw3','dw4'}; 'poids (w0..w4)',{'w0','w1','w2','w3','w4'}};
fid = fopen(fullfile(csvd,'chapter11_wordlength_decision.csv'),'w');
fprintf(fid,'signal_group,variance,std,max_abs,delta,design_amplitude,integer_bits,total_bits,fractional_bits,rationale\n');
for g=1:size(groups,1)
  idx = cellfun(@(s) find(strcmp(names,s)),groups{g,2});
  v = max(diag(K(idx,idx))); s = sqrt(v); m = max(ma(idx)); A = max(m, delta*s);
  ib = max(1, ceil(log2(A))+1);
  for W = [16 14 12]
    fprintf(fid,'%s,%.6g,%.6g,%.6g,%d,%.6g,%d,%d,%d,"A=max(pic,%d*sigma) -> %d bit(s) entier(s) signe inclus ; mot %d bits"\n', ...
      groups{g,1},v,s,m,delta,A,ib,W,W-ib,delta,ib,W);
  end
end
fclose(fid);
%% 4. Configurations
C = chapter11_config(); nC = numel(C); res = cell(nC,1);
fid = fopen(fullfile(csvd,'chapter11_signal_formats.csv'),'w');
fprintf(fid,'configuration,signal_group,word_length,fractional_bits,signed,rounding_mode,overflow_mode\n');
for c=1:nC
  cf = C(c);
  fprintf(fid,'%s,signaux x d y e mue,%d,%d,yes,%s,%s\n',cf.name,cf.Ws,cf.Fs,cf.mode,cf.ovf);
  fprintf(fid,'%s,poids w0..w4,%d,%d,yes,%s,%s\n',cf.name,cf.Ww,cf.Fw,cf.mode,cf.ovf);
  fprintf(fid,'%s,produits et somme FIR (precision complete),%d,%d,yes,exact,none\n',cf.name,2*cf.Ws+3,2*cf.Fs);
  fprintf(fid,'%s,accumulateur de mise a jour (precision complete avant arrondi),%d,%d,yes,exact,none\n',cf.name,cf.Ww+cf.Ws+2,cf.Fw+cf.Fs);
end
fclose(fid);
fid = fopen(fullfile(csvd,'chapter11_precision.csv'),'w');
fprintf(fid,'configuration,Ws,Fs,Ww,Fw,rounding,overflow,N_overflow,MSE_y,SNRq_dB,MSE_start,MSE_ss,Ge_dB,Ew_max,stable\n');
for c=1:nC
  cf = C(c); R = rla_sim(x,d,cf,D1,D2,mu); res{c} = R;
  qy = H.y - R.y; msey = mean(qy.^2); snr = 10*log10(sum(H.y.^2)/max(sum(qy.^2),realmin));
  ms = mean(R.e(1:200).^2); mss = mean(R.e(1801:2000).^2); Ge = 10*log10(ms/mss);
  Ew = max(abs(H.W(end,:)-R.W(end,:))); stable = all(isfinite(R.e)) && max(abs(R.e)) < 2;
  fprintf(fid,'%s,%d,%d,%d,%d,%s,%s,%d,%.6g,%.2f,%.6g,%.6g,%.2f,%.6g,%d\n',cf.name,cf.Ws,cf.Fs,cf.Ww,cf.Fw,cf.mode,cf.ovf,R.nov,msey,snr,ms,mss,Ge,Ew,stable);
  fprintf('%-15s Nov=%-6d MSEy=%.3g SNRq=%6.2f dB MSEstart=%.3g MSEss=%.3g Ge=%6.2f Ew=%.3g stable=%d\n',cf.name,R.nov,msey,snr,ms,mss,Ge,Ew,stable);
end
fclose(fid);
% controle : P0 doit egaler A2/A3 en virgule fixe (CSV Model Composer)
R0 = res{1}; fprintf('Controle P0 vs A2 Model Composer : max|dy|=%g max|de|=%g\n',max(abs(R0.y-T.y_mc)),max(abs(R0.e-T.e_mc)));
fprintf('Reference HP : Ge=%.2f dB\n',10*log10(mean(H.e(1:200).^2)/mean(H.e(1801:2000).^2)));
for i=1:numel(names), fprintf('%s: std=%.4g maxabs=%.4g\n',names{i},sd(i),ma(i)); end

function R = rla_sim(x,d,cf,D1,D2,mu)
  N = 5; Ns = numel(x); hp = isfield(cf,'hp') && cf.hp; nov = 0;
  function v = Q(u,F,Wb)
    if hp, v = u; return; end
    s = u*2^F;
    if strcmp(cf.mode,'round'), s = sign(s).*floor(abs(s)+0.5); else, s = floor(s); end
    lo = -2^(Wb-1); hi = 2^(Wb-1)-1;
    bad = (s<lo)|(s>hi); nov = nov + sum(bad(:));
    if strcmp(cf.ovf,'sat'), s = min(max(s,lo),hi); else, s = mod(s-lo,2^Wb)+lo; end
    v = s/2^F;
  end
  if hp, Fs = 0; Ws = 0; Fw = 0; Ww = 0; else, Fs = cf.Fs; Ws = cf.Ws; Fw = cf.Fw; Ww = cf.Ww; end
  xq = Q(x,Fs,Ws); dq = Q(d,Fs,Ws);
  w = zeros(1,N); W = zeros(Ns,N); XV = W; G = zeros(Ns,1);
  R.x = xq; R.d = dq; R.y = zeros(Ns,1); R.e = R.y; R.g = R.y; R.a = R.y; R.p = W; R.dw = W;
  for n = 1:Ns
    xv = zeros(1,N); for k = 0:N-1, if n-k>=1, xv(k+1) = xq(n-k); end, end
    W(n,:) = w; XV(n,:) = xv;
    if n-D2>=1, wu = W(n-D2,:); else, wu = zeros(1,N); end
    p = wu.*xv; a = sum(p); y = Q(a,Fs,Ws); e = Q(dq(n)-y,Fs,Ws); g = Q(mu*e,Fs,Ws); G(n) = g;
    if n-D1>=1, dw = G(n-D1)*XV(n-D1,:); else, dw = zeros(1,N); end
    w = Q(w+dw,Fw,Ww);
    R.y(n)=y; R.e(n)=e; R.g(n)=g; R.a(n)=a; R.p(n,:)=p; R.dw(n,:)=dw;
  end
  R.W = W; R.nov = nov;
end
