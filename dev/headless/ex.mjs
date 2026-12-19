import {launch} from './lib.mjs';
export async function boot(){
  const {b,page}=await launch();
  await page.goto('http://localhost:8080/?auto=1');
  await page.waitForFunction(()=>window.__ready,{timeout:60000});
  await page.evaluate(()=>{document.getElementById('dbg').remove();document.getElementById('toast').style.display='none'});
  await page.waitForFunction(()=>__bomb.nav.screen==='title',{timeout:60000});
  await page.waitForTimeout(700);
  const shot=(n)=>page.screenshot({path:`shots/${n}.png`,clip:{x:160,y:0,width:960,height:720}});
  const tap=async(x,y,w=900)=>{await page.evaluate(([x,y])=>__bomb.tapAt(x,y),[x,y]);await page.waitForTimeout(w)};
  const key=async(c,w=200)=>{await page.evaluate(c=>{__bomb.sendKey('keydown',c);setTimeout(()=>__bomb.sendKey('keyup',c),80)},c);await page.waitForTimeout(w)};
  return {b,page,shot,tap,key};
}
export async function waitScore(page,max=150000){
  const t0=Date.now();
  while(Date.now()-t0<max){
    const ok=await page.evaluate(()=>{const d=__bomb.grab();if(!d)return false;
      const at=(x,y)=>{const i=((y>>2)*150+(x>>2))*4;return [d[i],d[i+1],d[i+2]]};
      return [[150,170],[420,170],[300,255]].every(([x,y])=>{const c=at(x,y);return Math.abs(c[0]-255)<14&&Math.abs(c[1]-255)<14&&Math.abs(c[2]-221)<14})});
    if(ok)return true;
    await page.evaluate(()=>{__bomb.sendKey('keydown','Space');setTimeout(()=>__bomb.sendKey('keyup','Space'),80)});
    await page.waitForTimeout(1500);
  }
  return false;
}
