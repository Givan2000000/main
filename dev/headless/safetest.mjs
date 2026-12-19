// Verifica o modo seguro: inicia com auto=1 (sem/ com ?nav=1) e imprime o painel de diagnóstico + batimento.
import {launch} from './lib.mjs';
const {b,page}=await launch();
for (const q of ['?auto=1&nav=0','?auto=1&nav=0&r=canvas']){
  await page.goto('http://localhost:8080/index.html'+q);
  await page.waitForFunction(()=>window.__ready,null,{timeout:60000});
  await page.waitForTimeout(5000);
  const r=await page.evaluate(()=>({lines:[...document.getElementById('dbg').children].map(e=>e.textContent),
    nav:!!(window.__bomb&&window.__bomb.nav), pd:document.querySelector('ruffle-player')?1:0,
    trail:(JSON.parse(localStorage.getItem('bomb_trail')||'[]')).length}));
  console.log('==',q);console.log(r.lines.join('\n'));console.log('trilha gravada:',r.trail);
}
await b.close();
