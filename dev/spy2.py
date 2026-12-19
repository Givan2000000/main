from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(args=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--use-angle=swiftshader","--enable-unsafe-swiftshader"])
    pg=b.new_page(viewport={'width':900,'height':675})
    pg.goto('http://localhost:8765/bridge_test.html'); pg.wait_for_timeout(8000)
    pg.evaluate("""()=>{window.LOG=[];const c=cv();for(const t of ['pointermove','pointerdown','pointerup','pointerenter']){c.addEventListener(t,e=>LOG.push([t,e.isTrusted,Math.round(e.offsetX),Math.round(e.offsetY),e.clientX|0,e.clientY|0,e.pointerType,e.button,e.buttons,e.pointerId,e.isPrimary,e.width,e.height].join(',')),true)}}""")
    # evento real
    pg.mouse.move(655,247); pg.wait_for_timeout(200); pg.mouse.move(656,247); pg.wait_for_timeout(100); pg.mouse.down(); pg.wait_for_timeout(100); pg.mouse.up(); pg.wait_for_timeout(1500)
    real=pg.evaluate("LOG.slice()"); pg.evaluate("LOG.length=0")
    pg.reload(); pg.wait_for_timeout(8000)
    pg.evaluate("""()=>{window.LOG=[];const c=cv();for(const t of ['pointermove','pointerdown','pointerup','pointerenter']){c.addEventListener(t,e=>LOG.push([t,e.isTrusted,Math.round(e.offsetX),Math.round(e.offsetY),e.clientX|0,e.clientY|0,e.pointerType,e.button,e.buttons,e.pointerId,e.isPrimary,e.width,e.height].join(',')),true)}}""")
    pg.evaluate("mouse('move',505,135)"); pg.wait_for_timeout(200); pg.evaluate("mouse('move',506,135)"); pg.wait_for_timeout(100); pg.evaluate("mouse('down',505,135)"); pg.wait_for_timeout(100); pg.evaluate("mouse('up',505,135)")
    synth=pg.evaluate("LOG.slice()")
    print('REAL ');[print('  ',r) for r in real]
    print('SYNTH');[print('  ',r) for r in synth]
    b.close()
