from playwright.sync_api import sync_playwright
from PIL import Image, ImageChops
import io
def run(target,enter):
    with sync_playwright() as p:
        b=p.chromium.launch(args=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required"])
        pg=b.new_page(viewport={'width':900,'height':675})
        pg.goto('http://localhost:8765/bridge_test.html'); pg.wait_for_timeout(8000)
        pg.evaluate(f"window.TG='{target}';window.ENTER={'true' if enter else 'false'}")
        a=Image.open(io.BytesIO(pg.screenshot())).convert('RGB')
        for gx,gy in [(505,135)]:
            pg.evaluate(f"mouse('move',{gx},{gy})"); pg.wait_for_timeout(300); pg.evaluate(f"mouse('move',{gx+1},{gy})"); pg.wait_for_timeout(200)
            pg.evaluate(f"mouse('down',{gx},{gy})"); pg.wait_for_timeout(120); pg.evaluate(f"mouse('up',{gx},{gy})")
        pg.wait_for_timeout(2500)
        c=Image.open(io.BytesIO(pg.screenshot())).convert('RGB')
        # a tela de config tem muito mais azul claro uniforme no meio; usa diferença média
        d=ImageChops.difference(a,c).convert('L'); import statistics
        print(target,'enter' if enter else 'no-enter','diff mean=%.1f'%(sum(d.getdata())/len(d.getdata())))
        if target=='canvas' and enter: c.save('br_ok.png')
        b.close()
for t in ['canvas','host','container']:
    for e in (True,False): run(t,e)
