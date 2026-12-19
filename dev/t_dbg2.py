from playwright.sync_api import sync_playwright
from mock import MOCK,ARGS
def curpos(pg): return pg.evaluate("[__bomb.cur.x,__bomb.cur.y,__bomb.cur.active]")
def goto(pg,tx,ty,tol=5):
    for _ in range(120):
        x,y,_a=curpos(pg); dx,dy=tx-x,ty-y
        if abs(dx)<=tol and abs(dy)<=tol: break
        pg.evaluate(f"paxis(0,2,{max(-1,min(1,dx/40)) if abs(dx)>tol else 0});paxis(0,3,{max(-1,min(1,dy/40)) if abs(dy)>tol else 0})"); pg.wait_for_timeout(60)
    pg.evaluate("paxis(0,2,0);paxis(0,3,0)"); pg.wait_for_timeout(120)
with sync_playwright() as p:
    b=p.chromium.launch(args=ARGS)
    pg=b.new_page(viewport={'width':1280,'height':720}); pg.add_init_script(MOCK)
    pg.goto('file:///home/claude/swf/app/index.html?auto=1'); pg.wait_for_function("window.__ready===1",timeout=90000)
    pg.evaluate("mkpad(0)"); pg.wait_for_timeout(14000)
    pg.evaluate("""()=>{window.EV=[];const c=document.querySelector('ruffle-player').shadowRoot.querySelector('canvas');
      for(const t of ['pointermove','pointerdown','pointerup'])c.addEventListener(t,e=>EV.push(t+':'+Math.round(e.offsetX)+','+Math.round(e.offsetY)),true)}""")
    goto(pg,505,135); print('cursor at',curpos(pg),'events so far',pg.evaluate("EV.length"))
    pg.evaluate("pbtn(0,0,true)"); pg.wait_for_timeout(300); pg.evaluate("pbtn(0,0,false)"); pg.wait_for_timeout(2500)
    print('last events',pg.evaluate("EV.slice(-4)")); pg.screenshot(path='dbg2.png'); b.close()
