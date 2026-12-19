import {launch} from './lib.mjs';
const mode=process.argv[2]||'idle', tag=process.argv[3]||'A';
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
await page.evaluate(()=>{document.getElementById('dbg').remove();document.getElementById('toast').style.display='none'});
await waitScr('title'); await press(0,0,200); await waitScr('settings');
await page.evaluate(()=>{__bomb.nav.idx=21}); await page.waitForTimeout(300); await press(0,0,200); await waitScr('settings'); await page.waitForTimeout(400);
await page.evaluate(()=>{__bomb.nav.idx=19}); await page.waitForTimeout(300); await press(0,0,200); await waitScr('charselect'); await page.waitForTimeout(600);
await press(0,0,200); await press(1,0,200);
await page.waitForFunction(()=>__bomb.nav.game,{timeout:30000}).catch(async()=>{await shot('end_fail');console.log('estado:',await page.evaluate(()=>JSON.stringify({scr:__bomb.nav.screen,on:__bomb.nav.on,game:__bomb.nav.game,gs:__bomb.nav.gscore})));process.exit(2)});
const t0=Date.now(); console.log('partida iniciada (',mode,')');
let i=0;
while(Date.now()-t0<(mode==='idle'?215000:230000)){
  if(mode==='die'){ for(let p=0;p<4;p++){ await page.evaluate(p=>{__p[p].buttons[0].pressed=true},p); } await page.waitForTimeout(250); for(let p=0;p<4;p++){ await page.evaluate(p=>{__p[p].buttons[0].pressed=false},p); } }
  await page.waitForTimeout(mode==='idle'?14000:7000);
  const s=String(i).padStart(2,'0'); await shot(`end${tag}_${s}`);
  console.log(i,Math.round((Date.now()-t0)/1000)+'s'); i++;
}
await b.close();
