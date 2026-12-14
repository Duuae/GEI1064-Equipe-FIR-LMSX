import numpy as np, csv, os, math
P=os.path.expanduser("~/mnt/GEI1064-VLSI/Projet de session/Preuve_GEI1064_EquipeXX/01_CSV/")
R=list(csv.DictReader(open(P+'A2_RLA_D1_5_D2_3_signals.csv')))
x=np.array([float(r['input']) for r in R]); d=np.array([float(r['reference']) for r in R])
ymc=np.array([float(r['y_mc']) for r in R]); emc=np.array([float(r['e_mc']) for r in R])
D1,D2,mu,N=5,3,0.25,5
def sim(cf,hp=False):
    nov=[0]
    def Q(u,F,Wb):
        if hp: return u
        s=np.asarray(u,dtype=float)*2.0**F
        s=np.sign(s)*np.floor(np.abs(s)+0.5) if cf['mode']=='round' else np.floor(s)
        lo,hi=-2.0**(Wb-1),2.0**(Wb-1)-1
        nov[0]+=int(np.sum((s<lo)|(s>hi)))
        s=np.clip(s,lo,hi) if cf['ovf']=='sat' else (s-lo)%(2.0**Wb)+lo
        return s/2.0**F
    Fs,Ws,Fw,Ww=(0,0,0,0) if hp else (cf['Fs'],cf['Ws'],cf['Fw'],cf['Ww'])
    Ns=len(x); xq=Q(x,Fs,Ws); dq=Q(d,Fs,Ws)
    w=np.zeros(N); W=np.zeros((Ns,N)); XV=np.zeros((Ns,N)); G=np.zeros(Ns)
    o=dict(y=np.zeros(Ns),e=np.zeros(Ns),g=np.zeros(Ns),a=np.zeros(Ns),p=np.zeros((Ns,N)),dw=np.zeros((Ns,N)))
    for n in range(Ns):
        xv=np.array([xq[n-k] if n-k>=0 else 0.0 for k in range(N)])
        W[n]=w; XV[n]=xv
        wu=W[n-D2] if n-D2>=0 else np.zeros(N)
        p=wu*xv; a=p.sum(); y=float(Q(a,Fs,Ws)); e=float(Q(dq[n]-y,Fs,Ws)); g=float(Q(mu*e,Fs,Ws)); G[n]=g
        dw=G[n-D1]*XV[n-D1] if n-D1>=0 else np.zeros(N)
        w=Q(w+dw,Fw,Ww)
        o['y'][n]=y;o['e'][n]=e;o['g'][n]=g;o['a'][n]=a;o['p'][n]=p;o['dw'][n]=dw
    o.update(x=xq,d=dq,W=W,nov=nov[0]); return o
mk=lambda n,Ws,Fs,Ww,Fw,m,o:dict(name=n,Ws=Ws,Fs=Fs,Ww=Ww,Fw=Fw,mode=m,ovf=o)
C=[mk('P0_ROUND_SAT',16,14,16,14,'round','sat'),mk('P1_ROUND_SAT',14,12,14,12,'round','sat'),mk('P1_TRUNC_SAT',14,12,14,12,'trunc','sat'),
 mk('P1_ROUND_WRAP',14,12,14,12,'round','wrap'),mk('P1H_ROUND_SAT',14,13,14,12,'round','sat'),mk('P2_ROUND_SAT',12,10,12,10,'round','sat'),
 mk('P2_TRUNC_SAT',12,10,12,10,'trunc','sat'),mk('P2_ROUND_WRAP',12,10,12,10,'round','wrap'),mk('P2H_ROUND_SAT',12,11,12,10,'round','sat')]
H=sim({},True)
names=['x','d','y','e','mue']; Z=[H['x'],H['d'],H['y'],H['e'],H['g']]
for k in range(5): names.append(f'p{k}'); Z.append(H['p'][:,k])
names.append('aFIR'); Z.append(H['a'])
for k in range(5): names.append(f'dw{k}'); Z.append(H['dw'][:,k])
for k in range(5): names.append(f'w{k}'); Z.append(H['W'][:,k])
Z=np.array(Z).T; K=np.cov(Z,rowvar=False); sd=np.sqrt(np.diag(K)); ma=np.abs(Z).max(0)
with open(P+'chapter11_statistics.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(['signal','mean','variance','std','min','max','max_abs'])
    for i,nm in enumerate(names): w.writerow([nm]+[f'{v:.6g}' for v in (Z[:,i].mean(),K[i,i],sd[i],Z[:,i].min(),Z[:,i].max(),ma[i])])
with open(P+'chapter11_covariance.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(['row_signal','column_signal','covariance','correlation'])
    for i,a in enumerate(names):
        for j,b in enumerate(names):
            c=K[i,j]/(sd[i]*sd[j]) if sd[i]*sd[j]>0 else 0
            w.writerow([a,b,f'{K[i,j]:.6g}',f'{c:.6g}'])
with open(P+'chapter11_signal_ranges.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(['signal','min','max','max_abs','reference'])
    for i,nm in enumerate(names): w.writerow([nm,f'{Z[:,i].min():.6g}',f'{Z[:,i].max():.6g}',f'{ma[i]:.6g}','A3_HIGH_PRECISION'])
groups=[('entree_desire (x,d)',['x','d']),('sortie_erreur (y,e,mue)',['y','e','mue']),('produits (p0..p4)',[f'p{k}' for k in range(5)]),('accumulation FIR (aFIR)',['aFIR']),('increments (dw0..dw4)',[f'dw{k}' for k in range(5)]),('poids (w0..w4)',[f'w{k}' for k in range(5)])]
delta=4
with open(P+'chapter11_wordlength_decision.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(['signal_group','variance','std','max_abs','delta','design_amplitude','integer_bits','total_bits','fractional_bits','rationale'])
    dec={}
    for g,m in groups:
        idx=[names.index(s) for s in m]; v=max(K[i,i] for i in idx); s=math.sqrt(v); mx=max(ma[i] for i in idx); A=max(mx,delta*s)
        ib=max(1,math.ceil(math.log2(A))+1); dec[g]=(v,s,mx,A,ib)
        for Wb in (16,14,12):
            w.writerow([g,f'{v:.6g}',f'{s:.6g}',f'{mx:.6g}',delta,f'{A:.6g}',ib,Wb,Wb-ib,f'A=max(pic,{delta}*sigma) -> {ib} bit(s) entier(s) signe inclus ; mot {Wb} bits'])
with open(P+'chapter11_signal_formats.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(['configuration','signal_group','word_length','fractional_bits','signed','rounding_mode','overflow_mode'])
    for c in C:
        w.writerow([c['name'],'signaux x d y e mue',c['Ws'],c['Fs'],'yes',c['mode'],c['ovf']])
        w.writerow([c['name'],'poids w0..w4',c['Ww'],c['Fw'],'yes',c['mode'],c['ovf']])
        w.writerow([c['name'],'produits et somme FIR (precision complete)',2*c['Ws']+3,2*c['Fs'],'yes','exact','none'])
        w.writerow([c['name'],'accumulateur de mise a jour (precision complete avant arrondi)',c['Ww']+c['Ws']+2,c['Fw']+c['Fs'],'yes','exact','none'])
rows=[]
with open(P+'chapter11_precision.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(['configuration','Ws','Fs','Ww','Fw','rounding','overflow','N_overflow','MSE_y','SNRq_dB','MSE_start','MSE_ss','Ge_dB','Ew_max','stable'])
    for c in C:
        r=sim(c); qy=H['y']-r['y']; mse=np.mean(qy**2); snr=10*math.log10(np.sum(H['y']**2)/max(np.sum(qy**2),1e-300))
        ms=np.mean(r['e'][:200]**2); mss=np.mean(r['e'][1800:]**2); Ge=10*math.log10(ms/mss); Ew=np.abs(H['W'][-1]-r['W'][-1]).max()
        st=int(np.all(np.isfinite(r['e'])) and np.abs(r['e']).max()<2)
        w.writerow([c['name'],c['Ws'],c['Fs'],c['Ww'],c['Fw'],c['mode'],c['ovf'],r['nov'],f'{mse:.6g}',f'{snr:.2f}',f'{ms:.6g}',f'{mss:.6g}',f'{Ge:.2f}',f'{Ew:.6g}',st])
        print(f"{c['name']:15s} Nov={r['nov']:<5d} MSEy={mse:.3g} SNRq={snr:6.2f} MSEs={ms:.3g} MSEss={mss:.3g} Ge={Ge:6.2f} Ew={Ew:.3g} st={st}")
        if c['name']=='P0_ROUND_SAT': print('P0 vs A2 MC: max|dy|',np.abs(r['y']-ymc).max(),'max|de|',np.abs(r['e']-emc).max())
print('HP Ge',10*math.log10(np.mean(H['e'][:200]**2)/np.mean(H['e'][1800:]**2)))
for i,nm in enumerate(names): print(f'{nm}: std={sd[i]:.4g} maxabs={ma[i]:.4g}')
for g,v in dec.items(): print(g,v)
