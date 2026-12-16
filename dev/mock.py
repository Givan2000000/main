MOCK="""
(()=>{window.__pads=[null,null,null,null];navigator.getGamepads=()=>window.__pads;
window.mkpad=(i)=>{window.__pads[i]={index:i,connected:true,id:'mock '+i,mapping:'standard',axes:[0,0,0,0],buttons:Array.from({length:17},()=>({pressed:false,value:0}))}};
window.pbtn=(i,b,on)=>{window.__pads[i].buttons[b]={pressed:on,value:on?1:0}};
window.paxis=(i,a,v)=>{window.__pads[i].axes[a]=v};})();
"""
ARGS=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required"]
