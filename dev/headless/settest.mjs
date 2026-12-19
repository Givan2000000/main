import {launch} from './lib.mjs';
const {b,page}=await launch();
await page.addInitScript(()=>{
  const mk=()=>({pressed:false,value:0});
  window.__pad={id:'fake',index:0,connected:true,mapping:'standard',buttons:Array.from({length:17},mk),axes:[0,0,0,0]};
  navigator.getGamepads=()=>[window.__pad,null,null,null];
});
const shot=n=>page.screenshot({path:`shots/${n}.png`,clip:{x:160,y:0,width:960,height:720}});
const press=async(i,ms=140)=>{await page.evaluate(i=>{__pad.buttons[i].pressed=true;__pad.buttons[i].value=1},i);await page.waitForTimeout(ms);await page.evaluate(i=>{__pad.buttons[i].pressed=false;__pad.buttons[i].value=0},i);await page.waitForTimeout(350)};
const D={up:12,down:13,left:14,right:15,A:0,B:1};
const st=()=>page.evaluate(()=>{const n=__bomb.nav,S=__bomb.NAV_SCREENS[n.screen];return n.on?`${n.screen}:${S.btns[n.idx].n}`:`(off screen=${n.screen} game=${n.game})`});
await page.goto('http://localhost:8080/?auto=1');
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove();document.getElementById('toast').style.display='none'});
await page.waitForFunction(()=>__bomb.nav.on,{timeout:30000});
console.log('título        ',await st());
await press(D.A,200); await page.waitForFunction(()=>__bomb.nav.screen==='settings',{timeout:10000}).catch(()=>{});
await page.waitForTimeout(500); console.log('após A        ',await st()); await shot('s1_ok');
const seq=[['left','BACK'],['up','EASY'],['up','THEME'],['up','LEVELS 10'],['right','LEVELS 15'],['right','LEVELS 20'],['right','(fica)'],['up','ENEMIES 0'],['left','ENEMIES 1'],['up','PLAYERS 3'],['up','COLLECT THE COINS'],['left','WEAPONS ONLY'],['left','ARCADE'],['down','PLAYERS 1'],['down','ENEMIES 3'],['down','LEVELS 5'],['down','THEME'],['down','NORMAL'],['down','(fica?)']];
for(const [k,exp] of seq){await press(D[k]); const s=await st(); console.log(k.padEnd(6),'->',s.padEnd(28),'esperado:',exp)}
// seleciona opções reais por A: PLAYERS 2
for(let i=0;i<5;i++){ if((await st()).endsWith('PLAYERS 2'))break; await press(D.up);} 
console.log('foco antes do A:',await st());
// vai até PLAYERS 2 de forma garantida
await page.evaluate(()=>{__bomb.nav.idx=5}); await page.waitForTimeout(300);
await press(D.A,200); await page.waitForTimeout(800); console.log('após A em PLAYERS 2:',await st()); await shot('s2_players2');
await page.evaluate(()=>{__bomb.nav.idx=14});await page.waitForTimeout(300);
await press(D.A,200); await page.waitForTimeout(1200); console.log('após A em THEME (lista aberta):',await st()); await shot('s3_dropdown');
await b.close();
