import {launch} from './lib.mjs';
const {b,page}=await launch();
page.on('pageerror',e=>console.log('PAGEERR',e.message));
await page.addInitScript(()=>{
  const mk=()=>({pressed:false,value:0});
  const P=i=>({id:'fake'+i,index:i,connected:true,mapping:'standard',buttons:Array.from({length:17},mk),axes:[0,0,0,0]});
  window.__p=[P(0),P(1),P(2),P(3)];
  navigator.getGamepads=()=>[__p[0],__p[1],__p[2],__p[3]];
});
const shot=n=>page.screenshot({path:`shots/${n}.png`,clip:{x:160,y:0,width:960,height:720}});
const press=async(p,i,ms=170)=>{await page.evaluate(([p,i])=>{__p[p].buttons[i].pressed=true;__p[p].buttons[i].value=1},[p,i]);await page.waitForTimeout(ms);await page.evaluate(([p,i])=>{__p[p].buttons[i].pressed=false;__p[p].buttons[i].value=0},[p,i]);await page.waitForTimeout(450)};
const waitScr=(s)=>page.waitForFunction(s=>__bomb.nav.on&&__bomb.nav.screen===s,s,{timeout:20000}).then(()=>true,()=>false);
await page.goto('http://localhost:8080/?auto=1');
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove()});
console.log('esquema:',await page.evaluate(()=>__bomb.scheme),'| controles:',await page.evaluate(()=>navigator.getGamepads().length));
await waitScr('title'); await press(0,0,200); console.log('configurações:',await waitScr('settings'));
await page.evaluate(()=>{__bomb.nav.idx=21}); await page.waitForTimeout(300);
await press(0,0,200); await page.waitForTimeout(900); await shot('u4_settings');
console.log('após A em PLAYERS 4: foco =',await page.evaluate(()=>{const n=__bomb.nav,S=__bomb.NAV_SCREENS[n.screen];return n.on?S.btns[n.idx].n:'(off)'}));
await page.evaluate(()=>{__bomb.nav.idx=19}); await press(0,0,200);       // OK
console.log('escolha de personagem:',await waitScr('charselect')); await page.waitForTimeout(700); await shot('u4_char');
await press(0,0,200); await press(1,0,200);                                // J1 (Espaço) e J2 (Enter) confirmam
const g=await page.waitForFunction(()=>__bomb.nav.game,{timeout:25000}).then(()=>true,()=>false);
console.log('partida (4 humanos) iniciada:',g); await page.waitForTimeout(2500); await shot('u4_before');
// segura: J1 direita, J3 cima, J4 cima; J3 e J4 soltam bomba (A)
await page.evaluate(()=>{__p[0].buttons[15].pressed=true;__p[2].buttons[12].pressed=true;__p[3].buttons[12].pressed=true;__p[2].buttons[0].pressed=true;__p[3].buttons[0].pressed=true});
await page.waitForTimeout(1700);
await page.evaluate(()=>{[[0,15],[2,12],[3,12],[2,0],[3,0]].forEach(([p,i])=>__p[p].buttons[i].pressed=false)});
await page.waitForTimeout(1500); await shot('u4_after');
await b.close();
