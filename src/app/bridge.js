/* Bomb It 2 na TV: inicia o Ruffle com o WebAssembly e o SWF embutidos (sem rede/XHR) e
   traduz controle (Gamepad API) e controle remoto da LG em teclado/mouse para o jogo Flash. */
(function(){
'use strict';
var GW=600,GH=450,PT=(navigator.language||'pt').toLowerCase().indexOf('pt')===0;
var GW_ACTUAL=600, GH_ACTUAL=450;  // dimensoes reais do palco do SWF (atualizadas via metadata)
var log=window.__log||function(){};
var IS_TV=/web0s|webos|netcast/i.test(navigator.userAgent);
var CFG={nav:!IS_TV,q:'medium',fps:IS_TV?30:0,r:'auto'};            // fps: taxa forÃ§ada no Ruffle (0 = a do SWF, 120)                    // padrÃ£o na TV: SEM leitura de pixels (modo seguro); botÃµes coloridos na tela de entrada mudam
try{var _c=JSON.parse(localStorage.getItem('bomb_cfg')||'null');if(_c){if(typeof _c.nav==='boolean')CFG.nav=_c.nav;if(_c.q==='low'||_c.q==='medium')CFG.q=_c.q;if([0,30,60,120].indexOf(_c.fps)>=0)CFG.fps=_c.fps;if(_c.r==='canvas')CFG.r='canvas'}}catch(x){}
function saveCfg(){try{localStorage.setItem('bomb_cfg',JSON.stringify(CFG))}catch(x){}}
var $=function(id){return document.getElementById(id)};

/* ---------------- teclas que o jogo usa ---------------- */
var KEYS={ArrowUp:['ArrowUp',38],ArrowDown:['ArrowDown',40],ArrowLeft:['ArrowLeft',37],ArrowRight:['ArrowRight',39],
  Space:[' ',32],Enter:['Enter',13],KeyW:['w',87],KeyA:['a',65],KeyS:['s',83],KeyD:['d',68],
  KeyI:['i',73],KeyJ:['j',74],KeyK:['k',75],KeyL:['l',76],KeyO:['o',79],KeyT:['t',84],KeyF:['f',70],KeyG:['g',71],KeyH:['h',72],KeyR:['r',82]};   // P3: IJKL+O Â· P4: TFGH+R
var P=null,cv=null,started=false;
var npads=0;
var scheme=null,schemeByUser=false;           // '1P' (setas + EspaÃ§o) ou '2P' (J1: WASD+EspaÃ§o, J2: setas+Enter)

function sendKey(type,code,rep){
  var k=KEYS[code],e=new KeyboardEvent(type,{code:code,key:k[0],keyCode:k[1],which:k[1],bubbles:true,cancelable:true,repeat:!!rep});
  if(e.keyCode!==k[1]){try{Object.defineProperty(e,'keyCode',{get:function(){return k[1]}});Object.defineProperty(e,'which',{get:function(){return k[1]}})}catch(x){}}
  e.__syn=1;window.dispatchEvent(e);
}

/* ---------------- ponteiro (mouse virtual) ---------------- */
function stageRect(){ var R=cv.getBoundingClientRect(),s=Math.min(R.width/GW_ACTUAL,R.height/GH_ACTUAL); return {x:R.left+(R.width-GW_ACTUAL*s)/2,y:R.top+(R.height-GH_ACTUAL*s)/2,s:s};
}
var entered=false,btnDown=false;
function ptr(type,gx,gy){
  if(!cv)return;var r=stageRect(),x=r.x+gx*r.s,y=r.y+gy*r.s;
  var o={clientX:x,clientY:y,screenX:x,screenY:y,bubbles:true,cancelable:true,composed:true,pointerId:1,pointerType:'mouse',isPrimary:true,width:1,height:1,view:window,
    button:(type==='pointerdown'||type==='pointerup')?0:-1,buttons:(type==='pointerdown'||(type==='pointermove'&&btnDown))?1:0,pressure:type==='pointerdown'?.5:0};
  if(!entered){entered=true;var en=new PointerEvent('pointerenter',{clientX:x,clientY:y,pointerId:1,pointerType:'mouse',isPrimary:true,bubbles:false,composed:true});cv.dispatchEvent(en);}
  cv.dispatchEvent(new PointerEvent(type,o));
}
/* clique "inteiro" (mover, apertar, soltar) em coordenadas do jogo */
function tapAt(gx,gy){ptr('pointermove',gx,gy);setTimeout(function(){ptr('pointerdown',gx,gy);setTimeout(function(){ptr('pointerup',gx,gy)},90)},60)}
var PAUSE_BTN=[60,416];                          // botÃ£o PAUSE da partida (sÃ³ existe com mouse no jogo original)
function pause(){tapAt(PAUSE_BTN[0],PAUSE_BTN[1])}

/* ---------------- leitura de pixels do palco (reconhecimento de tela) ---------------- */
var GRW=150,GRH=112,gctx=null;                    // miniatura do palco (1/4 de 600x450)
function patchWebGL(){                            // sem isso o canvas WebGL vem em branco ao ser lido (limpa apÃ³s exibir)
  if(!NAV_ON||/[?&]pd=0/.test(location.search))return;
  var gc=HTMLCanvasElement.prototype.getContext;
  HTMLCanvasElement.prototype.getContext=function(t,o){
    if(typeof t==='string'&&t.indexOf('webgl')===0)o=Object.assign({},o||{},{preserveDrawingBuffer:true});
    return gc.call(this,t,o);
  };
}
function grab(){                                  // devolve RGBA (150x112) do palco, ou null
  if(!cv||!cv.width)return null;
  try{
    if(!gctx){var c=document.createElement('canvas');c.width=GRW;c.height=GRH;gctx=c.getContext('2d',{willReadFrequently:true});gctx.imageSmoothingEnabled=true}
    var R=cv.getBoundingClientRect(),k=cv.width/R.width,s=stageRect();
    gctx.drawImage(cv,(s.x-R.left)*k,(s.y-R.top)*k,GW_ACTUAL*s.s*k,GH_ACTUAL*s.s*k,0,0,GRW,GRH);
    return gctx.getImageData(0,0,GRW,GRH).data;
  }catch(e){return null}
}

/* ---------------- navegaÃ§Ã£o por foco nos MENUS (tÃ­tulo e configuraÃ§Ãµes) ----------------
   Reconhece a tela por amostras de cor (assinatura) e destaca um botÃ£o; direcional move, A/OK confirma, B/Voltar = BACK.
   O cursor virtual e todo o resto continuam funcionando. Desligar: ?nav=0
   LÃª pixels sÃ³ nos menus: ao reconhecer a PARTIDA (3 leituras seguidas) a leitura para de vez
   (o jogo nÃ£o volta aos menus sem recarregar o app). */
var FPS=/[?&]fps=(\d+)/.test(location.search)?+RegExp.$1:CFG.fps;
var NAV_ON=/[?&]nav=1/.test(location.search)?true:/[?&]nav=0/.test(location.search)?false:CFG.nav;
var TITLE_SIG=[[298,230,253,197,0],[386,314,251,197,0],[310,278,189,0,128],[314,374,255,9,106],[254,322,255,240,0],[218,342,255,240,0],[378,266,251,197,0],[254,254,255,240,0],[70,238,255,161,25],[162,406,60,60,60],[78,282,254,162,25],[338,234,251,197,0],[198,206,88,190,29],[238,70,255,208,21],[278,370,255,9,106],[226,22,133,218,254],[274,22,127,216,254],[58,402,44,79,101],[94,406,41,84,102],[386,30,111,211,254],[350,22,117,210,253],[206,394,227,227,227],[354,294,189,0,128],[202,290,254,103,180]];      // [x,y,r,g,b] em coords do palco; tolerÃ¢ncia 36 por canal
var SET_SIG=[[78,330,34,101,255],[70,254,34,101,255],[110,26,223,244,244],[46,294,145,211,255],[46,26,223,244,244],[94,370,34,101,255],[430,38,253,157,95],[38,246,145,211,255],[154,42,145,211,255],[146,214,145,211,255],[146,246,145,211,255],[138,286,145,211,255],[58,366,34,101,255],[122,338,145,211,255],[286,162,34,101,255],[266,182,34,101,255],[314,182,34,101,255],[398,182,34,101,255],[186,182,34,101,255],[210,182,34,101,255],[234,182,34,101,255],[338,182,34,101,255],[362,182,34,101,255],[302,110,145,211,255]];        // pontos fixos (rÃ³tulos/cabeÃ§alho/barra) + espaÃ§o que a lista de temas cobre quando abre
var DROP_SIG=[[386,174,179,233,255],[190,202,145,211,255],[186,166,145,211,255],[382,226,145,211,255],[398,154,170,221,244],[382,202,145,211,255]];      // lista de temas aberta (bordas das faixas; poucos pontos => limiar prÃ³prio 0,65)
var HS_SIG=[[190,410,90,205,254],[206,430,86,202,253],[582,262,86,201,254],[582,146,86,201,254],[582,190,86,201,254],[86,46,115,169,202],[14,98,150,220,253],[62,50,115,169,202],[582,322,85,203,255],[18,390,115,213,254],[238,434,85,204,255],[110,50,115,169,202],[134,46,115,169,202],[158,50,115,169,202],[458,46,115,169,202],[486,46,115,169,202],[514,46,115,169,202],[538,50,115,169,202],[18,274,129,217,254]];        // high scores (borda/cabeÃ§alho/rodapÃ©; a tabela muda por aba)
var CTL_SIG=[[202,74,0,0,0],[214,30,145,211,255],[474,158,224,252,249],[106,182,224,252,249],[214,158,224,252,249],[378,158,224,252,249],[506,246,175,175,175],[190,218,181,181,181],[102,354,224,252,249],[138,266,199,199,199],[486,266,181,181,181]];       // controles
var PW_SIG=[[190,110,51,56,102],[434,350,51,56,102],[226,246,51,56,102],[478,162,51,56,102],[446,222,51,56,102],[166,322,51,56,102],[394,274,58,62,106],[458,426,86,201,254],[162,82,51,56,102],[354,158,255,255,238],[198,162,51,56,102],[346,422,85,204,255],[474,134,51,56,102],[450,110,51,56,102],[242,102,255,255,238],[478,110,51,56,102],[370,102,255,255,238]];        // power-ups
var CS_SIG=[[526,190,28,44,16],[478,194,28,44,16],[358,162,255,163,26],[318,178,253,155,11],[382,154,253,173,53],[162,38,253,157,95],[362,222,81,85,60],[230,162,254,238,95],[182,202,254,238,95],[258,198,254,238,95],[398,78,195,239,254],[98,154,62,187,235],[334,158,255,163,26],[218,82,198,241,254],[434,382,191,239,254],[338,106,195,240,254],[126,38,145,211,255]];        // escolha de personagem (1P e 2P)
var GAME_SIG=[[46,334,31,32,88],[94,414,255,142,68],[62,338,31,32,88],[30,414,255,142,68],[50,418,248,164,96],[70,418,255,255,255],[54,378,31,32,88],[82,282,254,209,146],[62,294,254,209,146],[30,282,254,209,146],[42,294,254,209,146],[98,290,254,209,146],[26,298,254,209,146],[38,310,56,131,241],[74,306,56,131,241],[58,322,56,131,241]];       // painel lateral da partida (igual em todos os temas)
function nb(n,x,y,w,h){return{n:n,x:x,y:y,w:w,h:h}}
var NAV_SCREENS={
  title:{sig:TITLE_SIG,def:0,back:-1,wrap:true,btns:[            // MORE GAMES fica de fora (abre site externo)
    nb('START GAME',506,136,178,42),nb('HIGH SCORES',506,193,178,42),nb('HOW TO PLAY',506,251,178,42)]},
  settings:{sig:SET_SIG,def:19,back:18,wrap:false,btns:[         // def = OK (19), back = BACK (18). THEME abre uma lista que ainda exige o cursor
    nb('ARCADE',92,130,132,136),nb('WEAPONS ONLY',229,130,128,136),nb('COLLECT THE COINS',366,130,128,136),nb('COLOR THE TILES',506,130,128,136),
    nb('PLAYERS 1',209,219,62,30),nb('PLAYERS 2',277,219,62,30),
    nb('ENEMIES 3',210,255,62,30),nb('ENEMIES 2',277,255,62,30),nb('ENEMIES 1',343,255,62,30),nb('ENEMIES 0',409,255,62,30),
    nb('LEVELS 5',209,293,62,30),nb('LEVELS 10',276,293,62,30),nb('LEVELS 15',342,293,62,30),nb('LEVELS 20',408,293,62,30),
    nb('THEME',309,332,262,30),
    nb('EASY',241,372,124,32),nb('NORMAL',369,372,124,32),nb('HARD',497,372,124,32),
    nb('BACK',195,425,128,34),nb('OK',405,425,142,34),
    nb('PLAYERS 3',343,219,62,30),nb('PLAYERS 4',409,219,62,30)]},      // 20 e 21: sÃ³ existem no SWF de 4 jogadores
  dropdown:{sig:DROP_SIG,thr:.65,def:6,back:-1,backXY:[309,332],parent:'settings',parentIdx:14,wrap:false,btns:[   // def = Random (padrÃ£o); B/Voltar fecha clicando no combo
    nb('Theme park',290,128,216,27),nb('Crystal Mine',290,155,216,27),nb('Factory',290,186,216,27),nb('Disco',290,214,216,27),
    nb('Winter',290,243,216,27),nb('Beach',290,272,216,27),nb('Random',290,302,216,27)]},
  highscores:{sig:HS_SIG,def:4,back:4,wrap:false,btns:[            // "3000+GAMES"/AGAME.COM sÃ£o links externos: fora
    nb('ARCADE',108,73,118,28),nb('WEAPONS ONLY',232,73,131,28),nb('COLLECT THE COINS',363,73,131,28),nb('COLOR THE TILES',487,73,117,28),
    nb('BACK',485,415,134,34)]},
  controls:{sig:CTL_SIG,def:2,back:2,wrap:false,btns:[            // remapear teclas (centro) fica para o cursor
    nb('SAVE',301,315,104,26),nb('RESET',301,351,104,26),nb('BACK',193,425,128,34),nb('POWER-UPS',402,425,138,34)]},
  powerups:{sig:PW_SIG,def:0,back:0,wrap:false,btns:[nb('BACK',193,425,128,34)]},
  charselect:{sig:CS_SIG,keys:true,def:0,back:0,start:1,wrap:false,                // modo "teclas": direcional/A seguem como teclas do jogo; sÃ³ B/Voltar=BACK e Start=START
    hint:'â—€ â–¶ escolhe Â· A confirma Â· B volta Â· Start inicia',
    btns:[nb('BACK',194,424,128,34),nb('START',402,424,142,34)]}
};
var nav={last:null,on:false,screen:null,cand:null,hits:0,idx:0,block:0,scores:{},score:0,el:null,game:false,ghits:0,gscore:0,navTimer:0};
function sigScore(d,sig){
  var ok=0;
  for(var i=0;i<sig.length;i++){var q=sig[i],o=((q[1]>>2)*GRW+(q[0]>>2))*4;
    if(Math.abs(d[o]-q[2])<=36&&Math.abs(d[o+1]-q[3])<=36&&Math.abs(d[o+2]-q[4])<=36)ok++}
  return ok/sig.length;
}
function navScan(){
  if(!NAV_ON||!cv||nav.game)return;
  var d=grab();if(!d)return;
  var best=null,bs=0,bo=0,k,sc,S;
  for(k in NAV_SCREENS){S=NAV_SCREENS[k];sc=sigScore(d,S.sig);nav.scores[k]=sc;if(sc>bs)bs=sc;if(sc>=(S.thr||.85)&&sc>bo){bo=sc;best=k}}
  nav.score=nav.scores.title||0;
  if(best===nav.cand)nav.hits=Math.min(3,nav.hits+1);else{nav.cand=best;nav.hits=1}
  if(nav.hits>=2&&nav.screen!==nav.cand){nav.screen=nav.cand;nav.on=!!nav.screen;if(nav.screen&&NAV_SCREENS[nav.screen].hint)toast(NAV_SCREENS[nav.screen].hint,5000);
    if(nav.screen){var L=nav.last,fresh=L&&performance.now()-L.t<4500;
      nav.idx=fresh&&L.screen===nav.screen?L.idx:fresh&&NAV_SCREENS[L.screen]&&NAV_SCREENS[L.screen].parent===nav.screen?NAV_SCREENS[L.screen].parentIdx:NAV_SCREENS[nav.screen].def}}   // mesma tela logo apÃ³s confirmar uma opÃ§Ã£o: mantÃ©m o foco
  if(bs<.5){                                           // nenhum menu: pode ser a partida?
    nav.gscore=sigScore(d,GAME_SIG);
    nav.ghits=nav.gscore>=.85?nav.ghits+1:0;
    if(nav.ghits>=3){nav.game=true;nav.on=false;nav.screen=null;clearInterval(nav.navTimer);log('nav: partida detectada â€” leitura de pixels pausada')}
  }else nav.ghits=0;
}
function navKeys(){var S=NAV_SCREENS[nav.screen];return !!(nav.on&&S&&S.keys)}      // tela controlada por teclas do jogo
function navCapt(){return nav.on&&!navKeys()}                                        // tela em que o foco captura direcional/A
function navStart(now){var S=NAV_SCREENS[nav.screen];if(!S||S.start==null)return;var b=S.btns[S.start];navLeave(now);tapAt(b.x,b.y)}
function navLeave(now){nav.last={screen:nav.screen,idx:nav.idx,t:now};nav.cand=null;nav.hits=0;nav.screen=null;nav.on=false;nav.block=now+900}
function navMove(dx,dy){
  cur.active=0;var S=NAV_SCREENS[nav.screen];if(!S)return;
  var c=S.btns[nav.idx],best=-1,bd=1e9,i,b,ox,oy,pri,per;
  for(i=0;i<S.btns.length;i++){
    if(i===nav.idx)continue;b=S.btns[i];ox=b.x-c.x;oy=b.y-c.y;
    if(dx){pri=ox*dx;per=Math.max(0,Math.abs(oy)-(b.h+c.h)/2);if(per>0)continue}              // horizontal: sÃ³ na mesma linha
    else{pri=oy*dy;per=Math.max(0,Math.abs(ox)-(b.w+c.w)/2)}                                    // vertical: coluna sobreposta ou a mais prÃ³xima
    if(pri<=4)continue;
    var dist=pri+2.5*per+.1*(dx?Math.abs(oy):Math.abs(ox));
    if(dist<bd){bd=dist;best=i}
  }
  if(best>=0)nav.idx=best;
  else if(S.wrap&&dy)nav.idx=dy>0?0:S.btns.length-1;
}
function navActivate(now){var S=NAV_SCREENS[nav.screen];if(!S)return;var b=S.btns[nav.idx];navLeave(now);tapAt(b.x,b.y)}
function navBack(now){var S=NAV_SCREENS[nav.screen],x,y;if(!S)return false;
  if(S.back>=0){x=S.btns[S.back].x;y=S.btns[S.back].y}else if(S.backXY){x=S.backXY[0];y=S.backXY[1]}else return false;
  navLeave(now);tapAt(x,y);return true}
function navDraw(now){
  if(!nav.el){
    var st=document.createElement('style');st.textContent='@keyframes fpulse{0%,100%{box-shadow:0 0 0 3px #0b1636,0 0 18px 6px #ffd60a}50%{box-shadow:0 0 0 3px #0b1636,0 0 6px 2px #ffd60a}}';document.head.appendChild(st);
    nav.el=document.createElement('div');nav.el.style.cssText='position:fixed;left:0;top:0;z-index:85;pointer-events:none;display:none;border:4px solid #ffd60a;border-radius:14px;animation:fpulse 1s ease-in-out infinite';
    document.body.appendChild(nav.el);
  }
  var S=NAV_SCREENS[nav.screen],show=nav.on&&S&&!S.keys&&!cur.active&&now>nav.block&&cv;
  if(!show){nav.el.style.display='none';return}
  var r=stageRect(),b=S.btns[nav.idx],w=(b.w+(b.w>100?0:8))*r.s,h=(b.h+(b.h>100?0:8))*r.s;
  nav.el.style.display='block';nav.el.style.width=w+'px';nav.el.style.height=h+'px';
  nav.el.style.transform='translate('+(r.x+b.x*r.s-w/2)+'px,'+(r.y+b.y*r.s-h/2)+'px)';
}
if(NAV_ON)nav.navTimer=setInterval(function(){if(!document.hidden)navScan()},IS_TV?800:400);

/* ---------------- avisos na tela ---------------- */
var toastT=0;
function toast(t,ms){var e=$('toast');e.textContent=t;e.style.opacity=1;clearTimeout(toastT);toastT=setTimeout(function(){e.style.opacity=0},ms||2600)}
function schemeName(){return scheme==='2P'&&npads>=3?(PT?(npads>=4?'4':'3')+' jogadores: J1 WASD+EspaÃ§o Â· J2 setas+Enter Â· J3 IJKL+O'+(npads>=4?' Â· J4 TFGH+R':''):(npads>=4?'4':'3')+' players: P1 WASD+Space Â· P2 arrows+Enter Â· P3 IJKL+O'+(npads>=4?' Â· P4 TFGH+R':'')):scheme==='2P'?(PT?'2 jogadores: J1 = controle 1 (WASD + EspaÃ§o) Â· J2 = controle 2 (setas + Enter)':'2 players: P1 = pad 1 (WASD + Space) Â· P2 = pad 2 (arrows + Enter)')
  :(PT?'1 jogador: setas + EspaÃ§o':'1 player: arrows + Space')}
var menuArm=0;
function goMenu(){toast(PT?'Voltando ao menuâ€¦':'Back to the menuâ€¦',1500);setTimeout(function(){location.reload()},350)}
function toggleScheme(){scheme=scheme==='1P'?'2P':'1P';schemeByUser=true;toast(schemeName(),3600)}
function helpText(){return PT
  ?'<b>Direcional / analÃ³gico</b> mover Â· <b>A / B / X</b> bomba e confirmar Â· <b>AnalÃ³gico direito</b> (ou segure <b>LB</b> + direcional) move o cursor Â· <b>A</b> clica Â· <b>Start</b> pausa Â· <b>Select / Y</b> alterna 1P/2P Â· <b>Segure Start</b> (1,5 s) volta ao menu'
  :'<b>D-pad / stick</b> move Â· <b>A / B / X</b> bomb &amp; confirm Â· <b>Right stick</b> (or hold <b>LB</b> + D-pad) moves the cursor Â· <b>A</b> clicks Â· <b>Start</b> pause Â· <b>Select / Y</b> toggles 1P/2P Â· <b>Hold Start</b> (1.5 s) back to menu'}

/* ---------------- teclado / controle remoto reais ---------------- */
var remoteEnter=false;
function onRealKey(e){
  if(e.__syn||!e.isTrusted)return;
  var down=e.type==='keydown',kc=e.keyCode;
  if(nav.on&&kc===461){                            // Voltar: botÃ£o BACK da tela; no tÃ­tulo (sem BACK) fica com o sistema (sai do app)
    if(NAV_SCREENS[nav.screen].back<0&&!NAV_SCREENS[nav.screen].backXY)return;
    e.preventDefault();e.stopImmediatePropagation();if(down&&!e.repeat)navBack(performance.now());return;}
  if(navCapt()&&(kc>=37&&kc<=40||kc===13)){           // menus: setas movem o foco, OK confirma
    e.preventDefault();e.stopImmediatePropagation();
    if(down&&!e.repeat){if(kc===13){if(!cur.active)navActivate(performance.now())}else navMove(kc===39?1:kc===37?-1:0,kc===40?1:kc===38?-1:0)}
    return;}
  if(kc===461||e.code==='Escape'){                 // Voltar do controle remoto / Esc = pausar (nÃ£o fecha o app)
    e.preventDefault();e.stopImmediatePropagation();if(down&&!e.repeat)pause();return;}
  if(kc===405){e.preventDefault();if(down&&!e.repeat){var tn=performance.now();if(tn<menuArm)goMenu();else{menuArm=tn+3000;toast(PT?'Amarelo de novo: voltar ao menu':'Yellow again: back to the menu',3000)}}return;}   // botÃ£o amarelo x2
  if(kc===403){e.preventDefault();if(down&&!e.repeat)toggleScheme();return;}   // botÃ£o vermelho
  if(kc===13&&scheme==='1P'){                      // OK do controle remoto = bomba (EspaÃ§o) no modo 1 jogador
    e.preventDefault();e.stopImmediatePropagation();remoteEnter=down;}
}
window.addEventListener('keydown',onRealKey,true);window.addEventListener('keyup',onRealKey,true);
var rp=null;   // mouse mÃ¡gico: sÃ³ um movimento REAL (>3px) esconde o cursor virtual (o navegador tambÃ©m dispara pointermove falsos quando o layout muda)
window.addEventListener('pointermove',function(e){if(!e.isTrusted||e.__syn)return;if(rp&&(Math.abs(e.clientX-rp[0])>3||Math.abs(e.clientY-rp[1])>3))cur.active=0;rp=[e.clientX,e.clientY]},true);

/* ---------------- controle (Gamepad API) ---------------- */
var cur={x:300,y:225,active:0,t:0,visible:false,down:false};
var held={},prevBtn={},lastT=0;
function connected(){var l=navigator.getGamepads?navigator.getGamepads():[],a=[];for(var i=0;i<l.length;i++){var g=l[i];if(g&&g.connected)a.push(g)}return a}
function B(g,i){var b=g.buttons[i];return !!b&&(b.pressed||b.value>.5)}
function dz(v){return Math.abs(v)<.22?0:(v-(v>0?.22:-.22))/.78}

function frame(now){
  requestAnimationFrame(frame);
  var dt=lastT?Math.min(.05,(now-lastT)/1000):0;lastT=now;
  var pads=connected(),want={},curMoved=false,clickNow=false,clickEdge=null;
  if(pads.length!==npads){var was=npads;npads=pads.length;if(scheme==='2P'&&(npads>2||was>2))toast(schemeName(),3600)}
  if(scheme===null||(!schemeByUser&&pads.length>=2&&scheme==='1P')||(!schemeByUser&&pads.length<2&&scheme==='2P')){
    var ns=pads.length>=2?'2P':'1P';if(ns!==scheme){var first=scheme===null;scheme=ns;if(!first||pads.length)toast(schemeName(),3600)}
  }
  for(var n=0;n<pads.length;n++){
    var g=pads[n],id=g.index,pb=prevBtn[id]||(prevBtn[id]={});
    var ax=g.axes[0]||0,ay=g.axes[1]||0,rx=dz(g.axes[2]||0),ry=dz(g.axes[3]||0);
    var lb=B(g,4)||B(g,6);                                       // LB/LT segurado: direcional e analÃ³gico esquerdo movem o cursor
    var up=B(g,12)||ay<-.5,dn=B(g,13)||ay>.5,lf=B(g,14)||ax<-.5,rt=B(g,15)||ax>.5;
    var bomb=B(g,0)||B(g,1)||B(g,2),edge=function(i){var v=B(g,i),e=v&&!pb[i];pb[i]=v;return e};
    var eBomb=false;{var v=bomb,e=v&&!pb.bomb;pb.bomb=v;eBomb=e}
    var eStart=edge(9),eSel=edge(8),eY=edge(3);
    if(pb.swallow&&!(B(g,0)||B(g,1)||B(g,2)||B(g,9)))pb.swallow=false;   // botÃ£o que acionou o foco jÃ¡ foi solto
    if(g.buttons&&B(g,9)&&!nav.on&&!pb.swallow){                  // segurar Start 1,5 s (fora dos menus) => volta ao menu (recarrega o app)
      if(!pb.stT)pb.stT=now;
      else if(now-pb.stT>1500&&!pb.stD){pb.stD=true;goMenu()}
      else if(now-pb.stT>600&&!pb.stH){pb.stH=true;toast(PT?'Segure Start para voltar ao menuâ€¦':'Keep holding Start to return to the menuâ€¦',1200)}
    }else{pb.stT=0;pb.stD=false;pb.stH=false}
    var kMode=navKeys(),captMode=navCapt();                        // modo da tela NO INÃCIO do quadro (uma aÃ§Ã£o de foco pode sair da tela no meio dele)
    /* menus: direcional move o foco; A/X/Start confirma; B = BACK (cursor ativo => A clica no cursor, como antes) */
    if(kMode){
      var kB=B(g,1),kS=B(g,9);
      if(kB&&!pb.kB&&!cur.active){navBack(now);pb.swallow=true}else if(kS&&!pb.kS){navStart(now);pb.swallow=true}
      pb.kB=kB;pb.kS=kS;
    }else if(captMode){
      var nU=up&&!lb,nD=dn&&!lb,nL=lf&&!lb,nR=rt&&!lb,nA=B(g,0)||B(g,2)||B(g,9),nB=B(g,1);
      if(nU&&!pb.nU)navMove(0,-1);else if(nD&&!pb.nD)navMove(0,1);else if(nL&&!pb.nL)navMove(-1,0);else if(nR&&!pb.nR)navMove(1,0);
      if(nA&&!pb.nA&&!cur.active){navActivate(now);pb.swallow=true}
      else if(nB&&!pb.nB&&!cur.active&&nav.on){navBack(now);pb.swallow=true}
      pb.nU=nU;pb.nD=nD;pb.nL=nL;pb.nR=nR;pb.nA=nA;pb.nB=nB;
    }
    if(eStart&&!nav.on)pause();
    if(eSel||eY)toggleScheme();
    /* cursor: analÃ³gico direito (sempre) ou LB + direcional */
    var mx=rx,my=ry;
    if(lb){mx+=(rt?1:0)-(lf?1:0)+dz(ax)*0;my+=(dn?1:0)-(up?1:0)}
    if(mx||my){cur.x=Math.max(0,Math.min(GW_ACTUAL,cur.x+mx*dt*430));cur.y=Math.max(0,Math.min(GH_ACTUAL,cur.y+my*dt*430));cur.active=1;curMoved=true}
    var bk=pb.swallow?false:(kMode?(B(g,0)||B(g,2)):bomb);   // enquanto o botÃ£o que acionou o foco segue apertado, nÃ£o vira bomba/confirmar                       // B nÃ£o confirma personagem (Ã© BACK)
    if(!lb&&!captMode){
      /* teclas conforme o esquema */
      var slot=n;
      if(scheme==='1P'){
        if(up)want.ArrowUp=1;if(dn)want.ArrowDown=1;if(lf)want.ArrowLeft=1;if(rt)want.ArrowRight=1;if(bk)want.Space=1;
      }else if(slot===0){
        if(up)want.KeyW=1;if(dn)want.KeyS=1;if(lf)want.KeyA=1;if(rt)want.KeyD=1;if(bk)want.Space=1;
      }else if(slot===1){
        if(up)want.ArrowUp=1;if(dn)want.ArrowDown=1;if(lf)want.ArrowLeft=1;if(rt)want.ArrowRight=1;if(bk)want.Enter=1;
      }else if(slot===2){                              // J3: IJKL + O
        if(up)want.KeyI=1;if(dn)want.KeyK=1;if(lf)want.KeyJ=1;if(rt)want.KeyL=1;if(bk)want.KeyO=1;
      }else if(slot===3){                              // J4: TFGH + R
        if(up)want.KeyT=1;if(dn)want.KeyG=1;if(lf)want.KeyF=1;if(rt)want.KeyH=1;if(bk)want.KeyR=1;
      }
    }
    /* A/B/X tambÃ©m clicam quando o cursor foi usado hÃ¡ pouco */
    if(eBomb&&cur.active)clickEdge='down';
    if(!bomb&&cur.down&&pb.wasClick){clickEdge='up'}
    if(bomb&&cur.active)pb.wasClick=true;else if(!bomb)pb.wasClick=false;
  }
  if(remoteEnter&&scheme==='1P')want.Space=1;
  /* cursor visÃ­vel enquanto "ativo" */
  if(curMoved||clickEdge)cur.t=now;
  if(cur.active&&now-cur.t>10000){cur.active=0}
  var el=$('cur');
  if(cur.active&&cv){var r=stageRect();el.style.display='block';el.style.transform='translate('+(r.x+cur.x*r.s-4)+'px,'+(r.y+cur.y*r.s-2)+'px)'}else el.style.display='none';
  if(cv){
    if(curMoved)ptr('pointermove',cur.x,cur.y);
    if(clickEdge==='down'){ptr('pointermove',cur.x,cur.y);btnDown=true;cur.down=true;ptr('pointerdown',cur.x,cur.y)}
    else if(clickEdge==='up'||(!cur.active&&cur.down)){btnDown=false;cur.down=false;ptr('pointerup',cur.x,cur.y)}
  }
  navDraw(now);
  applyKeys(want,now);
}

/* diferencia teclas desejadas x pressionadas e simula a repetiÃ§Ã£o automÃ¡tica do teclado */
var down={};
function applyKeys(want,now){
  var c;
  for(c in want){if(!down[c]){down[c]={t0:now,last:now};sendKey('keydown',c,false)}
    else if(now-down[c].t0>420&&now-down[c].last>34){down[c].last=now;sendKey('keydown',c,true)}}
  for(c in down){if(!want[c]){sendKey('keyup',c,false);delete down[c]}}
}


/* ---------------- batimento: fps do navegador + memÃ³ria, gravado a cada 2 s (sobrevive se a TV desligar) ---------------- */
var hbN=0,hbT=0;
function hbTick(){hbN++;requestAnimationFrame(hbTick)}
function startHeartbeat(){
  hbT=performance.now();requestAnimationFrame(hbTick);
  setInterval(function(){
    var n=performance.now(),fps=hbN/((n-hbT)/1000);hbN=0;hbT=n;
    var m=performance.memory?(' | heap '+(performance.memory.usedJSHeapSize/1048576).toFixed(0)+' MB'):'';
    var t='fps '+fps.toFixed(0)+m+(nav.game?' | partida':nav.screen?' | tela '+nav.screen:'');
    if(window.__hb)window.__hb(t);
  },2000);
}

/* ---------------- Ruffle ---------------- */
function startRuffle(){ if(started)return;started=true; GW_ACTUAL=600; GH_ACTUAL=450; // reset defaults
  $('stmsg').textContent=PT?'Iniciando o emuladorâ€¦':'Starting emulatorâ€¦';$('barfill').style.width='92%';
  /* o wasm vem embutido (data:), entÃ£o nada de rede: forÃ§a o mÃ³dulo "vanilla" (compatÃ­vel com o Chromium 94 da TV) */
  var _validate=WebAssembly.validate;WebAssembly.validate=function(){return false};
  var _fetch=window.fetch;
  window.fetch=function(u,o){
    var s=String(u&&u.url||u);
    if(/ruffle_web.*\.wasm/.test(s)){WebAssembly.validate=_validate;window.fetch=_fetch;log('4) wasm embutido entregue ao Ruffle');var wu=window.__WASM_URL;window.__WASM_URL=null;return _fetch(wu)}
    return _fetch.apply(window,arguments);
  };
  patchWebGL();
  window.RufflePlayer=window.RufflePlayer||{};
  window.RufflePlayer.config={publicPath:'./',autoplay:'on',unmuteOverlay:'hidden',splashScreen:false,letterbox:'on',scale:'showAll',forceScale:true,
    warnOnUnsupportedContent:false,logLevel:'warn',quality:/[?&]q=(\w+)/.test(location.search)?RegExp.$1:CFG.q,contextMenu:'off',showSwfDownload:false};
  if(CFG.r==='canvas'||/[?&]r=canvas/.test(location.search))window.RufflePlayer.config.preferredRenderer='canvas';   // CPU em vez de GPU (WebGL)
  if(FPS>0)window.RufflePlayer.config.frameRate=FPS;        // sobrescreve os 120 fps declarados no SWF
  P=window.RufflePlayer.newest().createPlayer();
  $('box').appendChild(P);
  try{var st=document.createElement('style');st.textContent='#hardware-acceleration-modal{display:none!important}';P.shadowRoot.appendChild(st)}catch(x){}
  P.addEventListener('loadedmetadata',function(){
    log('5) jogo carregado no Ruffle: '+JSON.stringify(P.metadata));
    cv=P.shadowRoot.querySelector('canvas');
    // Atualiza dimensoes reais do palco do SWF (suporta widescreen 16:9)
    if(P.metadata && P.metadata.width && P.metadata.height){
      GW_ACTUAL = P.metadata.width;
      GH_ACTUAL = P.metadata.height;
      log('6b) Dimensoes do palco SWF: ' + GW_ACTUAL + 'x' + GH_ACTUAL);
    }
    // Ajusta o container para o aspect ratio do SWF
    var box=document.getElementById('box');
    if(box && GW_ACTUAL && GH_ACTUAL){ box.style.width=""; box.style.height=""; box.style.aspectRatio = (GW_ACTUAL/GH_ACTUAL).toFixed(3); }
    for(var e of [P,cv,P.shadowRoot.getElementById('container')]){if(!e)continue;e.setPointerCapture=function(){};e.releasePointerCapture=function(){};e.hasPointerCapture=function(){return false}}
    $('splash').style.display='none';window.__ready=1;
    var h=document.createElement('div');toast(PT?'Controles: veja o resumo abaixo':'Controls: see the summary below',1);
    setTimeout(function(){toast((PT?'A: bomba/clique Â· AnalÃ³gico direito: cursor Â· Start: pausa Â· Select: 1P/2P':'A: bomb/click Â· Right stick: cursor Â· Start: pause Â· Select: 1P/2P'),7000)},1200);
    log('6) modo: leitura de pixels '+(NAV_ON?'LIGADA':'desligada')+' | qualidade '+CFG.q+' | render '+(window.RufflePlayer.config.preferredRenderer||'auto')+' | fps forÃ§ado '+(FPS>0?FPS:'nÃ£o (SWF: '+P.metadata.frameRate+')'));
    requestAnimationFrame(frame);requestAnimationFrame(function(){log('7) primeiro quadro da ponte OK')});
    startHeartbeat();
  });
  var su=window.__SWF_URL;window.__SWF_URL=null;      // solta os ~25 MB de texto base64 assim que possÃ­vel (memÃ³ria da TV)
  fetch(su).then(function(r){return r.arrayBuffer()}).then(function(buf){su=null;
    log('4) SWF decodificado ('+(buf.byteLength/1048576).toFixed(1)+' MB)');
    GW_ACTUAL=600; GH_ACTUAL=450; // reset defaults antes de carregar novo SWF
    var pn=/[?&]players=([34])/.test(location.search)?RegExp.$1:null;     // teste de 3/4 jogadores: com PLAYERS=2 nas configuraÃ§Ãµes, forÃ§a 3 ou 4 humanos no SWF modificado
    var hd=/[?&]hd=([1-4](?:\.\d+)?)/.test(location.search)?RegExp.$1:String(IS_TV?1:3);   // resoluÃ§Ã£o dos grÃ¡ficos desenhados em bitmap (1 = original 600x450; 3 = ideal para Full HD)
    var prm={hd:hd};if(pn)prm.players=pn;
    return P.load({data:new Uint8Array(buf),swfFileName:'1123.swf',parameters:prm});
  }).then(function(){log('5) Ruffle iniciou o filme')}).catch(function(e){log('ERRO ao iniciar: '+(e&&e.message||e),1);$('stmsg').textContent='Erro: '+(e&&e.message||e)});
}

/* ---------------- tela de entrada ---------------- */
function ready(){
  $('barfill').style.width='100%';
  $('stmsg').innerHTML='<span class="blink">'+(PT?'Aperte <b>OK</b> no controle remoto ou <b>A</b> no controle':'Press <b>OK</b> on the remote or <b>A</b> on the gamepad')+'</span>';
  $('hint').innerHTML=helpText()+'<br><span id="modes"></span>';
  var showModes=function(){$('modes').innerHTML=(PT?'<b>Verde</b>: navegaÃ§Ã£o por foco (lÃª pixels) = <b>':'<b>Green</b>: focus navigation (reads pixels) = <b>')+(CFG.nav?'ON':'OFF')+'</b> Â· '+(PT?'<b>Azul</b>: qualidade = <b>':'<b>Blue</b>: quality = <b>')+CFG.q+'</b> Â· <b>â—€ â–¶</b> fps = <b>'+(CFG.fps||'SWF')+'</b> Â· <b>'+(PT?'Vermelho':'Red')+'</b>: render = <b>'+CFG.r+'</b>'};
  showModes();
  var go=function(e){
    if(e&&e.type==='keydown'&&e.keyCode===404){e.preventDefault();CFG.nav=!CFG.nav;saveCfg();location.reload();return}   // recarrega: NAV_ON/patchWebGL sÃ£o decididos na carga
    if(e&&e.type==='keydown'&&e.keyCode===403){e.preventDefault();CFG.r=CFG.r==='auto'?'canvas':'auto';saveCfg();showModes();return}
    if(e&&e.type==='keydown'&&e.keyCode===406){e.preventDefault();CFG.q=CFG.q==='low'?'medium':'low';saveCfg();showModes();return}
    if(e&&e.type==='keydown'&&(e.keyCode===37||e.keyCode===39)){e.preventDefault();var L=[30,60,120,0],k=L.indexOf(CFG.fps);CFG.fps=L[(k+(e.keyCode===39?1:3))%4];saveCfg();showModes();return}
    if(e&&e.type==='keydown'&&[13,32].indexOf(e.keyCode)<0)return;
    window.removeEventListener('keydown',go,true);window.removeEventListener('pointerdown',go,true);clearInterval(poll);
    if(!(navigator.userActivation&&navigator.userActivation.hasBeenActive))log('aviso: sem gesto real do usuario ainda (o som pode so iniciar apos apertar OK no controle remoto)');
    startRuffle();
  };
  window.addEventListener('keydown',go,true);window.addEventListener('pointerdown',go,true);
  var poll=setInterval(function(){var p=connected();for(var i=0;i<p.length;i++)if(B(p[i],0)||B(p[i],1)||B(p[i],9)){go();return}},120);
  if(/[?&]auto=1/.test(location.search))go();
}
if(typeof WebAssembly!=='object'){$('stmsg').textContent='Este aparelho nao suporta WebAssembly.'}
else if(!window.RufflePlayer||!window.__WASM_URL||!window.__SWF_URL){log('ERRO: arquivos do jogo incompletos',1)}
else ready();
window.__bomb={grab:grab,nav:nav,navScan:navScan,NAV_SCREENS:NAV_SCREENS,get scheme(){return scheme},toggleScheme:toggleScheme,pause:pause,tapAt:tapAt,cur:cur,sendKey:sendKey};
})();


