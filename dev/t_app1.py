from playwright.sync_api import sync_playwright
from mock import MOCK,ARGS
import time
errs=[]
with sync_playwright() as p:
    b=p.chromium.launch(args=ARGS)
    pg=b.new_page(viewport={'width':1280,'height':720}); pg.add_init_script(MOCK)
    pg.on('pageerror',lambda e:errs.append('PAGEERR '+str(e)[:200]))
    t=time.time(); pg.goto('file:///home/claude/swf/app/index.html?auto=1')
    pg.wait_for_function("window.__ready===1",timeout=90000); print('pronto em %.1fs'%(time.time()-t))
    pg.wait_for_timeout(2500); pg.screenshot(path='app_1_title.png')
    print(pg.evaluate("document.getElementById('dbg').innerText"))
    print('errors',errs); b.close()
