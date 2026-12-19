from playwright.sync_api import sync_playwright
from mock import ARGS
import base64
PATCH="""(()=>{const g=HTMLCanvasElement.prototype.getContext;HTMLCanvasElement.prototype.getContext=function(t,a){if(t==='webgl'||t==='webgl2'||t==='experimental-webgl'){a=Object.assign({},a||{},{preserveDrawingBuffer:true})}return g.call(this,t,a)}})();"""
def grab(pg,name):
    d=pg.evaluate("document.querySelector('ruffle-player').shadowRoot.querySelector('canvas').toDataURL('image/png')")
    open(f'shots/{name}.png','wb').write(base64.b64decode(d.split(',')[1]))
def tap(pg,x,y,wait=2200):
    pg.evaluate(f"__bomb.tapAt({x},{y})"); pg.wait_for_timeout(wait)
def key(pg,code,ms=120):
    pg.evaluate(f"__bomb.sendKey('keydown','{code}')"); pg.wait_for_timeout(ms); pg.evaluate(f"__bomb.sendKey('keyup','{code}')"); pg.wait_for_timeout(300)
with sync_playwright() as p:
    b=p.chromium.launch(args=ARGS)
    pg=b.new_page(viewport={'width':1280,'height':720}); pg.add_init_script(PATCH)
    pg.goto('file:///home/claude/swf/app/index.html?auto=1'); pg.wait_for_function("window.__ready===1",timeout=90000); pg.wait_for_timeout(13000)
    grab(pg,'01_title')
    tap(pg,505,193); grab(pg,'02_highscores')
    tap(pg,487,414); grab(pg,'02b_title')
    tap(pg,505,251); grab(pg,'03_controls')
    tap(pg,405,425); grab(pg,'04_powerups')
    tap(pg,193,425); tap(pg,193,425); grab(pg,'04b_title')
    tap(pg,505,135); grab(pg,'05_settings')
    tap(pg,300,331,1500); grab(pg,'06_dropdown')
    tap(pg,300,331,1200); grab(pg,'06b_settings_closed')
    tap(pg,405,425,5000); grab(pg,'07_charselect')
    key(pg,'Space'); pg.wait_for_timeout(9000); grab(pg,'08_game')
    tap(pg,60,416,1500); grab(pg,'09_pause')
    b.close()
print('ok')
