import {launch} from './lib.mjs';
const {b,page}=await launch();
await page.addInitScript(()=>{
  const mk=()=>({pressed:false,value:0});
  window.__pad={id:'fake',index:0,connected:true,mapping:'standard',buttons:Array.from({length:17},mk),axes:[0,0,0,0]};
  navigator.getGamepads=()=>[window.__pad,null,null,null];
  window.__reads=0;const d=CanvasRenderingContext2D.prototype.drawImage;
  CanvasRenderingContext2D.prototype.drawImage=function(){window.__reads++;return d.apply(this,arguments)};
});
const press=async(i,ms=140)=>{await page.evaluate(i=>{__pad.buttons[i].pressed=true;__pad.buttons[i].value=1},i);await page.waitForTimeout(ms);await page.evaluate(i=>{__pad.buttons[i].pressed=false;__pad.buttons[i].value=0},i);await page.waitForTimeout(350)};
const key=async(code)=>{await page.keyboard.press(code);await page.waitForTimeout(400)};
const st=()=>page.evaluate(()=>{const n=__bomb.nav,S=__bomb.NAV_SCREENS[n.screen];return n.on?`${n.screen}:${S.btns[n.idx].n}`:`(off screen=${n.screen} game=${n.game})`});
const waitScr=(s)=>page.waitForFunction(s=>__bomb.nav.on&&__bomb.nav.screen===s,s,{timeout:12000}).then(()=>true,()=>false);
await page.goto('http://localhost:8080/?auto=1');
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove();document.getElementById('toast').style.display='none'});
console.log('1 título          ',await waitScr('title'),await st());
await press(0,200); console.log('2 A -> config.    ',await waitScr('settings'),await st());
await press(15); await press(15); // OK -> (direita não há) ; vai para BACK/esq depois
await page.evaluate(()=>{__bomb.nav.idx=5}); await press(0,200); await waitScr('settings');
console.log('3 A em PLAYERS 2  ',await st(),'(deve manter PLAYERS 2)');
await press(1,200); console.log('4 B (gamepad)     ',await waitScr('title'),await st(),'(BACK -> título)');
await press(0,200); console.log('5 A de novo       ',await waitScr('settings'),await st());
await key('ArrowUp'); await key('ArrowLeft'); console.log('6 teclado ↑ ←     ',await st(),'(OK ↑ = EASY? ← = ?)');
await key('Escape'); await page.waitForTimeout(800); await key('Backspace');
await page.evaluate(()=>{__bomb.nav.idx=19}); await press(0,200);                       // OK
await page.waitForTimeout(2500); console.log('7 A em OK -> personagem:',await st());
await page.evaluate(()=>{__bomb.sendKey('keydown','Space');setTimeout(()=>__bomb.sendKey('keyup','Space'),80)});
const g=await page.waitForFunction(()=>__bomb.nav.game,{timeout:15000}).then(()=>true,()=>false);
const r1=await page.evaluate(()=>__reads); await page.waitForTimeout(6000); const r2=await page.evaluate(()=>__reads);
console.log('8 partida detectada:',g,'| leituras durante a partida:',r2-r1,'(esperado 0)');
await b.close();
