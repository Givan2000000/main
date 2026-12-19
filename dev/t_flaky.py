from playwright.sync_api import sync_playwright
from mock import MOCK,ARGS
import io
from PIL import Image
def curpos(pg): return pg.evaluate("[round(__bomb.cur.x),round(__bomb.cur.y),__bomb.cur.active]".replace('round','Math.round'))
def goto(pg,tx,ty,tol=5):
    for _ in range(200):
        x,y,_a=curpos(pg); dx,dy=tx-x,ty-y
        if abs(dx)<=tol and abs(dy)<=tol: break
        pg.evaluate(f"paxis(0,2,{max(-1,min(1,dx/40)) if abs(dx)>tol else 0});paxis(0,3,{max(-1,min(1,dy/40)) if abs(dy)>tol else 0})"); pg.wait_for_timeout(60)
    pg.evaluate("paxis(0,2,0);paxis(0,3,0)"); pg.wait_for_timeout(150)
with sync_playwright() as p:
    for trial in range(1):
        b=p.chromium.launch(args=ARGS)
        pg=b.new_page(viewport={'width':1280,'height':720}); pg.add_init_script(MOCK)
        pg.goto('file:///home/claude/swf/app/index.html?auto=1'); pg.wait_for_function("window.__ready===1",timeout=90000)
        pg.evaluate("mkpad(0)"); pg.wait_for_timeout(14000)
        fps=pg.evaluate("new Promise(r=>{let n=0,t=performance.now();function f(){n++;performance.now()-t<1000?requestAnimationFrame(f):r(n)}requestAnimationFrame(f)})")
        base=Image.open(io.BytesIO(pg.screenshot())).convert('L').resize((64,36)); goto(pg,505,135); st=curpos(pg)
        before=Image.open('/home/claude/swf/ex_blank.png').convert('L').resize((64,36)) if False else None
        pg.evaluate("pbtn(0,0,true)"); pg.wait_for_timeout(300); pg.evaluate("pbtn(0,0,false)"); pg.wait_for_timeout(2500)
        after=Image.open(io.BytesIO(pg.screenshot())).convert('L').resize((64,36))
        d=sum(abs(a-b2) for a,b2 in zip(base.getdata(),after.getdata()))/(64*36)
        print('trial',trial,'fps~',fps,'cursor',st,'screen change=%.1f'%d, 'OK' if d>8 else 'NAO MUDOU')
        b.close()
