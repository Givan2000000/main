from playwright.sync_api import sync_playwright
import sys
url=sys.argv[1]; out=sys.argv[2]; wait=int(sys.argv[3]) if len(sys.argv)>3 else 6000
logs=[]
with sync_playwright() as p:
    b=p.chromium.launch(args=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required"])
    pg=b.new_page(viewport={'width':900,'height':675})
    pg.on('console',lambda m:logs.append(m.type+': '+m.text[:300]))
    pg.on('pageerror',lambda e:logs.append('PAGEERR '+str(e)[:300]))
    pg.goto(url); pg.wait_for_timeout(wait); pg.screenshot(path=out)
    for l in logs[:25]: print(l)
    b.close()
