import {launch} from './lib.mjs';
const {b,page}=await launch();
await page.addInitScript(()=>{
  const mk=()=>({pressed:false,value:0});
  window.__pad={id:'fake',index:0,connected:true,mapping:'standard',buttons:Array.from({length:17},mk),axes:[0,0,0,0]};
  navigator.getGamepads=()=>[window.__pad,null,null,null];
});
const shot=n=>page.screenshot({path:`shots/${n}.png`,clip:{x:160,y:0,width:960,height:720}});
const press=async(i,ms=140)=>{await page.evaluate(i=>{__pad.buttons[i].pressed=true;__pad.buttons[i].value=1},i);await page.waitForTimeout(ms);await page.evaluate(i=>{__pad.buttons[i].pressed=false;__pad.buttons[i].value=0},i);await page.waitForTimeout(450)};
const D={up:12,down:13,left:14,right:15,A:0,B:1};
const st=()=>page.evaluate(()=>{const n=__bomb.nav,S=__bomb.NAV_SCREENS[n.screen];return n.on?`${n.screen}:${S.btns[n.idx].n}`:`(off screen=${n.screen})`});
const waitScr=(s)=>page.waitForFunction(s=>__bomb.nav.on&&__bomb.nav.screen===s,s,{timeout:15000}).then(()=>true,()=>false);
await page.goto('http://localhost:8080/?auto=1');
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove();document.getElementById('toast').style.display='none'});
await waitScr('title');
// --- HIGH SCORES
await press(D.down); await press(D.A,200);
console.log('HIGH SCORES  entra:',await waitScr('highscores'),await st());
await press(D.up); console.log('  ↑ de BACK ->',await st());
await press(D.left); await press(D.left); console.log('  ← ← ->',await st());
await press(D.A,200); await page.waitForTimeout(900); await shot('x_hs_tab'); console.log('  A numa aba ->',await waitScr('highscores'),await st());
await press(D.B,200); console.log('  B -> título:',await waitScr('title'),await st());
// --- HOW TO PLAY -> CONTROLS -> POWER-UPS
await press(D.down); await press(D.down); await press(D.A,200);
console.log('CONTROLS     entra:',await waitScr('controls'),await st()); await shot('x_ctl');
await press(D.up); console.log('  ↑ ->',await st()); await press(D.up); console.log('  ↑ ->',await st());
await press(D.down);await press(D.down); await press(D.right); console.log('  ↓↓→ ->',await st());
await press(D.A,200); console.log('  A em POWER-UPS:',await waitScr('powerups'),await st()); await shot('x_pw');
await press(D.B,200); console.log('  B -> controles:',await waitScr('controls'),await st());
await press(D.B,200); console.log('  B -> título   :',await waitScr('title'),await st());
// --- voltar ao menu a partir da partida: segurar Start
await page.evaluate(()=>{__bomb.nav.idx=0}); await press(D.A,200); await waitScr('settings'); await press(D.A,200); await waitScr('charselect');
await press(D.A,200); await page.waitForFunction(()=>__bomb.nav.game,{timeout:15000}); await page.waitForTimeout(1500);
console.log('PARTIDA rodando; segurando Start 1,8 s…');
const reload=page.waitForEvent('load',{timeout:8000}).then(()=>true,()=>false);
await page.evaluate(()=>{__pad.buttons[9].pressed=true}); await page.waitForTimeout(1900); await page.evaluate(()=>{__pad.buttons[9].pressed=false});
console.log('  recarregou (voltou ao menu):',await reload);
await page.waitForFunction(()=>window.__ready,{timeout:60000}).catch(()=>{}); await waitScr('title').then(v=>console.log('  título reconhecido de novo:',v));
// --- um toque rápido em Start NÃO deve recarregar
await press(D.A,200); await waitScr('settings'); await press(D.A,200); await waitScr('charselect'); await press(D.A,200);
await page.waitForFunction(()=>__bomb.nav.game,{timeout:15000}); await page.waitForTimeout(1200);
let reloaded=false; page.on('load',()=>reloaded=true);
await press(9,200); await page.waitForTimeout(2500); console.log('Start curto só pausa (sem recarregar):',!reloaded); await shot('x_pause');
// --- amarelo x2 (teclado real 405 não existe no Chromium: dispara evento sintético confiável não é possível; testa só via CDP)
await b.close();
