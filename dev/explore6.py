from playwright.sync_api import sync_playwright
from PIL import Image, ImageChops
def clickg(pg,gx,gy):
    pg.mouse.move(150+gx,112+gy); pg.wait_for_timeout(150); pg.mouse.down(); pg.wait_for_timeout(80); pg.mouse.up()
def hold(pg,code,ms):
    pg.keyboard.down(code); pg.wait_for_timeout(ms); pg.keyboard.up(code)
with sync_playwright() as p:
    b=p.chromium.launch(args=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required"])
    pg=b.new_page(viewport={'width':900,'height':675})
    pg.goto('http://localhost:8765/index.html'); pg.wait_for_timeout(9000); pg.mouse.click(853,22); pg.wait_for_timeout(400)
    clickg(pg,505,135); pg.wait_for_timeout(2000); clickg(pg,405,425); pg.wait_for_timeout(5000)
    pg.keyboard.press('Space'); pg.wait_for_timeout(7000)        # começa a partida (1 jogador, personagem azul)
    pg.screenshot(path='ex_f0.png')
    hold(pg,'KeyD',900); pg.wait_for_timeout(300); pg.screenshot(path='ex_f_wasd.png')
    hold(pg,'KeyS',900); pg.wait_for_timeout(300); pg.screenshot(path='ex_f_wasd2.png')
    b.close()
a=Image.open('ex_f0.png').crop((250,120,750,560)).convert('RGB'); b_=Image.open('ex_f_wasd.png').crop((250,120,750,560)).convert('RGB'); c=Image.open('ex_f_wasd2.png').crop((250,120,750,560)).convert('RGB')
W=Image.new('RGB',(1500,440)); [W.paste(x,(500*i,0)) for i,x in enumerate((a,b_,c))]; W.save('ex_f_cmp.png')
print('diff D:',ImageChops.difference(a,b_).getbbox(),' diff S:',ImageChops.difference(b_,c).getbbox())
