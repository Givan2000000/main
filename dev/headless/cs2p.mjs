import {launch} from './lib.mjs';
const {b,page}=await launch();
await page.addInitScript(()=>{
  const mk=()=>({pressed:false,value:0});
  const P=i=>({id:'fake'+i,index:i,connected:true,mapping:'standard',buttons:Array.from({length:17},mk),axes:[0,0,0,0]});
  window.__p=[P(0),P(1)];
  navigator.getGamepads=()=>[__p[0],__p[1],null,null];
});
const shot=n=>page.screenshot({path:`shots/${n}.png`,clip:{x:160,y:0,width:960,height:720}});
const press=async(p,i,ms=160)=>{await page.evaluate(([p,i])=>{__p[p].buttons[i].pressed=true;__p[p].buttons[i].value=1},[p,i]);await page.waitForTimeout(ms);await page.evaluate(([p,i])=>{__p[p].buttons[i].pressed=false;__p[p].buttons[i].value=0},[p,i]);await page.waitForTimeout(450)};
const waitScr=(s)=>page.waitForFunction(s=>__bomb.nav.on&&__bomb.nav.screen===s,s,{timeout:12000}).then(()=>true,()=>false);
await page.goto('http://localhost:8080/?auto=1');
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove();document.getElementById('toast').style.display='none'});
console.log('esquema:',await page.evaluate(()=>__bomb.scheme));
await waitScr('title'); await press(0,0,200); await waitScr('settings');
await page.evaluate(()=>{__bomb.nav.idx=5}); await press(0,0,200);       // PLAYERS 2
await page.waitForTimeout(500);
await page.evaluate(()=>{__bomb.nav.idx=19}); await press(0,0,200);       // OK
console.log('escolha 2P:',await waitScr('charselect'));
await page.waitForTimeout(600);
await press(0,15); await press(1,15); await press(1,15);                   // P1 → ; P2 → →
await shot('c2p_sel');
await press(1,1,200); console.log('B do pad 2 -> BACK:',await waitScr('settings'));
await page.evaluate(()=>{__bomb.nav.idx=19}); await press(1,0,200); await waitScr('charselect');
await press(1,9,200); const g=await page.waitForFunction(()=>__bomb.nav.game,{timeout:15000}).then(()=>true,()=>false);
console.log('Start do pad 2 -> partida:',g); await shot('c2p_game');
await b.close();
