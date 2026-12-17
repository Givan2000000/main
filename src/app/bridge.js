/* Bomb It 2 na TV: inicia o Ruffle com o WebAssembly e o SWF embutidos (sem rede/XHR) e
   traduz controle (Gamepad API) e controle remoto da LG em teclado/mouse para o jogo Flash. */
(function(){
'use strict';
var GW=600,GH=450,PT=(navigator.language||'pt').toLowerCase().indexOf('pt')===0;
var log=window.__log||function(){};
var $=function(id){return document.getElementById(id)};

/* ---------------- teclas que o jogo usa ---------------- */
var KEYS={ArrowUp:['ArrowUp',38],ArrowDown:['ArrowDown',40],ArrowLeft:['ArrowLeft',37],ArrowRight:['ArrowRight',39],
  Space:[' ',32],Enter:['Enter',13],KeyW:['w',87],KeyA:['a',65],KeyS:['s',83],KeyD:['d',68]};
var P=null,cv=null,started=false;
var scheme=null,schemeByUser=false;           // '1P' (setas + Espaço) ou '2P' (J1: WASD+Espaço, J2: setas+Enter)

function sendKey(type,code,rep){
  var k=KEYS[code],e=new KeyboardEvent(type,{code:code,key:k[0],keyCode:k[1],which:k[1],bubbles:true,cancelable:true,repeat:!!rep});
  if(e.keyCode!==k[1]){try{Object.defineProperty(e,'keyCode',{get:function(){return k[1]}});Object.defineProperty(e,'which',{get:function(){return k[1]}})}catch(x){}}
  e.__syn=1;window.dispatchEvent(e);
}

/* ---------------- ponteiro (mouse virtual) ---------------- */
function stageRect(){
  var R=cv.getBoundingClientRect(),s=Math.min(R.width/GW,R.height/GH);
  return {x:R.left+(R.width-GW*s)/2,y:R.top+(R.height-GH*s)/2,s:s};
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
var PAUSE_BTN=[60,416];                          // botão PAUSE da partida (só existe com mouse no jogo original)
function pause(){tapAt(PAUSE_BTN[0],PAUSE_BTN[1])}

/* ---------------- leitura de pixels do palco (reconhecimento de tela) ---------------- */
var GRW=150,GRH=112,gctx=null;                    // miniatura do palco (1/4 de 600x450)
function patchWebGL(){                            // sem isso o canvas WebGL vem em branco ao ser lido (limpa após exibir)
  if(/[?&]pd=0/.test(location.search))return;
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
    gctx.drawImage(cv,(s.x-R.left)*k,(s.y-R.top)*k,GW*s.s*k,GH*s.s*k,0,0,GRW,GRH);
    return gctx.getImageData(0,0,GRW,GRH).data;
  }catch(e){return null}
}

/* ---------------- navegação por foco: SÓ na tela inicial (teste de viabilidade) ----------------
   Reconhece a tela inicial por amostras de cor (assinatura) e destaca um botão; direcional move, A/OK confirma.
   O cursor virtual e todo o resto continuam funcionando. Desligar: ?nav=0 */
var NAV_ON=!/[?&]nav=0/.test(location.search);
var TITLE_SIG=[[298,230,253,197,0],[386,314,251,197,0],[310,278,189,0,128],[314,374,255,9,106],[254,322,255,240,0],[218,342,255,240,0],[378,266,251,197,0],[254,254,255,240,0],[70,238,255,161,25],[162,406,60,60,60],[78,282,254,162,25],[338,234,251,197,0],[198,206,88,190,29],[238,70,255,208,21],[278,370,255,9,106],[226,22,133,218,254],[274,22,127,216,254],[58,402,44,79,101],[94,406,41,84,102],[386,30,111,211,254],[350,22,117,210,253],[206,394,227,227,227],[354,294,189,0,128],[202,290,254,103,180]];                                  // [x,y,r,g,b] em coords do palco; tolerância 36 por canal
var TITLE_BTNS=[{n:'START GAME',x:506,y:136},{n:'HIGH SCORES',x:506,y:193},{n:'HOW TO PLAY',x:506,y:251}];   // MORE GAMES fica de fora (abre site externo)
var GAME_SIG=[[46,334,31,32,88],[94,414,255,142,68],[62,338,31,32,88],[30,414,255,142,68],[50,418,248,164,96],[70,418,255,255,255],[54,378,31,32,88],[82,282,254,209,146],[62,294,254,209,146],[30,282,254,209,146],[42,294,254,209,146],[98,290,254,209,146],[26,298,254,209,146],[38,310,56,131,241],[74,306,56,131,241],[58,322,56,131,241]];   // painel lateral da partida (igual em todos os temas)
var nav={on:false,hits:0,idx:0,block:0,score:0,el:null,game:false,ghits:0,gscore:0,navTimer:0};
function sigScore(d,sig){
  var ok=0;
  for(var i=0;i<sig.length;i++){var q=sig[i],o=((q[1]>>2)*GRW+(q[0]>>2))*4;
    if(Math.abs(d[o]-q[2])<=36&&Math.abs(d[o+1]-q[3])<=36&&Math.abs(d[o+2]-q[4])<=36)ok++}
  return ok/sig.length;
}
/* Leitura de pixels só nos menus: ao reconhecer a PARTIDA (3 leituras seguidas), para de ler de vez.
   (O jogo não volta ao título sem recarregar o app, então não há o que reconhecer depois disso.) */
function navScan(){
  if(!NAV_ON||!cv||nav.game)return;
  var d=grab();if(!d)return;
  nav.score=sigScore(d,TITLE_SIG);
  nav.hits=nav.score>=.85?Math.min(3,nav.hits+1):Math.max(0,nav.hits-1);
  nav.on=nav.hits>=2;
  if(nav.score<.5){                                  // não é o título: pode ser a partida?
    nav.gscore=sigScore(d,GAME_SIG);
    nav.ghits=nav.gscore>=.85?nav.ghits+1:0;
    if(nav.ghits>=3){nav.game=true;nav.on=false;nav.hits=0;clearInterval(nav.navTimer);log('nav: partida detectada — leitura de pixels pausada')}
  }else nav.ghits=0;
}
function navMove(dir){cur.active=0;nav.idx=(nav.idx+dir+TITLE_BTNS.length)%TITLE_BTNS.length}
function navActivate(now){var b=TITLE_BTNS[nav.idx];nav.hits=0;nav.on=false;nav.block=now+900;tapAt(b.x,b.y)}
function navDraw(now){
  if(!nav.el){
    var st=document.createElement('style');st.textContent='@keyframes fpulse{0%,100%{box-shadow:0 0 0 3px #0b1636,0 0 18px 6px #ffd60a}50%{box-shadow:0 0 0 3px #0b1636,0 0 6px 2px #ffd60a}}';document.head.appendChild(st);
    nav.el=document.createElement('div');nav.el.style.cssText='position:fixed;left:0;top:0;z-index:85;pointer-events:none;display:none;border:4px solid #ffd60a;border-radius:14px;animation:fpulse 1s ease-in-out infinite';
    document.body.appendChild(nav.el);
  }
  var show=nav.on&&!cur.active&&now>nav.block&&cv;
  if(!show){nav.el.style.display='none';return}
  var r=stageRect(),b=TITLE_BTNS[nav.idx],w=178*r.s,h=42*r.s;
  nav.el.style.display='block';nav.el.style.width=w+'px';nav.el.style.height=h+'px';
  nav.el.style.transform='translate('+(r.x+b.x*r.s-w/2)+'px,'+(r.y+b.y*r.s-h/2)+'px)';
}
nav.navTimer=setInterval(navScan,400);

/* ---------------- avisos na tela ---------------- */
var toastT=0;
function toast(t,ms){var e=$('toast');e.textContent=t;e.style.opacity=1;clearTimeout(toastT);toastT=setTimeout(function(){e.style.opacity=0},ms||2600)}
function schemeName(){return scheme==='2P'?(PT?'2 jogadores: J1 = controle 1 (WASD + Espaço) · J2 = controle 2 (setas + Enter)':'2 players: P1 = pad 1 (WASD + Space) · P2 = pad 2 (arrows + Enter)')
  :(PT?'1 jogador: setas + Espaço':'1 player: arrows + Space')}
function toggleScheme(){scheme=scheme==='1P'?'2P':'1P';schemeByUser=true;toast(schemeName(),3600)}
function helpText(){return PT
  ?'<b>Direcional / analógico</b> mover · <b>A / B / X</b> bomba e confirmar · <b>Analógico direito</b> (ou segure <b>LB</b> + direcional) move o cursor · <b>A</b> clica · <b>Start</b> pausa · <b>Select / Y</b> alterna 1P/2P'
  :'<b>D-pad / stick</b> move · <b>A / B / X</b> bomb &amp; confirm · <b>Right stick</b> (or hold <b>LB</b> + D-pad) moves the cursor · <b>A</b> clicks · <b>Start</b> pause · <b>Select / Y</b> toggles 1P/2P'}

/* ---------------- teclado / controle remoto reais ---------------- */
var remoteEnter=false;
function onRealKey(e){
  if(e.__syn||!e.isTrusted)return;
  var down=e.type==='keydown',kc=e.keyCode;
  if(nav.on&&kc===461)return;                      // na tela inicial, Voltar fica com o sistema (sai do app) em vez de apertar botões do jogo
  if(nav.on&&(kc===38||kc===40||kc===13)){         // tela inicial: setas movem o foco, OK confirma
    e.preventDefault();e.stopImmediatePropagation();
    if(down&&!e.repeat){if(kc===13){if(!cur.active)navActivate(performance.now())}else navMove(kc===40?1:-1)}
    return;}
  if(kc===461||e.code==='Escape'){                 // Voltar do controle remoto / Esc = pausar (não fecha o app)
    e.preventDefault();e.stopImmediatePropagation();if(down&&!e.repeat)pause();return;}
  if(kc===403){e.preventDefault();if(down&&!e.repeat)toggleScheme();return;}   // botão vermelho
  if(kc===13&&scheme==='1P'){                      // OK do controle remoto = bomba (Espaço) no modo 1 jogador
    e.preventDefault();e.stopImmediatePropagation();remoteEnter=down;}
}
window.addEventListener('keydown',onRealKey,true);window.addEventListener('keyup',onRealKey,true);
var rp=null;   // mouse mágico: só um movimento REAL (>3px) esconde o cursor virtual (o navegador também dispara pointermove falsos quando o layout muda)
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
  if(scheme===null||(!schemeByUser&&pads.length>=2&&scheme==='1P')||(!schemeByUser&&pads.length<2&&scheme==='2P')){
    var ns=pads.length>=2?'2P':'1P';if(ns!==scheme){var first=scheme===null;scheme=ns;if(!first||pads.length)toast(schemeName(),3600)}
  }
  for(var n=0;n<pads.length;n++){
    var g=pads[n],id=g.index,pb=prevBtn[id]||(prevBtn[id]={});
    var ax=g.axes[0]||0,ay=g.axes[1]||0,rx=dz(g.axes[2]||0),ry=dz(g.axes[3]||0);
    var lb=B(g,4)||B(g,6);                                       // LB/LT segurado: direcional e analógico esquerdo movem o cursor
    var up=B(g,12)||ay<-.5,dn=B(g,13)||ay>.5,lf=B(g,14)||ax<-.5,rt=B(g,15)||ax>.5;
    var bomb=B(g,0)||B(g,1)||B(g,2),edge=function(i){var v=B(g,i),e=v&&!pb[i];pb[i]=v;return e};
    var eBomb=false;{var v=bomb,e=v&&!pb.bomb;pb.bomb=v;eBomb=e}
    var eStart=edge(9),eSel=edge(8),eY=edge(3);
    /* tela inicial: direcional move o foco; A/X/Start confirma (cursor ativo => A clica no cursor, como antes) */
    if(nav.on){
      var nU=up&&!lb,nD=dn&&!lb,nA=B(g,0)||B(g,2)||B(g,9);
      if(nU&&!pb.nU)navMove(-1);if(nD&&!pb.nD)navMove(1);
      if(nA&&!pb.nA&&!cur.active)navActivate(now);
      pb.nU=nU;pb.nD=nD;pb.nA=nA;
    }
    if(eStart&&!nav.on)pause();
    if(eSel||eY)toggleScheme();
    /* cursor: analógico direito (sempre) ou LB + direcional */
    var mx=rx,my=ry;
    if(lb){mx+=(rt?1:0)-(lf?1:0)+dz(ax)*0;my+=(dn?1:0)-(up?1:0)}
    if(mx||my){cur.x=Math.max(0,Math.min(GW,cur.x+mx*dt*430));cur.y=Math.max(0,Math.min(GH,cur.y+my*dt*430));cur.active=1;curMoved=true}
    if(!lb&&!nav.on){
      /* teclas conforme o esquema */
      var slot=n;
      if(scheme==='1P'){
        if(up)want.ArrowUp=1;if(dn)want.ArrowDown=1;if(lf)want.ArrowLeft=1;if(rt)want.ArrowRight=1;if(bomb)want.Space=1;
      }else if(slot===0){
        if(up)want.KeyW=1;if(dn)want.KeyS=1;if(lf)want.KeyA=1;if(rt)want.KeyD=1;if(bomb)want.Space=1;
      }else if(slot===1){
        if(up)want.ArrowUp=1;if(dn)want.ArrowDown=1;if(lf)want.ArrowLeft=1;if(rt)want.ArrowRight=1;if(bomb)want.Enter=1;
      }
    }
    /* A/B/X também clicam quando o cursor foi usado há pouco */
    if(eBomb&&cur.active)clickEdge='down';
    if(!bomb&&cur.down&&pb.wasClick){clickEdge='up'}
    if(bomb&&cur.active)pb.wasClick=true;else if(!bomb)pb.wasClick=false;
  }
  if(remoteEnter&&scheme==='1P')want.Space=1;
  /* cursor visível enquanto "ativo" */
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

/* diferencia teclas desejadas x pressionadas e simula a repetição automática do teclado */
var down={};
function applyKeys(want,now){
  var c;
  for(c in want){if(!down[c]){down[c]={t0:now,last:now};sendKey('keydown',c,false)}
    else if(now-down[c].t0>420&&now-down[c].last>34){down[c].last=now;sendKey('keydown',c,true)}}
  for(c in down){if(!want[c]){sendKey('keyup',c,false);delete down[c]}}
}

/* ---------------- Ruffle ---------------- */
function startRuffle(){
  if(started)return;started=true;
  $('stmsg').textContent=PT?'Iniciando o emulador…':'Starting emulator…';$('barfill').style.width='92%';
  /* o wasm vem embutido (data:), então nada de rede: força o módulo "vanilla" (compatível com o Chromium 94 da TV) */
  var _validate=WebAssembly.validate;WebAssembly.validate=function(){return false};
  var _fetch=window.fetch;
  window.fetch=function(u,o){
    var s=String(u&&u.url||u);
    if(/ruffle_web.*\.wasm/.test(s)){WebAssembly.validate=_validate;window.fetch=_fetch;log('4) wasm embutido entregue ao Ruffle');return _fetch(window.__WASM_URL)}
    return _fetch.apply(window,arguments);
  };
  patchWebGL();
  window.RufflePlayer=window.RufflePlayer||{};
  window.RufflePlayer.config={publicPath:'./',autoplay:'on',unmuteOverlay:'hidden',splashScreen:false,letterbox:'on',scale:'showAll',forceScale:true,
    warnOnUnsupportedContent:false,logLevel:'warn',quality:/[?&]q=(\w+)/.test(location.search)?RegExp.$1:'medium',contextMenu:'off',showSwfDownload:false};
  P=window.RufflePlayer.newest().createPlayer();
  $('box').appendChild(P);
  try{var st=document.createElement('style');st.textContent='#hardware-acceleration-modal{display:none!important}';P.shadowRoot.appendChild(st)}catch(x){}
  P.addEventListener('loadedmetadata',function(){
    log('5) jogo carregado no Ruffle: '+JSON.stringify(P.metadata));
    cv=P.shadowRoot.querySelector('canvas');
    for(var e of [P,cv,P.shadowRoot.getElementById('container')]){if(!e)continue;e.setPointerCapture=function(){};e.releasePointerCapture=function(){};e.hasPointerCapture=function(){return false}}
    $('splash').style.display='none';window.__ready=1;
    var h=document.createElement('div');toast(PT?'Controles: veja o resumo abaixo':'Controls: see the summary below',1);
    setTimeout(function(){toast((PT?'A: bomba/clique · Analógico direito: cursor · Start: pausa · Select: 1P/2P':'A: bomb/click · Right stick: cursor · Start: pause · Select: 1P/2P'),7000)},1200);
    requestAnimationFrame(frame);
  });
  fetch(window.__SWF_URL).then(function(r){return r.arrayBuffer()}).then(function(buf){
    log('4) SWF decodificado ('+(buf.byteLength/1048576).toFixed(1)+' MB)');
    return P.load({data:new Uint8Array(buf),swfFileName:'1123.swf'});
  }).then(function(){log('5) Ruffle iniciou o filme')}).catch(function(e){log('ERRO ao iniciar: '+(e&&e.message||e),1);$('stmsg').textContent='Erro: '+(e&&e.message||e)});
}

/* ---------------- tela de entrada ---------------- */
function ready(){
  $('barfill').style.width='100%';
  $('stmsg').innerHTML='<span class="blink">'+(PT?'Aperte <b>OK</b> no controle remoto ou <b>A</b> no controle':'Press <b>OK</b> on the remote or <b>A</b> on the gamepad')+'</span>';
  $('hint').innerHTML=helpText();
  var go=function(e){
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
window.__bomb={grab:grab,nav:nav,navScan:navScan,get scheme(){return scheme},toggleScheme:toggleScheme,pause:pause,tapAt:tapAt,cur:cur,sendKey:sendKey};
})();
