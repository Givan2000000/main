from playwright.sync_api import sync_playwright
from PIL import Image, ImageChops
import io
with sync_playwright() as p:
    b=p.chromium.launch(args=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required"])
    pg=b.new_page(viewport={'width':900,'height':675}); errs=[]
    pg.on('pageerror',lambda e:errs.append(str(e)[:200])); pg.on('console',lambda m:errs.append(m.text[:160]) if m.type=='error' else None)
    pg.goto('http://localhost:8765/bridge_test.html'); pg.wait_for_timeout(8000)
    pg.evaluate("fixCap()")
    a=Image.open(io.BytesIO(pg.screenshot())).convert('RGB')
    pg.evaluate("mouse('move',505,135)"); pg.wait_for_timeout(300); pg.evaluate("mouse('move',506,135)"); pg.wait_for_timeout(200)
    pg.evaluate("mouse('down',505,135)"); pg.wait_for_timeout(120); pg.evaluate("mouse('up',505,135)"); pg.wait_for_timeout(2500)
    c=Image.open(io.BytesIO(pg.screenshot())).convert('RGB'); c.save('br_after.png')
    d=ImageChops.difference(a,c).convert('L'); h=d.histogram(); print('diff mean=%.1f'%(sum(i*v for i,v in enumerate(h))/sum(h)),'errors',errs)
    b.close()
