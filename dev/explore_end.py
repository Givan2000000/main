from playwright.sync_api import sync_playwright
from mock import ARGS
import base64,time
PATCH="""(()=>{const g=HTMLCanvasElement.prototype.getContext;HTMLCanvasElement.prototype.getContext=function(t,a){if(t==='webgl'||t==='webgl2'||t==='experimental-webgl'){a=Object.assign({},a||{},{preserveDrawingBuffer:true})}return g.call(this,t,a)}})();"""
def grab(pg,name):
    d=pg.evaluate("document.querySelector('ruffle-player').shadowRoot.querySelector('canvas').toDataURL('image/png')")
    open(f'shots/{name}.png','wb').write(base64.b64decode(d.split(',')[1]))
def tap(pg,x,y,wait=2200):
    pg.evaluate(f"__bomb.tapAt({x},{y})"); pg.wait_for_timeout(wait)
with sync_playwright() as p:
    b=p.chromium.launch(args=ARGS+["--disable-background-timer-throttling"])
    pg=b.new_page(viewport={'width':1280,'height':720}); pg.add_init_script(PATCH)
    pg.goto('file:///home/claude/swf/app/index.html?auto=1&q=low'); pg.wait_for_function("window.__ready===1",timeout=90000); pg.wait_for_timeout(12000)
    tap(pg,505,135); tap(pg,405,425,5000)
    pg.evaluate("__bomb.sendKey('keydown','Space')"); pg.wait_for_timeout(120); pg.evaluate("__bomb.sendKey('keyup','Space')")
    pg.wait_for_timeout(8000); grab(pg,'10_g0')
    t0=time.time(); n=0
    while time.time()-t0<175:
        pg.evaluate("__bomb.sendKey('keydown','Space')"); pg.wait_for_timeout(100); pg.evaluate("__bomb.sendKey('keyup','Space')")
        pg.wait_for_timeout(1300)
        n+=1
        if n%8==0: grab(pg,'11_t%03d'%int(time.time()-t0)); print('shot',int(time.time()-t0),flush=True)
    b.close()
print('fim')
