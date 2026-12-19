import {launch} from './lib.mjs';
import fs from 'node:fs';
const {b,page}=await launch();
await page.goto('http://localhost:8080/?auto=1');
await page.waitForFunction(()=>window.__ready,{timeout:60000});
await page.evaluate(()=>{document.getElementById('dbg').remove();document.getElementById('toast').style.display='none'});
await page.waitForFunction(()=>__bomb.nav.screen==='title',{timeout:60000}); await page.waitForTimeout(700);
const tap=async(x,y,w=1000)=>{await page.evaluate(([x,y])=>__bomb.tapAt(x,y),[x,y]);await page.waitForTimeout(w)};
const grab=()=>page.evaluate(()=>Array.from(__bomb.grab()));
const out={set:[],drop:[]};
await tap(505,135,1800);
out.set.push(await grab()); await page.waitForTimeout(500); out.set.push(await grab());
await tap(277,219); out.set.push(await grab());           // 2P
await tap(343,219); out.set.push(await grab());           // 3P
await tap(276,293); out.set.push(await grab());           // levels 10
await tap(409,219); out.set.push(await grab());           // 4P
await tap(209,219); out.set.push(await grab());           // 1P
await tap(309,332,1200); out.drop.push(await grab()); await page.waitForTimeout(600); out.drop.push(await grab());
await tap(309,332,1000);                                  // fecha
await tap(343,219); await tap(309,332,1200); out.drop.push(await grab());   // lista aberta com 3P
fs.writeFileSync('cap4.json',JSON.stringify(out));
await b.close();
