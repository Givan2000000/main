import numpy as np, json, sys, glob, os
from PIL import Image
S=1.6
def load(n): return np.asarray(Image.open(f'shots/{n}.png').convert('RGB'),dtype=np.int16)
# tela -> arquivos de referência (todas devem produzir a mesma assinatura)
SCREENS=json.load(open('screens_ref.json'))
imgs={k:[load(f) for f in v['files']] for k,v in SCREENS.items()}
def uniform(im,x,y,r=4):
    w=im[y-r:y+r+1,x-r:x+r+1].reshape(-1,3); return (w.max(0)-w.min(0)).max()<=10
rng=np.random.default_rng(1)
sigs={}
for k,v in SCREENS.items():
    ref=imgs[k]; region=v.get('region')   # região opcional (x0,y0,x1,y1 em coords do palco)
    x0,y0,x1,y1=region if region else (4,4,596,446)
    cand=[]
    for _ in range(6000):
        gx=rng.integers(x0,x1); gy=rng.integers(y0,y1); px,py=int(gx*S),int(gy*S)
        if px<6 or py<6 or px>953 or py>713: continue
        c=ref[0][py,px]
        # uniforme e estável entre as referências da própria tela
        if not all(uniform(r_,px,py) for r_ in ref): continue
        if any(np.abs(r_[py,px]-c).max()>12 for r_ in ref[1:]): continue
        # distinto de todas as outras telas
        d=min((np.abs(o[py,px]-c).max() for kk,ol in imgs.items() if kk!=k for o in ol),default=255)
        if d<70: continue
        cand.append((d,gx,gy,c))
    cand.sort(key=lambda t:-t[0])
    pts=[]
    for d,gx,gy,c in cand:       # espalha: exige distância mínima entre pontos
        if all((gx-p[0])**2+(gy-p[1])**2>30**2 for p in pts): pts.append((int(gx),int(gy),int(c[0]),int(c[1]),int(c[2])))
        if len(pts)>=18: break
    sigs[k]=pts; print(k,len(cand),'candidatos ->',len(pts),'pontos')
json.dump(sigs,open('sigs.json','w'))
# matriz de confusão
def score(im,pts): 
    ok=0
    for gx,gy,r,g,b in pts:
        p=im[int(gy*S),int(gx*S)]; ok+= (abs(p[0]-r)<=45 and abs(p[1]-g)<=45 and abs(p[2]-b)<=45)
    return ok/len(pts) if pts else 0
print('\nreconhecimento (linhas=imagem real, colunas=assinatura):')
names=list(sigs)
print(' '*14+' '.join(n[:9].ljust(9) for n in names))
for k in names:
    for im in imgs[k][:1]:
        print(k[:13].ljust(14)+' '.join(('%.2f'%score(im,sigs[n])).ljust(9) for n in names))
