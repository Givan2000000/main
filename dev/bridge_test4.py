from playwright.sync_api import sync_playwright
from PIL import Image, ImageChops
import io
with sync_playwright() as p:
    b=p.chromium.launch(args=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required"])
    pg=b.new_page(viewport={'width':1280,'height':720}); errs=[]
    pg.on('pageerror',lambda e:errs.append(str(e)[:200]))
    pg.goto('http://localhost:8765/bridge_test.html'); pg.wait_for_timeout(8000)
    pg.evaluate("fixCap()"); pg.screenshot(path='br4_0.png')
    print('rect',pg.evaluate("(()=>{const r=rect();return [r.R.width,r.R.height,r.s,r.ox,r.oy]})()"))
    def click(gx,gy):
        pg.evaluate(f"mouse('move',{gx},{gy})"); pg.wait_for_timeout(250); pg.evaluate(f"mouse('move',{gx+1},{gy})"); pg.wait_for_timeout(150)
        pg.evaluate(f"mouse('down',{gx},{gy})"); pg.wait_for_timeout(120); pg.evaluate(f"mouse('up',{gx},{gy})"); pg.wait_for_timeout(2500)
    click(505,135); pg.screenshot(path='br4_1.png')       # START GAME -> configurações
    click(405,425); pg.wait_for_timeout(3000); pg.screenshot(path='br4_2.png')   # OK -> escolha de personagem
    pg.evaluate("key('keydown','ArrowRight','ArrowRight',39)"); pg.wait_for_timeout(120); pg.evaluate("key('keyup','ArrowRight','ArrowRight',39)"); pg.wait_for_timeout(800); pg.screenshot(path='br4_3.png')
    print('errors',errs); b.close()
