from playwright.sync_api import sync_playwright
def clickg(pg,gx,gy):
    pg.mouse.move(150+gx,112+gy); pg.wait_for_timeout(150); pg.mouse.down(); pg.wait_for_timeout(80); pg.mouse.up()
with sync_playwright() as p:
    b=p.chromium.launch(args=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required"])
    pg=b.new_page(viewport={'width':900,'height':675})
    pg.goto('http://localhost:8765/index.html'); pg.wait_for_timeout(9000); pg.mouse.click(853,22); pg.wait_for_timeout(400)
    clickg(pg,505,135); pg.wait_for_timeout(2000)
    clickg(pg,405,425); pg.wait_for_timeout(4000); pg.screenshot(path='ex_d1.png')     # OK
    pg.wait_for_timeout(3000); pg.screenshot(path='ex_d2.png')
    pg.keyboard.down('ArrowRight'); pg.wait_for_timeout(700); pg.keyboard.up('ArrowRight')
    pg.keyboard.press('Space'); pg.wait_for_timeout(1500); pg.screenshot(path='ex_d3.png')
    b.close()
