import {launch} from './lib.mjs';
const {b,page}=await launch();
await page.addInitScript(()=>{
  const mk=()=>({pressed:false,value:0});
  window.__pad={id:'fake',index:0,connected:true,mapping:'standard',buttons:Array.from({length:17},mk),axes:[0,0,0,0]};
  navigator.getGamepads=()=>[window.__pad,null,null,null];
});
const press=async(i,ms=140)=>{await page.evaluate(i=>{__pad.buttons[i].pressed=true;__pad.buttons[i].value=1},i);await page.waitForTimeout(ms);await page.evaluate(i=>{__pad.buttons[i].pressed=false;__pad.buttons[i].value=0},i);await page.waitForTimeout(450)};
const waitScr=(s)=>page.waitForFunction(s=>__bomb.nav.on&&__bomb.nav.screen===s,s,{timeout:15000}).then(()=>true,()=>false);
await page.goto('http://localhost:8080/?auto=1');
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove()});
await waitScr('title'); await press(0,200); await waitScr('settings'); await press(0,200); await waitScr('charselect'); await press(0,200);
await page.waitForFunction(()=>__bomb.nav.game,{timeout:20000}); await page.waitForTimeout(1500);
const fps=await page.evaluate(()=>new Promise(r=>{let n=0;const t0=performance.now();(function f(){n++;if(performance.now()-t0<1000)requestAnimationFrame(f);else r(n)})()}));
console.log('quadros/s na partida (headless):',fps);
await page.evaluate(()=>{window.__marker=1});
await page.evaluate(()=>{__pad.buttons[9].pressed=true});
for(let i=0;i<8;i++){ await page.waitForTimeout(600); const t=await page.evaluate(()=>({m:window.__marker||0,toast:document.getElementById('toast')?document.getElementById('toast').textContent:''})).catch(()=>({m:'recarregando'})); console.log(' t=',(i+1)*0.6+'s',JSON.stringify(t)); if(t.m!==1)break; }
await page.evaluate(()=>{__pad.buttons[9].pressed=false}).catch(()=>{});
await page.waitForFunction(()=>window.__ready,{timeout:60000}).catch(()=>{});
console.log('após recarregar: título reconhecido =',await waitScr('title'),'| marcador perdido (página nova) =',await page.evaluate(()=>!window.__marker));
await b.close();
