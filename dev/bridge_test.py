from playwright.sync_api import sync_playwright
logs=[]
with sync_playwright() as p:
    b=p.chromium.launch(args=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required"])
    pg=b.new_page(viewport={'width':900,'height':675})
    pg.on('pageerror',lambda e:logs.append(str(e)[:200]))
    pg.goto('http://localhost:8765/bridge_test.html'); pg.wait_for_timeout(9000)
    pg.evaluate("document.querySelector('ruffle-player').shadowRoot.querySelector('#hardware-acceleration-modal')&&(document.querySelector('ruffle-player').shadowRoot.querySelector('#hardware-acceleration-modal').style.display='none')")
    # clique sintético em START GAME (505,135)
    pg.evaluate("mouse('move',505,135)"); pg.wait_for_timeout(200); pg.evaluate("mouse('down',505,135)"); pg.wait_for_timeout(100); pg.evaluate("mouse('up',505,135)")
    pg.wait_for_timeout(2500); pg.screenshot(path='br_1_settings.png')
    pg.evaluate("mouse('move',405,425)"); pg.wait_for_timeout(200); pg.evaluate("mouse('down',405,425)"); pg.wait_for_timeout(100); pg.evaluate("mouse('up',405,425)")
    pg.wait_for_timeout(5000); pg.screenshot(path='br_2_select.png')
    pg.evaluate("key('keydown','ArrowRight','ArrowRight',39)"); pg.wait_for_timeout(120); pg.evaluate("key('keyup','ArrowRight','ArrowRight',39)")
    pg.wait_for_timeout(600); pg.screenshot(path='br_3_right.png')
    print('errors',logs); b.close()
