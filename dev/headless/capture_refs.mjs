// captura miniaturas (grab 150x112) de cada tela conhecida -> refs.json (+ png de conferência)
import {boot,waitScore} from './ex.mjs';
import fs from 'node:fs';
const {b,page,shot,tap,key}=await boot();
const refs={};
async function cap(name,n=3){
  const arr=[];
  for(let i=0;i<n;i++){arr.push(await page.evaluate(()=>Array.from(__bomb.grab())));await page.waitForTimeout(700)}
  refs[name]=arr; await shot('r_'+name);
}
// preloader pode estar ativo: espera o título
await page.waitForTimeout(5000);
await cap('title');
await tap(505,193,1200); await cap('highscores'); await tap(487,414,1200);
await tap(505,251,1200); await cap('controls');
await tap(405,425,1200); await cap('powerups'); await tap(193,425,1200); await tap(193,425,1200);
await tap(505,135,1500); await cap('settings');
await tap(300,331,900); await cap('dropdown'); await tap(300,331,900); await shot('r_dropdown_closed?');
await cap('settings2');
await tap(405,425,1500); await cap('charselect');
await key('Space',3500); await cap('game');
await tap(60,416,1200); await cap('pause');
fs.writeFileSync('refs.json',JSON.stringify(refs));
await b.close();
