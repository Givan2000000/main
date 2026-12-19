import json,numpy as np
TOL=36
def G(v): return [np.array(x,dtype=np.int16).reshape(112,150,4)[:,:,:3] for x in v]
def load_all():
    refs=json.load(open('refs.json')); refs.pop('score',None)
    A={k:G(v) for k,v in refs.items()}
    cs=json.load(open('cs_refs.json')); A['cs1']=G(cs['cs1']); A['cs2']=G(cs['cs2'])
    c3=json.load(open('cap3.json')); A['hs']=G(c3['hs']); A['ctl']=G(c3['ctl']); A['pw']=G(c3['pw']); A['title2']=G([c3['title']])
    return A
def score(im,sig): return float(np.mean([max(abs(int(im[y>>2,x>>2][0])-r),abs(int(im[y>>2,x>>2][1])-g),abs(int(im[y>>2,x>>2][2])-b))<=TOL for x,y,r,g,b in sig]))
def build(P,others,n=20,gap=6,region=None,dist=TOL+12,stab=20):
    cands=[]
    for y in range(2,110):
      for x in range(2,148):
        X,Y=x*4+2,y*4+2
        if region and not region(X,Y): continue
        c=np.mean([t[y,x] for t in P],axis=0)
        if any(np.abs(t[y,x]-c).max()>stab for t in P): continue
        w=P[0][y-1:y+2,x-1:x+2].reshape(-1,3)
        if (w.max(0)-w.min(0)).max()>30: continue
        d=min(np.abs(o[y,x]-c).max() for o in others)
        if d<=dist: continue
        cands.append((d,x,y,c))
    cands.sort(key=lambda t:-t[0]); pts=[]
    for d,x,y,c in cands:
        if all((x-p[0])**2+(y-p[1])**2>gap**2 for p in pts): pts.append((x,y,int(c[0]),int(c[1]),int(c[2])))
        if len(pts)>=n: break
    return len(cands),[[x*4+2,y*4+2,r,g,b] for x,y,r,g,b in pts]
