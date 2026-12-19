import {launch} from './lib.mjs';
const N=process.argv[2]||'4';
const {b,page}=await launch();
page.on('console',m=>{const t=m.text();if(/error|exception|Error/.test(t)&&!/favicon/.test(t))console.log('CONSOLE',t.slice(0,150))});
await page.goto('http://localhost:8080/?auto=1&players='+N);
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove();document.getElementById('toast').style.display='none'});
await page.waitForFunction(()=>__bomb.nav.screen==='title',{timeout:60000}); await page.waitForTimeout(700);
const shot=n=>page.screenshot({path:`shots/${n}.png`,clip:{x:160,y:0,width:960,height:720}});
const tap=async(x,y,w=1100)=>{await page.evaluate(([x,y])=>__bomb.tapAt(x,y),[x,y]);await page.waitForTimeout(w)};
const key=async(c,hold=90,w=140)=>{await page.evaluate(([c,h])=>{__bomb.sendKey('keydown',c);setTimeout(()=>__bomb.sendKey('keyup',c),h)},[c,hold]);await page.waitForTimeout(w)};
await tap(505,135,1800);          // START GAME
await tap(277,219,1200);          // PLAYERS 2
await tap(405,425,2200);          // OK -> escolha
await shot('p4_char');
await key('Space',90,400); await key('Enter',90,400);   // P1 (Espaço) e P2 (Enter) confirmam
await page.waitForFunction(()=>__bomb.nav.game,{timeout:25000}).then(()=>console.log('partida iniciada'),()=>console.log('partida NÃO iniciou'));
await page.waitForTimeout(2500); await shot('p4_start');
await page.waitForTimeout(500); await shot('p4_before');
// teclas SEGURADAS por 1,6 s (o headless roda a partida a ~5 fps): P1 (controle) D=direita, P3 I=cima, P4 T=cima
await page.evaluate(()=>{['KeyD','KeyI','KeyT'].forEach(c=>__bomb.sendKey('keydown',c));setTimeout(()=>['KeyD','KeyI','KeyT'].forEach(c=>__bomb.sendKey('keyup',c)),1600)});
await page.waitForTimeout(2200);
await page.waitForTimeout(600); await shot('p4_after');
await b.close();
