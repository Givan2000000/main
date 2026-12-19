import {launch} from './lib.mjs';
const mode=process.argv[2]||'start';
const {b,page}=await launch();
await page.addInitScript(()=>{
  const mk=()=>({pressed:false,value:0});
  window.__pad={id:'fake',index:0,connected:true,mapping:'standard',buttons:Array.from({length:17},mk),axes:[0,0,0,0]};
  navigator.getGamepads=()=>[window.__pad,null,null,null];
});
const shot=n=>page.screenshot({path:`shots/${n}.png`,clip:{x:160,y:0,width:960,height:720}});
const press=async(i,ms=140)=>{await page.evaluate(i=>{__pad.buttons[i].pressed=true;__pad.buttons[i].value=1},i);await page.waitForTimeout(ms);await page.evaluate(i=>{__pad.buttons[i].pressed=false;__pad.buttons[i].value=0},i);await page.waitForTimeout(500)};
const st=()=>page.evaluate(()=>{const n=__bomb.nav;return n.on?`${n.screen}`:`(off screen=${n.screen} game=${n.game})`});
const hl=()=>page.evaluate(()=>__bomb.nav.el?__bomb.nav.el.style.display:'-');
const waitScr=(s)=>page.waitForFunction(s=>__bomb.nav.on&&__bomb.nav.screen===s,s,{timeout:12000}).then(()=>true,()=>false);
await page.goto('http://localhost:8080/?auto=1');
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove()});
await waitScr('title'); await press(0,200); await waitScr('settings'); await press(0,200);
console.log('1 chegou à escolha:',await waitScr('charselect'),await st(),'| destaque:',await hl());
await page.waitForTimeout(600); await shot('c1_enter');
await press(15); console.log('2 → (direcional)  tela:',await st()); await shot('c2_right');
await press(15); await shot('c3_right2');
if(mode==='start'){
  await press(1,200); console.log('3 B -> BACK       ',await waitScr('settings'),await st());
  await press(0,200); console.log('4 A em OK         ',await waitScr('charselect'));
  await press(9,200); const g=await page.waitForFunction(()=>__bomb.nav.game,{timeout:15000}).then(()=>true,()=>false);
  console.log('5 Start -> partida:',g); await shot('c4_game');
}else{
  await press(0,200); const g=await page.waitForFunction(()=>__bomb.nav.game,{timeout:15000}).then(()=>true,()=>false);
  console.log('3 A (confirma, 1P) -> partida:',g); await shot('c4_game');
}
await b.close();
