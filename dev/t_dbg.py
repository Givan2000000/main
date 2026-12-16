from playwright.sync_api import sync_playwright
from mock import MOCK,ARGS
with sync_playwright() as p:
    b=p.chromium.launch(args=ARGS)
    pg=b.new_page(viewport={'width':1280,'height':720}); pg.add_init_script(MOCK)
    pg.goto('file:///home/claude/swf/app/index.html?auto=1'); pg.wait_for_function("window.__ready===1",timeout=90000)
    pg.evaluate("mkpad(0)"); pg.wait_for_timeout(14000)
    pg.evaluate("""()=>{window.EV=[];const c=document.querySelector('ruffle-player').shadowRoot.querySelector('canvas');
      for(const t of ['pointermove','pointerdown','pointerup','pointerenter'])c.addEventListener(t,e=>EV.push(t+':'+Math.round(e.offsetX)+','+Math.round(e.offsetY)+':'+e.button+'/'+e.buttons),true)}""")
    print('cur before',pg.evaluate("JSON.stringify(__bomb.cur)"))
    pg.evaluate("paxis(0,2,1)"); pg.wait_for_timeout(600); pg.evaluate("paxis(0,2,0)")
    print('cur after stick',pg.evaluate("JSON.stringify(__bomb.cur)"),'events',pg.evaluate("EV.length"),pg.evaluate("EV.slice(-3)"))
    pg.evaluate("pbtn(0,0,true)"); pg.wait_for_timeout(200); pg.evaluate("pbtn(0,0,false)"); pg.wait_for_timeout(300)
    print('after A: events',pg.evaluate("EV.slice(-4)"),'cur',pg.evaluate("JSON.stringify(__bomb.cur)"))
    print('canvas rect',pg.evaluate("JSON.stringify(document.querySelector('ruffle-player').shadowRoot.querySelector('canvas').getBoundingClientRect())"))
    b.close()
