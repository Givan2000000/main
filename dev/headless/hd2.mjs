import {chromium} from 'playwright-core';
import sparticuz from '@sparticuz/chromium';
const hd=process.argv[2]||'3';
const exe=await sparticuz.executablePath();
const b=await chromium.launch({executablePath:exe,headless:true,args:[...sparticuz.args.filter(a=>!a.startsWith('--headless')),'--autoplay-policy=no-user-gesture-required']});
const page=await (await b.newContext({viewport:{width:1920,height:1080}})).newPage();
page.on('pageerror',e=>console.log('PAGEERR',e.message));
await page.goto('http://localhost:8080/?auto=1&hd='+hd);
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove();document.getElementById('toast').style.display='none'});
await page.waitForFunction(()=>__bomb.nav.screen==='title',{timeout:60000}); await page.waitForTimeout(1200);
const tap=async(x,y,w=1200)=>{await page.evaluate(([x,y])=>__bomb.tapAt(x,y),[x,y]);await page.waitForTimeout(w)};
await tap(505,135,1800); await tap(309,332,1000); await tap(290,243,1000);   // THEME -> Winter
await tap(405,425,1800);
await page.evaluate(()=>{__bomb.sendKey('keydown','Space');setTimeout(()=>__bomb.sendKey('keyup','Space'),80)});
await page.waitForFunction(()=>__bomb.nav.game,{timeout:40000}); await page.waitForTimeout(4000);
await page.evaluate(()=>{if(__bomb.nav.el)__bomb.nav.el.style.display='none'});
await page.screenshot({path:`shots/hd_game_${hd}.png`});
await b.close();
