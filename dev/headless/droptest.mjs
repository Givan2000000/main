import {launch} from './lib.mjs';
const {b,page}=await launch();
await page.addInitScript(()=>{
  const mk=()=>({pressed:false,value:0});
  window.__pad={id:'fake',index:0,connected:true,mapping:'standard',buttons:Array.from({length:17},mk),axes:[0,0,0,0]};
  navigator.getGamepads=()=>[window.__pad,null,null,null];
});
const shot=n=>page.screenshot({path:`shots/${n}.png`,clip:{x:160,y:0,width:960,height:720}});
const press=async(i,ms=140)=>{await page.evaluate(i=>{__pad.buttons[i].pressed=true;__pad.buttons[i].value=1},i);await page.waitForTimeout(ms);await page.evaluate(i=>{__pad.buttons[i].pressed=false;__pad.buttons[i].value=0},i);await page.waitForTimeout(350)};
const st=()=>page.evaluate(()=>{const n=__bomb.nav,S=__bomb.NAV_SCREENS[n.screen];return n.on?`${n.screen}:${S.btns[n.idx].n}`:`(off screen=${n.screen})`});
const sc=()=>page.evaluate(()=>JSON.stringify(Object.fromEntries(Object.entries(__bomb.nav.scores).map(([k,v])=>[k,+v.toFixed(2)]))));
const waitScr=(s)=>page.waitForFunction(s=>__bomb.nav.on&&__bomb.nav.screen===s,s,{timeout:12000}).then(()=>true,()=>false);
await page.goto('http://localhost:8080/?auto=1');
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove();document.getElementById('toast').style.display='none'});
await waitScr('title'); await press(0,200); await waitScr('settings');
await press(13); await press(13); await press(13); // OK->? usa índice direto
await page.evaluate(()=>{__bomb.nav.idx=14}); await page.waitForTimeout(300);
console.log('1 foco em',await st());
await press(0,200); console.log('2 A em THEME     ',await waitScr('dropdown'),await st(),await sc()); await shot('t1_open');
await press(12); await press(12); console.log('3 ↑ ↑            ',await st());
await press(13); console.log('4 ↓              ',await st());
await press(12); console.log('5 ↑ (Winter)     ',await st());
await press(0,200); console.log('6 A (escolhe)    ',await waitScr('settings'),await st(),'(foco deve voltar em THEME)'); await page.waitForTimeout(600); await shot('t2_winter');
await press(0,200); await waitScr('dropdown'); console.log('7 reabriu        ',await st());
await press(1,200); console.log('8 B (fecha)      ',await waitScr('settings'),await st()); await shot('t3_closed');
await press(0,200); await waitScr('dropdown');
await page.keyboard.press('ArrowUp'); await page.waitForTimeout(300); await page.keyboard.press('Enter'); console.log('9 teclado ↑+OK  ',await waitScr('settings'),await st());
await b.close();
