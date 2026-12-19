from playwright.sync_api import sync_playwright
from mock import MOCK,ARGS
def curpos(pg): return pg.evaluate("[__bomb.cur.x,__bomb.cur.y,__bomb.cur.active]")
def goto(pg,tx,ty,tol=5):
    for _ in range(150):
        x,y,_a=curpos(pg); dx,dy=tx-x,ty-y
        if abs(dx)<=tol and abs(dy)<=tol: break
        pg.evaluate(f"paxis(0,2,{max(-1,min(1,dx/40)) if abs(dx)>tol else 0});paxis(0,3,{max(-1,min(1,dy/40)) if abs(dy)>tol else 0})"); pg.wait_for_timeout(60)
    pg.evaluate("paxis(0,2,0);paxis(0,3,0)"); pg.wait_for_timeout(150)
def press(pg,btn,ms=200,i=0):
    pg.evaluate(f"pbtn({i},{btn},true)"); pg.wait_for_timeout(ms); pg.evaluate(f"pbtn({i},{btn},false)"); pg.wait_for_timeout(250)
def hold(pg,btn,ms,i=0):
    pg.evaluate(f"pbtn({i},{btn},true)"); pg.wait_for_timeout(ms); pg.evaluate(f"pbtn({i},{btn},false)"); pg.wait_for_timeout(300)
with sync_playwright() as p:
    b=p.chromium.launch(args=ARGS)
    pg=b.new_page(viewport={'width':1280,'height':720}); pg.add_init_script(MOCK)
    pg.goto('file:///home/claude/swf/app/index.html?auto=1'); pg.wait_for_function("window.__ready===1",timeout=90000)
    pg.evaluate("mkpad(0)"); pg.wait_for_timeout(14000)
    goto(pg,505,135); press(pg,0); pg.wait_for_timeout(2500)
    goto(pg,405,425); press(pg,0); pg.wait_for_timeout(4500)
    press(pg,0); pg.wait_for_timeout(8000)                     # confirma personagem (Espaço) + contagem
    crop=lambda n:pg.screenshot(path=n,clip={'x':160+30,'y':40,'width':420,'height':320})
    crop('mv0.png'); hold(pg,13,900); crop('mv1.png'); hold(pg,15,900); crop('mv2.png')   # baixo, direita
    pg.screenshot(path='mv_full.png')
    press(pg,9); pg.wait_for_timeout(1200); pg.screenshot(path='mv_pause.png')       # Start = pausa
    print('scheme',pg.evaluate("__bomb.scheme"))
    b.close()
