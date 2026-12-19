import {launch} from './lib.mjs';
const {b,page}=await launch();
await page.addInitScript(()=>{
  const mk=()=>({pressed:false,value:0});
  window.__pad={id:'fake',index:0,connected:true,mapping:'standard',buttons:Array.from({length:17},mk),axes:[0,0,0,0]};
  navigator.getGamepads=()=>[window.__pad,null,null,null];
});
const shot=n=>page.screenshot({path:`shots/${n}.png`,clip:{x:160,y:0,width:960,height:720}});
const press=async(i,ms=160)=>{await page.evaluate(i=>{__pad.buttons[i].pressed=true;__pad.buttons[i].value=1},i);await page.waitForTimeout(ms);await page.evaluate(i=>{__pad.buttons[i].pressed=false;__pad.buttons[i].value=0},i);await page.waitForTimeout(500)};
const st=()=>page.evaluate(()=>({on:__bomb.nav.on,idx:__bomb.nav.idx,score:+__bomb.nav.score.toFixed(2),cur:__bomb.cur.active,disp:__bomb.nav.el?__bomb.nav.el.style.display:'-'}));
await page.goto('http://localhost:8080/?auto=1');
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove();document.getElementById('toast').style.display='none'});
await page.waitForFunction(()=>__bomb.nav.on,{timeout:30000}).then(()=>console.log('1. título reconhecido:',JSON.stringify({})),()=>console.log('1. FALHOU: título não reconhecido'));
console.log('   estado',JSON.stringify(await st()));
await shot('n1_inicial');
await press(13); console.log('2. ↓ ->',JSON.stringify(await st())); await shot('n2_down');
await press(13); console.log('3. ↓ ->',JSON.stringify(await st()));
await press(12); await press(12); await press(12); console.log('4. ↑↑↑ (volta ao 2 por wrap) ->',JSON.stringify(await st()));
await press(13); // idx 0? calcula: estava 2, ↑↑↑ => 2-3=-1 => 2 ; ↓ => 0
console.log('5. ↓ ->',JSON.stringify(await st()));
await press(13); await press(13); // idx 2 = HOW TO PLAY
await press(0,200); await page.waitForTimeout(1200);
console.log('6. A em HOW TO PLAY ->',JSON.stringify(await st())); await shot('n6_controls');
await page.evaluate(()=>__bomb.tapAt(193,425)); await page.waitForTimeout(2500);
console.log('7. voltou ao título? ->',JSON.stringify(await st())); await shot('n7_back');
// cursor virtual ainda funciona: analógico direito
await page.evaluate(()=>{__pad.axes[2]=1}); await page.waitForTimeout(500); await page.evaluate(()=>{__pad.axes[2]=0});
console.log('8. cursor (analógico dir.) ->',JSON.stringify(await st())); await shot('n8_cursor');
await press(13); console.log('9. ↓ retoma o foco ->',JSON.stringify(await st()));
// START GAME via A: foca idx 0
for(let i=0;i<4;i++){ const s=await st(); if(s.idx===0)break; await press(12); }
await press(0,200); await page.waitForTimeout(1500);
console.log('10. A em START GAME ->',JSON.stringify(await st())); await shot('n10_settings');
await b.close();
