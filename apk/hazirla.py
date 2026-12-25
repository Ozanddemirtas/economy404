"""Prototipi APK ve Flutter içeriğine (assets/uygulama) çevirir. Önce prototip/birlestir.py, sonra bu, sonra derle.sh. Gerekli: pip install pillow"""
import re,shutil
from PIL import Image
from pathlib import Path
B=Path(__file__).parent;H=B/'uretilen';A=H/'assets';shutil.rmtree(H,ignore_errors=True);A.mkdir(parents=True)
shutil.copytree(B/'kaynak'/'res',H/'res')
s=(B.parent/'prototip'/'index.html').read_text(encoding='utf-8')
# yazı tipi pakette, internet yok
s=re.sub(r'<link rel="stylesheet" href="https://fonts.googleapis[^>]+>','',s)
for f in(B/'kaynak'/'font').iterdir():shutil.copy(f,A)
ff=''.join("@font-face{font-family:'Playpen Sans';font-style:normal;font-weight:100 800;src:url(playpen-sans-%s-wght-normal.woff2) format('woff2');unicode-range:%s}"%x for x in(('latin-ext','U+0100-02BA,U+02BD-02C5,U+02C7-02CC,U+02CE-02D7,U+02DD-02FF,U+0304,U+0308,U+0329,U+1D00-1DBF,U+1E00-1E9F,U+1EF2-1EFF,U+2020,U+20A0-20AB,U+20AD-20C0,U+2113,U+2C60-2C7F,U+A720-A7FF'),('latin','U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308,U+0329,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD')))
css='<style>'+ff+'''
html,body{height:100%;margin:0;overflow:hidden;background:#fff;overscroll-behavior:none}*{-webkit-tap-highlight-color:transparent;-webkit-user-select:none;user-select:none}input{-webkit-user-select:text;user-select:text}
.stage{display:block!important;padding:0!important;margin:0!important;max-width:none!important;height:100%}.intro,.white,.plan,.stat{display:none!important}
.phone{width:352px!important;max-width:none!important;height:100%!important;padding:0!important;border-radius:0!important;box-shadow:none!important;margin:0!important}.scr{border-radius:0!important}
.scr .ob h2{font-size:21px;white-space:nowrap}.ob .say{top:44px!important;max-width:300px!important;font-size:14px!important;padding:8px 14px!important}.ob .hero{height:min(calc(100% - 112px),330px)!important}
@media(max-height:680px){.scr .ob .fine{display:none}.scr .ob .txt{padding-top:6px}.scr .ob .txt canvas{height:44px}.scr .ob h2{font-size:19px}.ob .say{top:32px!important}.ob .hero{height:calc(100% - 92px)!important}}
</style></head>'''
s=s.replace('</head>',css,1).replace('width=device-width,initial-scale=1','width=352,user-scalable=no')
shim='''<script>(()=>{let f=null,son='';const yaz=()=>{try{if(!f)return;const j=JSON.stringify(f());if(j!==son)localStorage.setItem('kuru',son=j)}catch{}};let d={};try{d=JSON.parse(localStorage.getItem('kuru'))||{}}catch{}
window.Kabuk??={gece:g=>window.KabukKanal?.postMessage(g?'1':'0')};
window.claude={hot:{data:d,snapshot:g=>{f=g;yaz()}}};setInterval(yaz,2000);document.addEventListener('visibilitychange',yaz);addEventListener('pagehide',yaz)})()</script>'''
i=s.rindex('<script>',0,s.rindex('<script>'));s=s[:i]+shim+s[i:]
def r(a,b):
    global s
    assert a in s,a;s=s.replace(a,b,1)
r('function gallery(){','function gallery(){return;');r('function family(){','function family(){return;')
r('const start=d=>{','''// geri tuşu: önce pencere, sonra ana ekran, sonra çıkış
window.geri=()=>{if(turn.busy)return true;if($('.sheet')){const f=scr.querySelector('.sheet [data-a=close]');if(f)f.click();else $('.sheet').remove();return true}if(['pay','cats','spent','limits'].includes(st.view)){acts.back();return true}if(st.view==='ask'&&st.q){st.q=null;draw();return true}if(['ask','cmp','goal'].includes(st.view)){go('home');return true}return false};
const koyu=()=>{try{Kabuk.gece(scr.dataset.m==='bad'&&['home','cmp'].includes(st.view))}catch{}};new MutationObserver(koyu).observe(scr,{attributes:true,attributeFilter:['data-m','data-v']});
const start=d=>{''')
(A/'index.html').write_text(s,encoding='utf-8',newline='\n')
# aynı içerik Flutter uygulamasının içinde de çalışır (lib/main.dart)
U=B.parent/'assets'/'uygulama';shutil.rmtree(U,ignore_errors=True);shutil.copytree(A,U)
fg=Image.open(B.parent/'ikon'/'ikon_on_plan_1024.png').convert('RGBA');ic=Image.open(B.parent/'ikon'/'ikon_1024.png').convert('RGBA')
for n,k in(('mdpi',1),('hdpi',1.5),('xhdpi',2),('xxhdpi',3),('xxxhdpi',4)):
    d=H/'res'/f'mipmap-{n}';d.mkdir();ic.resize((int(48*k),)*2,3).save(d/'ic.png');fg.resize((int(108*k),)*2,3).save(d/'on.png')

