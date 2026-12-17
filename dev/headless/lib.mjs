import {chromium} from 'playwright-core';
import sparticuz from '@sparticuz/chromium';
export async function launch(){
  const exe=await sparticuz.executablePath();
  const b=await chromium.launch({executablePath:exe,headless:true,args:[...sparticuz.args.filter(a=>!a.startsWith('--headless')),'--autoplay-policy=no-user-gesture-required']});
  const ctx=await b.newContext({viewport:{width:1280,height:720}});
  const page=await ctx.newPage();
  page.on('pageerror',e=>console.log('PAGEERR',e.message));
  return {b,page};
}
