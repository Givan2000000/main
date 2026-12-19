from playwright.sync_api import sync_playwright
from mock import MOCK,ARGS
import time
errs=[]
def curpos(pg): return pg.evaluate("[__bomb.cur.x,__bomb.cur.y,__bomb.cur.active]")
def goto(pg,tx,ty,tol=6):
    for _ in range(80):
        x,y,_a=curpos(pg); dx,dy=tx-x,ty-y
        if abs(dx)<=tol and abs(dy)<=tol: break
        pg.evaluate(f"paxis(0,2,{max(-1,min(1,dx/40)) if abs(dx)>tol else 0});paxis(0,3,{max(-1,min(1,dy/40)) if abs(dy)>tol else 0})"); pg.wait_for_timeout(60)
    pg.evaluate("paxis(0,2,0);paxis(0,3,0)"); pg.wait_for_timeout(80)
def press(pg,btn,ms=140):
    pg.evaluate(f"pbtn(0,{btn},true)"); pg.wait_for_timeout(ms); pg.evaluate(f"pbtn(0,{btn},false)"); pg.wait_for_timeout(200)
with sync_playwright() as p:
    b=p.chromium.launch(args=ARGS)
    pg=b.new_page(viewport={'width':1280,'height':720}); pg.add_init_script(MOCK)
    pg.on('pageerror',lambda e:errs.append('PAGEERR '+str(e)[:200]))
    pg.goto('file:///home/claude/swf/app/index.html?auto=1'); pg.wait_for_function("window.__ready===1",timeout=90000)
    pg.evaluate("mkpad(0)"); pg.wait_for_timeout(14000); pg.screenshot(path='app_2_menu.png')
    goto(pg,505,135); press(pg,0); pg.wait_for_timeout(2500); pg.screenshot(path='app_3_settings.png')
    goto(pg,405,425); press(pg,0); pg.wait_for_timeout(4500); pg.screenshot(path='app_4_select.png')
    pg.evaluate("pbtn(0,15,true)"); pg.wait_for_timeout(150); pg.evaluate("pbtn(0,15,false)"); pg.wait_for_timeout(700); pg.screenshot(path='app_5_select2.png')
    press(pg,0); pg.wait_for_timeout(7000); pg.screenshot(path='app_6_game0.png')
    pg.evaluate("pbtn(0,15,true)"); pg.wait_for_timeout(1200); pg.evaluate("pbtn(0,15,false)"); pg.wait_for_timeout(300); pg.screenshot(path='app_7_moved.png')
    press(pg,0,200); pg.wait_for_timeout(300); pg.screenshot(path='app_8_bomb.png')
    print('scheme',pg.evaluate("__bomb.scheme"),'errors',errs); b.close()
