from playwright.sync_api import sync_playwright
HOOK="""
window.__reg=[];const _a=EventTarget.prototype.addEventListener;
EventTarget.prototype.addEventListener=function(t,f,o){try{if(/^(pointer|mouse|key|focus|wheel|touch)/.test(t)){const n=this.nodeName||(this===window?'window':(this===document?'document':String(this)));
 let d=n; if(this.id)d+='#'+this.id; if(this.className&&typeof this.className==='string')d+='.'+this.className.split(' ')[0]; window.__reg.push(t+' @ '+d+(o&&o.capture?' (capture)':''))}}catch(e){} return _a.call(this,t,f,o)};
"""
with sync_playwright() as p:
    b=p.chromium.launch(args=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--use-angle=swiftshader","--enable-unsafe-swiftshader"])
    pg=b.new_page(viewport={'width':900,'height':675}); pg.add_init_script(HOOK)
    pg.goto('http://localhost:8765/bridge_test.html'); pg.wait_for_timeout(8000)
    for r in sorted(set(pg.evaluate("window.__reg"))): print(r)
    print('canvases:',pg.evaluate("[...document.querySelector('ruffle-player').shadowRoot.querySelectorAll('canvas')].map(c=>c.width+'x'+c.height+' '+c.className+' '+JSON.stringify(c.getBoundingClientRect()))"))
    b.close()
