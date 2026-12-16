from playwright.sync_api import sync_playwright
logs=[]
def clickg(pg,gx,gy):  # coordenadas do jogo (600x450) -> tela (palco em x=150,y=112 no viewport 900x675)
    pg.mouse.move(150+gx,112+gy); pg.wait_for_timeout(120); pg.mouse.down(); pg.wait_for_timeout(80); pg.mouse.up()
with sync_playwright() as p:
    b=p.chromium.launch(args=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required"])
    pg=b.new_page(viewport={'width':900,'height':675})
    pg.on('console',lambda m:logs.append(m.text[:200]) if m.type=='error' else None)
    pg.goto('http://localhost:8765/index.html'); pg.wait_for_timeout(9000)
    pg.mouse.click(853,22); pg.wait_for_timeout(500)       # fecha aviso de aceleração
    clickg(pg,505,250); pg.wait_for_timeout(2500); pg.screenshot(path='ex_a_afterstart.png')
    print('errors',logs[:5]); b.close()
