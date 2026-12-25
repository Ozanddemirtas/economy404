// Chibi: kalem çizgili, eklemli 2D karakter. Dış kütüphane yok.
// Orijin ayakların arası, y yukarı doğru eksi. Boy yaklaşık 200 birim.
const Chibi=(()=>{
const INK='#35193f',TAU=Math.PI*2,sin=Math.sin,cos=Math.cos,abs=Math.abs,mix=(a,b,t)=>a+(b-a)*t;
const still=matchMedia('(prefers-reduced-motion:reduce)').matches;
// --- SVG yolunu noktalara açar (yalnız M L C Q Z) ---
const cache=new Map(),yollar=new Map();
function pts(d){let r=cache.get(d);if(r)return r;const k=d.match(/[MLCQZ]|-?[\d.]+/g);let i=0,x=0,y=0,c='';r=[];r.closed=/Z/.test(d);const n=()=>+k[i++];
 while(i<k.length){if(/[MLCQZ]/.test(k[i]))c=k[i++];if(c==='Z')break;
  if(c==='M'||c==='L'){const a=n(),b=n();if(c==='L')for(let j=1;j<5;j++)r.push([mix(x,a,j/5),mix(y,b,j/5)]);x=a;y=b;r.push([x,y]);if(c==='M')c='L'}
  else{const q=c==='Q',a=n(),b=n(),e=q?a:n(),f=q?b:n(),g=n(),h=n();for(let j=1;j<=12;j++){const t=j/12,u=1-t;r.push(q?[u*u*x+2*u*t*a+t*t*g,u*u*y+2*u*t*b+t*t*h]:[u*u*u*x+3*u*u*t*a+3*u*t*t*e+t*t*t*g,u*u*u*y+3*u*u*t*b+3*u*t*t*f+t*t*t*h])}x=g;y=h}}
 cache.set(d,r);return r}
class Pen{constructor(c){this.c=c;this.seed=0;this.lw=3}
 j(p,s=this.seed,a=.55){return[p[0]+a*sin(p[0]*.13+p[1]*.09+s*2.3),p[1]+a*sin(p[1]*.12-p[0]*.08+s*3.1)]}
 trace(d,s,a){const c=this.c;c.beginPath();const P=pts(d);P.forEach((p,i)=>{const q=this.j(p,s,a);i?c.lineTo(q[0],q[1]):c.moveTo(q[0],q[1])});if(P.closed)c.closePath()}
 // aynı yol ve titreme için hesaplanmış Path2D saklanır; telefonda asıl yük burasıydı
 yol(d,s=this.seed,a=.55){const k=d+'|'+s+'|'+a;let P=yollar.get(k);if(P)return P;if(yollar.size>5000)yollar.clear();P=new Path2D();const T=pts(d);T.forEach((p,i)=>{const q=this.j(p,s,a);i?P.lineTo(q[0],q[1]):P.moveTo(q[0],q[1])});if(T.closed)P.closePath();yollar.set(k,P);return P}
 fill(d,f){this.c.fillStyle=f;this.c.fill(this.yol(d))}
 out(d,w=1){const c=this.c;c.lineJoin=c.lineCap='round';c.strokeStyle=INK;c.lineWidth=this.lw*w;c.stroke(this.yol(d));c.globalAlpha=.35;c.lineWidth=this.lw*w*.45;c.stroke(this.yol(d,this.seed+1.7,.9));c.globalAlpha=1}
 shape(d,f,w){this.fill(d,f);this.out(d,w)}
 // ucu incelen kalem darbesi
 line(d,w=1,col=INK,a=1,taper=.12){const c=this.c,k=d+'~'+this.seed+'~'+(this.lw*w).toFixed(2)+'~'+taper;let O=yollar.get(k);if(!O){if(yollar.size>5000)yollar.clear();const P=pts(d).map(p=>this.j(p)),n=P.length-1,L=[],R=[];P.forEach((p,i)=>{const q=P[Math.max(0,i-1)],r=P[Math.min(n,i+1)],dx=r[0]-q[0],dy=r[1]-q[1],l=Math.hypot(dx,dy)||1,h=this.lw*w*.5*(taper+(1-taper)*Math.pow(sin(Math.PI*i/n),.55));L.push([p[0]-dy/l*h,p[1]+dx/l*h]);R.unshift([p[0]+dy/l*h,p[1]-dx/l*h])});
  O=new Path2D();L.concat(R).forEach((p,i)=>i?O.lineTo(p[0],p[1]):O.moveTo(p[0],p[1]));O.closePath();yollar.set(k,O)}c.globalAlpha=a;c.fillStyle=col;c.fill(O);c.globalAlpha=1}
 oval(x,y,a,b,f,w=1,rot=0){const c=this.c,q=this.j([x,y],this.seed,.3);c.beginPath();c.ellipse(q[0],q[1],a,b,rot,0,TAU);if(f){c.fillStyle=f;c.fill()}if(w){c.strokeStyle=INK;c.lineWidth=this.lw*w;c.stroke()}}
 // omuzdan ele giden yumuşak kol / bacak
 limb(a,m,b,w,f,w2=w){const c=this.c;c.lineCap='round';c.beginPath();c.moveTo(a[0],a[1]);c.quadraticCurveTo(m[0],m[1],b[0],b[1]);const g=(w+w2)/2;c.strokeStyle=INK;c.lineWidth=g+this.lw*1.9;c.stroke();c.strokeStyle=f;c.lineWidth=g;c.stroke()}}
const flip=d=>{let i=0;return d.replace(/-?[\d.]+/g,n=>i++%2?n:String(-n))};
const at=(c,x,y,r,f)=>{c.save();c.translate(x,y);c.rotate(r);c.translate(-x,-y);f();c.restore()};
// --- yüz ifadeleri ---
// open happy sleep angry worry wow squint sparkle heart smug wink cry
const STAR='M0 -10Q1.6 -1.8 8 0Q1.6 1.8 0 10Q-1.6 1.8 -8 0Q-1.6 -1.8 0 -10Z',HEART='M0 9C-14 0 -11 -11 -4 -9C-1.5 -8.5 0 -6 0 -4.5C0 -6 1.5 -8.5 4 -9C11 -11 14 0 0 9Z';
function eye(p,k,s,o){const c=p.c,I=o.iris,el=(x,y,a,b,f)=>{c.beginPath();c.ellipse(x,y,a,b,0,0,TAU);c.fillStyle=f;c.fill()},L=(d,w,al=1,tp=.12)=>p.line(s>0?d:flip(d),w,o.shut&&['happy','sleep','squint','out'].includes(k)?o.shut:INK,al,tp);
 c.save();c.translate(s*o.eye,-33+o.ey);if(o.cat)c.scale(.88,.93);
 if(k==='happy'){L('M-12 5C-9 -8 7 -10 13 3',2.6);L('M9 -4Q14 -3 18 -7',1.1);L('M12 1Q16 2 19 0',.9)}
 else if(k==='sleep'){L('M-12 0C-7 8 6 8 13 -1',2.2);L('M4 5Q8 9 8 11',.8);L('M9 3Q14 6 15 8',.8)}
 else if(k==='squint'){L('M11 -10Q2 -5 -10 0Q2 4 11 10',2.3,1,.3)}
 else if(k==='wow'){el(0,0,10.5,12.5,'#fff');p.oval(0,0,10.5,12.5,null,.9);el(o.lookX*2,o.lookY*2,3.2,4,INK)}
 else if(k==='out'){L('M-9 -9Q0 1 9 9',2.4,1,.4);L('M9 -9Q0 -1 -9 9',2.4,1,.4)}
 else if(k==='heart'){p.shape(HEART,'#ff5a78',.7);el(-4,-4,2,2.6,'#fff')}
 else{const lid=k==='angry'?[2,-11]:k==='smug'?[-3,-4]:k==='worry'?[-13,-7]:k==='open'&&o.lid?[-5,-5]:null,lx=o.lookX*2.2,ly=o.lookY*1.6;c.save();
  if(lid){c.beginPath();c.moveTo(-22*s,lid[0]);c.lineTo(22*s,lid[1]);c.lineTo(22*s,30);c.lineTo(-22*s,30);c.clip()}
  el(0,1,12.4,14,'#fff');c.save();c.beginPath();c.ellipse(lx,1.5+ly,10.2,13.2,0,0,TAU);c.clip();
  const g=c.createLinearGradient(0,-12,0,15);g.addColorStop(0,I[0]);g.addColorStop(.42,I[1]);g.addColorStop(1,I[2]);c.fillStyle=g;c.fillRect(-16,-16,32,34);
  el(lx,-1+ly,4.6,6.4,INK+'cc');el(lx,11.5+ly,7.4,5,I[3]);c.restore();c.beginPath();c.ellipse(lx,1.5+ly,10.2,13.2,0,0,TAU);c.strokeStyle=INK;c.lineWidth=p.lw*.45;c.stroke();
  if(k==='sparkle'){c.save();c.translate(lx,0);p.fill(STAR,'#ffe27a');c.restore();el(lx-5,-7,2.2,2.8,'#fff')}
  else{el(lx-3.6,-5+ly,3.9,4.9,'#fff');el(lx+4.2,5.5+ly,1.9,2.3,'#fff')}
  if(k==='worry'||o.tear>.2){el(lx-3.5,9.5,3.4,2.6,'#ffffffd9');el(lx+3,10.8,2.2,1.7,'#ffffffd9')}c.restore();
  if(k==='angry'){L('M-15 1Q0 -4 16 -12',3)}else if(k==='smug'||o.lid&&k==='open'){L('M-14 -3Q0 -5 16 -5',2.7);L('M13 -5Q17 -5 20 -8',1.1)}
  else{L('M-13 -5C-9 -16 6 -18 13 -7',2.7);if(o.lash!==0){L('M10 -11Q15 -11 19 -16',1.2);L('M13 -6Q17 -6 21 -9',1)}else L('M11 -9Q14 -8 16 -9',1.1)}
  L('M2 15.5Q9 15 12 9',.7,.8)}
 c.restore()}
function brows(p,e,o){const c=p.c;c.save();c.translate(o.turn*7,0);for(const s of[-1,1]){const d={angry:'M-13 -13Q0 -19 14 -27',worry:'M-10 -27Q0 -25 10 -18',cry:'M-10 -27Q0 -25 10 -18',wow:'M-8 -28Q0 -33 9 -28',out:'M-10 -25Q0 -26 10 -19',smug:s>0?'M-9 -21Q0 -27 11 -25':'M-9 -17Q0 -19 11 -17',squint:'M-9 -19Q0 -20 10 -17'}[e]||'M-8 -23Q0 -28 10 -23';c.save();c.translate(s*o.eye,-33+o.ey);p.line(s>0?d:flip(d),e==='angry'?1.5:o.browW,INK,e==='angry'?1:.72);c.restore()}c.restore()}
function face(p,e,o){const c=p.c;c.save();c.translate(o.turn*7,0);o.under?.(p,o,e);
 if(o.kafa){c.save();c.translate(-o.turn*7,0);p.trace(o.kafa);c.clip();c.translate(o.turn*7,0)}for(const s of[-1,1]){const x=s*(o.eye+13),y=-15+(o.zip||0),g=c.createRadialGradient(x,y,1,x,y,19);g.addColorStop(0,'#ff7893c4');g.addColorStop(.55,'#ff7f988c');g.addColorStop(1,'#ff7f9800');p.oval(x,y,20,15,g,0);p.oval(x-3,y-5.5,4.4,2.5,'#ffffff9c',0,-.35);for(let i=-1;i<2;i++)p.line(`M${x+i*4+1.5} ${y-1}L${x+i*4-1.5} ${y+4.5}`,.45,'#d2406a',.6);}if(o.kafa)c.restore();
 const b=o.blink&&!['happy','sleep','squint','cry','heart','out','wow'].includes(e);
 for(const s of[-1,1])eye(p,b?'sleep':e==='wink'?(s>0?'happy':'open'):e==='cry'?'happy':e,s,o);
 if(e==='cry')for(const s of[-1,1]){c.save();c.translate(s*o.eye,-28+o.ey);p.shape('M-6 0C-7 10 -8 18 -5 26L6 26C8 18 7 10 6 0Q0 -5 -6 0Z','#a9defa',.6);p.line('M-1 5L-1 20',.7,'#fff',.9);c.restore()}
 const m=o.mouth||{open:'cat',sparkle:'laugh',happy:'laugh',heart:'cat',angry:'pout',worry:'wavy',wow:'o',sleep:'tiny',squint:'wail',smug:'smirk',wink:'fang',cry:'wail',out:'wavy'}[e];
 const h=6+o.talk*4,red='#e0567a',Z=o.mz;c.save();if(Z){c.translate(o.turn*3,Z[0]);c.scale(Z[1],Z[1])}
 if(m==='cat')p.line('M-8 -14Q-4 -9 0 -14Q4 -9 8 -14',.95);
 else if(m==='smile')p.line('M-7 -14Q0 -7 7 -14',1);
 else if(m==='tiny')p.line('M-4 -12Q0 -9 4 -12',.9);
 else if(m==='smirk')p.line('M-6 -11Q2 -8 8 -15',1.1);
 else if(m==='laugh'||m==='fang'){p.shape(`M-10 -17Q0 -14 10 -17Q9 ${-17+h*1.8} 0 ${-17+h*1.9}Q-9 ${-17+h*1.8} -10 -17Z`,red,.8);p.oval(0,-17+h*1.55,4.2,2.2,'#ffa9b8',0);if(m==='fang')p.fill('M3 -15.6L7 -16.4L5.6 -11.8Z','#fff')}
 else if(m==='pout'){if(o.talk>.35){p.shape('M-10 -7Q-9 -18 0 -17Q9 -18 10 -7Q0 -10 -10 -7Z',red,.85);p.fill('M-6 -15.4L6 -15.4L5 -13L-5 -13Z','#fff')}else p.line('M-8 -9Q0 -17 8 -9',1.3)}
 else if(m==='wavy')p.line('M-9 -11Q-6 -15 -3 -11Q0 -8 3 -11Q6 -15 9 -11',1);
 else if(m==='wail')p.shape('M-8 -15Q-4 -18 0 -15Q4 -18 8 -15Q10 -6 5 -5Q0 -9 -5 -5Q-10 -6 -8 -15Z',red,.85);
 else if(m==='o')p.oval(0,-11,3.6,4.8,red,.8);
 if(o.dis){const D={cat:'M4.6 -10.4L7.6 -13.2L7.1 -8.2Z',smile:'M4 -10.3L6.6 -13.2L6.2 -8.2Z',laugh:'M4.8 -15.9L8.8 -16.8L7.4 -11.4Z',fang:'M4.8 -15.9L8.8 -16.8L7.4 -11.4Z'}[m];if(D)both(p,D,'#fff',.38)}
 c.restore();if(o.nose)o.nose(p,o,e);else if(o.cat)p.shape('M-3.5 -21Q0 -23 3.5 -21Q1 -17.5 0 -17.5Q-1 -17.5 -3.5 -21Z','#ff9fb0',.5);
 if(o.tear>0&&e!=='cry'){c.globalAlpha=Math.min(1,o.tear);c.save();c.translate(0,o.ey);p.shape(`M${o.eye+9} -21Q${o.eye+4} -12 ${o.eye+9} -9Q${o.eye+14} -12 ${o.eye+9} -21Z`,'#a9defa',.5);c.restore();c.globalAlpha=1}
 c.restore()}
// tombul yanak: baş yolunun yanaklarını yana doğru şişirir, çeneyi yuvarlatır; sarkma yok, tepe yerinde kalır
const tombul=(d,a=.17,b=8)=>{const k='tombul '+a+' '+b+d;if(!cache.has(k)){const P=pts(d).map(([x,y])=>{const g=Math.exp(-(((y+17)/27)**2)),h=Math.max(0,Math.min(1,(y+22)/20));return[x*(1+a*g),y+b*h*Math.exp(-((x/44)**2))]});P.closed=true;cache.set(k,P)}return k};
// --- karakterler ---
const LOCK='M36 -88C52 -78 61 -52 61 -32C61 -16 57 -3 47 9C48 0 45 -5 42 -9C41 -4 38 0 34 3C41 -18 45 -48 30 -74Z';
const KF='M-55 -62C-66 -104 -38 -128 0 -128C38 -128 66 -104 55 -62C53 -58 50 -56 47 -54C46 -62 42 -72 36 -80C36 -68 33 -58 26 -50C25 -56 22 -62 18 -67C18 -58 14 -51 8 -46C7 -50 5 -53 3 -55C2 -50 -1 -47 -5 -45C-7 -51 -8 -58 -8 -65C-14 -56 -20 -51 -27 -49C-26 -58 -27 -68 -32 -78C-38 -72 -43 -64 -46 -53C-50 -55 -53 -58 -55 -62Z';
const YUZ=tombul('M-50 -52C-53 -26 -40 -3 -14 -1C-5 0 5 0 14 -1C40 -3 53 -26 50 -52C48 -82 28 -96 0 -96C-28 -96 -48 -82 -50 -52Z',.2,5);
const KURU={skin:'#ffe8dc',arm:'#ff6a84',shade:'#a3204a',arms:{
  fill:'M-9 -5C-6 -9 6 -9.5 15 -9.5C22 -10 27 -11.5 31 -11C34.5 -7 35 6 32 11C26 11.5 20 9.5 13 9C7 8.5 1 9 -4 10C-8 8 -10 0 -9 -5Z',
  edge:'M-6 -8C0 -9.8 7 -9.3 15 -9.5C22 -10 27 -11.5 31 -11C34.5 -7 35 6 32 11C26 11.5 20 9.5 13 9C9 8.7 5 8.8 1 9.6',
  hand:'M29 -6C33 -8.5 38 -8 40 -4.5C42 -1 41.5 4 38 6C35 7.5 31 6.5 29 5Z',more:['M27.5 -9.5Q30 -1 28 9.5','M12 8Q14 4 13 1']},leg:'#ffe8dc',cat:false,iris:['#35193f','#8a3d80','#ef8a8f','#ffd0b0'],hood:'#ff8da1',hatch:'#c92f55',browW:.85,eye:25.5,
 back(p,o){const c=p.c;c.save();c.transform(1,0,o.hair*.35,1,0,0);
  p.shape('M-60 -62C-66 -104 -38 -126 0 -126C38 -126 66 -104 60 -62C62 -42 72 -26 70 -6C64 -5 60 -8 58 -11C60 -2 57 6 51 10C46 8 42 4 40 0C38 7 33 11 27 13L-27 13C-33 11 -38 7 -40 0C-42 4 -46 8 -51 10C-57 6 -60 -2 -58 -11C-60 -8 -64 -5 -70 -6C-72 -26 -62 -42 -60 -62Z','#61377f');
  for(const x of[-50,-42,42,50])p.line(`M${x} -28Q${x*1.05} -12 ${x} 4`,.6,INK,.55);c.restore()},
 legs(p,o,f){for(const s of[-1,1]){const t=s<0?f.L:f.R,h=[s*16,-26+o.hip],u=t[0]+s*4;p.limb(h,[(h[0]+u)/2,(h[1]+t[1]-7)/2],[u,t[1]-8],18,this.leg,17);const d=o.turn<-.25?-1:1;p.c.save();p.c.translate(u,t[1]);p.c.scale(d*1.28,1.12);p.shape('M-9 0C-11 -10 -5 -13 1 -12C9 -11 14 -6 13 0Q2 2 -9 0Z','#fff');p.line('M-7 -4Q3 -2 12 -4',.6,INK,.6);p.c.restore()}},
 trunk:'M-24 -79C-39 -74 -49 -52 -50 -31C-50 -16 -40 -9 -22 -8C-8 -7 8 -7 22 -8C40 -9 50 -16 50 -31C49 -52 39 -74 24 -79C10 -73 -10 -73 -24 -79Z',body(p,o){p.shape(this.trunk,this.arm);{const c=p.c;c.save();p.trace(this.trunk);c.clip();c.globalAlpha=.3;c.beginPath();c.ellipse(0,-76,40,26,0,0,TAU);c.fillStyle=this.shade;c.fill();c.restore()}p.out(this.trunk);
  for(let i=0;i<5;i++)p.line(`M${-45+i*4} ${-20+i*1.6}L${-41+i*3.6} ${-38+i*4}`,.7,this.hatch,.45);
  p.line('M-23 -18C-22 -30 -19 -37 -14 -40L14 -40C19 -37 22 -30 23 -18',.8);p.line('M-49 -23Q0 -11 49 -23',.6,INK,.5);
  },neck(p,o){p.shape('M-34 -73C-20 -82 20 -82 34 -73C24 -62 8 -60 0 -61C-8 -60 -24 -62 -31 -73Z',this.hood);
  for(const s of[-1,1]){const w=o.hair*9;p.line(`M${s*8} -62Q${s*9+w*.4} -54 ${s*9+w} -47`,.9);p.oval(s*9+w,-45,2.5,2.5,'#fff',.6)}},
 head(p,o,e){p.shape(YUZ,this.skin,.8);
  const FB=YUZ,sh=F=>{const c=p.c;c.save();p.trace(FB);c.clip();c.translate(o.turn*3.5+1,6.5);p.fill(F,'#f7c3b4');c.restore()};sh(KF);
  o.kafa=YUZ;face(p,e,o);const c=p.c,T=o.turn*3.5;
  at(c,44,-82,-o.hair*1.2-.1,()=>{p.c.translate(4,-1);p.shape(LOCK,'#8b5aae',.9);p.line('M50 -52Q53 -28 48 -8',.6,INK,.5)});
  at(c,-44,-82,-o.hair*1.2+.1,()=>{p.c.translate(-4,-1);p.shape(flip(LOCK),'#8b5aae',.9);p.line('M-50 -52Q-53 -28 -48 -8',.6,INK,.5)});
  c.save();c.translate(T,0);c.transform(1,0,-o.hair*.12,1,-o.hair*8,0);
  const F=KF;
  {const g=c.createLinearGradient(0,-128,0,-46);g.addColorStop(0,'#7a469d');g.addColorStop(1,'#a273c4');p.shape(F,g,.95)}c.save();p.trace(F);c.clip();
  for(let i=0;i<9;i++){const x=-40+i*10;p.line(`M${x*.8} -76Q${x*.95} -64 ${x} -50`,.7,'#4d2769',.5)}
  p.fill('M-55 -62C-58 -84 -52 -100 -44 -108C-48 -90 -47 -72 -40 -60L-46 -53Z','#6b3a8c55');p.fill('M55 -62C58 -84 52 -100 44 -108C48 -90 47 -72 40 -60L47 -54Z','#6b3a8c55');c.restore();p.line('M-38 -100C-26 -112 -6 -114 8 -112',2.6,'#c7a0e2',.95);p.line('M16 -110Q22 -108 26 -105',2.4,'#c7a0e2',.9);
  p.line('M-10 -124Q-24 -106 -30 -82',.6,INK,.55);p.line('M12 -124Q26 -104 31 -84',.6,INK,.55);
  // antene saç ve para tokası
  at(c,0,-126,-o.hair*3,()=>p.shape('M-3 -124C-6 -136 2 -145 14 -143C7 -139 4 -132 5 -124Z','#7b4a9e',.8));
  p.oval(42,-88,10.5,10.5,'#ffd452',.95);p.line('M38.5 -90L42.5 -93.5L42.5 -82.5',1,INK,1,.85);c.restore();brows(p,e,o)}};
// erkek: dağınık kısa saç, nane kapüşonlu, şort
const MF='M-52 -44C-60 -50 -66 -52 -71 -49C-67 -58 -64 -64 -62 -70C-66 -72 -70 -72 -74 -70C-69 -83 -62 -93 -55 -100C-58 -103 -62 -104 -66 -103C-52 -116 -36 -125 -18 -127C-20 -131 -23 -134 -27 -135C-8 -139 12 -135 24 -125C30 -128 36 -130 42 -128C38 -125 37 -122 36 -119C50 -110 60 -96 62 -82C66 -82 71 -80 74 -76C68 -74 65 -70 63 -66C66 -60 69 -55 73 -51C65 -53 58 -50 52 -44C52 -54 49 -64 44 -72C42 -62 37 -53 28 -47C29 -56 28 -64 24 -70C19 -60 12 -52 3 -46C5 -54 5 -62 2 -69C-4 -58 -14 -50 -26 -46C-24 -54 -25 -62 -28 -70C-34 -61 -42 -53 -52 -44Z';
const MANGIR={...KURU,arm:'#42c4a0',hood:'#8be0c8',shade:'#0f6b52',hatch:'#15795a',iris:['#1f2a55','#2f6fa8','#7fd0e6','#d3f5f2'],browW:1.25,lash:0,
 back(p,o){const c=p.c;c.save();c.transform(1,0,o.hair*.25,1,0,0);p.shape('M-52 -64C-60 -34 -56 -10 -46 2C-42 -3 -39 -3 -35 5C-30 1 -26 2 -22 8L22 8C26 2 30 1 35 5C39 -3 42 -3 46 2C56 -10 60 -34 52 -64Z','#2f3c66');c.restore()},
 legs(p,o,f){KURU.legs.call(this,p,o,f);if(o.hip<12)for(const s of[-1,1]){const t=s<0?f.L:f.R,x=s*16,X=t[0]+s*4,y=-26+o.hip;p.limb([x,y],[x+(X-x)*.22,y+(t[1]-7-y)*.22],[x+(X-x)*.42,y+(t[1]-7-y)*.42],22,'#4b3a63',22)}},
 head(p,o,e){const c=p.c;for(const s of[-1,1]){p.oval(s*50,-32,8.5,11,this.skin,.85);p.line(s>0?'M49 -37Q55 -34 51 -27':'M-49 -37Q-55 -34 -51 -27',.6,INK,.7)}
  const FB=YUZ;p.shape(FB,this.skin,.8);
  c.save();p.trace(FB);c.clip();c.translate(o.turn*3.5+1,6.5);p.fill(MF,'#f7c3b4');c.restore();o.kafa=YUZ;face(p,e,o);
  c.save();c.translate(o.turn*3.5,0);c.transform(1,0,-o.hair*.14,1,-o.hair*9,0);const g=c.createLinearGradient(0,-134,0,-46);g.addColorStop(0,'#3a4b7e');g.addColorStop(1,'#6480bd');p.shape(MF,g,.95);
  c.save();p.trace(MF);c.clip();for(let i=0;i<8;i++)p.line(`M${-38+i*10} -80Q${-42+i*11.5} -66 ${-46+i*12.5} -50`,.7,'#25325c',.5);p.fill('M52 -44C52 -54 49 -64 44 -72C46 -88 42 -102 34 -112L80 -100L80 -40Z','#25325c55');c.restore();
  p.line('M-44 -98C-32 -112 -12 -117 4 -115',2.6,'#a9bfee',.95);p.line('M12 -113Q18 -112 23 -109',2.4,'#a9bfee',.9);p.line('M-2 -126Q-22 -108 -28 -74',.6,INK,.55);p.line('M6 -126Q22 -106 25 -76',.6,INK,.55);c.restore();brows(p,e,o)}};
const EAR='M20 -97C28 -116 42 -130 54 -130C62 -122 62 -96 56 -76Z';
const METELIK={skin:'#fffdf8',arm:'#fffdf8',shade:'#8f7aa3',iris:['#1f3f4a','#2f8a8a','#8fe0cf','#dcfbf0'],browW:.8,eye:26,arms:{
  fill:'M-9 -5C-6 -9 6 -7.5 16 -7.5C22 -8.5 29 -10 33.5 -7.5C38 -4 38 5 33.5 8C28 10 21 8.5 15 7.5C8 7 1 7.5 -4 9C-8 7 -10 0 -9 -5Z',
  edge:'M-6 -7.6C0 -8.6 8 -7.5 16 -7.5C22 -8.5 29 -10 33.5 -7.5C38 -4 38 5 33.5 8C28 10 21 8.5 15 7.5C10 7 5 7.2 1 8.4',
  more:['M30 -3L35 -3.4','M30 2.5L35 2.8']},leg:'#fffdf8',cat:true,
 back(){},
 tail(p,o){const w=o.tail,c=p.c;c.save();c.translate(-20,-28+o.hip*.25);c.rotate(-.35+w*.16);p.shape('M4 8C-22 14 -50 2 -52 -28C-53 -46 -44 -60 -32 -62C-35 -54 -31 -48 -27 -44C-24 -47 -20 -48 -17 -47C-24 -30 -16 -16 6 -12Z','#fffdf8');p.fill('M-50 -40C-49 -52 -42 -60 -32 -62C-35 -54 -31 -48 -27 -44C-34 -46 -42 -45 -50 -40Z','#c9afe0');p.out('M4 8C-22 14 -50 2 -52 -28C-53 -46 -44 -60 -32 -62C-35 -54 -31 -48 -27 -44C-24 -47 -20 -48 -17 -47C-24 -30 -16 -16 6 -12Z');c.restore()},
 legs(p,o,f){for(const s of[-1,1]){const t=s<0?f.L:f.R,h=[s*14,-24+o.hip];p.limb(h,[(h[0]+t[0])/2,(h[1]+t[1]-7)/2],[t[0],t[1]-7],16,this.leg,13);p.shape(`M${t[0]-12} ${t[1]}C${t[0]-14} ${t[1]-12} ${t[0]+14} ${t[1]-12} ${t[0]+12} ${t[1]}Q${t[0]} ${t[1]+3} ${t[0]-12} ${t[1]}Z`.replace(/(\d+\.\d{2})\d+/g,'$1'),this.foot||this.leg);for(const k of[-4,3])p.line(`M${(t[0]+k).toFixed(1)} ${(t[1]-6).toFixed(1)}L${(t[0]+k).toFixed(1)} ${(t[1]-1).toFixed(1)}`,.6)}},
 trunk:'M-24 -78C-36 -62 -41 -42 -38 -24C-34 -14 -14 -11 0 -11C14 -11 34 -14 38 -24C41 -42 36 -62 24 -78Z',body(p,o){p.shape(this.trunk,'#fffdf8');
  p.line('M-9 -26L-5 -21L-1 -27L4 -21L8 -26',.7,INK,.6);
  },neck(p,o){p.shape('M-31 -77C-18 -68 18 -68 31 -77C34 -70 32 -64 27 -61C12 -54 -12 -54 -27 -61C-32 -64 -34 -70 -31 -77Z','#ff6a84');
  at(p.c,2,-58,o.hair*2,()=>p.shape('M-4 -58L9 -58C11 -50 11 -44 9 -37L4 -41L-1 -36C-3 -44 -4 -51 -4 -58Z','#ff6a84'));p.oval(0,-59,6.5,6.5,'#ffd452',.8);p.line('M-2 -60.5L.5 -62.5L.5 -55.5',.8,INK,1,.85)},
 head(p,o,e){const c=p.c;for(const s of[-1,1])at(c,s*40,-88,(o.ear+o.hair*.6)*(s>0?1:1)*.5,()=>{p.shape(s>0?EAR:flip(EAR),s>0?'#c9afe0':'#fffdf8');p.fill(s>0?'M34 -103C40 -114 47 -120 52 -121C55 -112 54 -100 51 -88Z':flip('M34 -103C40 -114 47 -120 52 -121C55 -112 54 -100 51 -88Z'),'#ffb3c0');p.line(s>0?'M33 -103L41 -106L39 -98L48 -99L45 -91':flip('M33 -103L41 -106L39 -98L48 -99L45 -91'),.7)});
  const H=tombul('M-58 -52C-60 -60 -58 -72 -54 -78C-46 -96 -28 -104 -13 -105C-11 -111 -6 -115 0 -117C-1 -112 1 -109 3 -107C7 -111 13 -113 18 -112C15 -109 15 -106 16 -104C32 -101 47 -93 54 -78C58 -72 60 -60 58 -52L66 -47L58 -42L64 -35L55 -32L58 -24L49 -21C42 -8 24 -1 0 -1C-24 -1 -42 -8 -49 -21L-58 -24L-55 -32L-64 -35L-58 -42L-66 -47Z',.13,4);
  p.fill(H,'#fffdf8');c.save();p.trace(H);c.clip();p.fill('M14 -110C10 -84 20 -62 36 -56C52 -52 66 -62 66 -80C64 -100 40 -112 14 -110Z','#c9afe0');for(let i=0;i<6;i++)p.line(`M${-54+i*5} ${-18+i*2}L${-46+i*5} ${-30+i*2}`,.6,'#b9a9c4',.55);c.restore();p.out(H);
  o.kafa=H;face(p,e,o);brows(p,e,o);c.save();c.translate(o.turn*7,0);for(const s of[-1,1])for(const k of[0,1])p.line(`M${s*50} ${-25+k*6}L${s*66} ${-28+k*9}`,.55,INK,.7);c.restore()}};

// --- hayvanlar: hepsi Metelik'in iskeletini giyer, burada yalnız kılıf tarif edilir ---
// Sağ yarısı verilen yolu aynalayıp kapatır.
const sym=h=>{const k=h.match(/[MLC]|-?[\d.]+/g);let i=0,c='';const S=[];let q=null;const n=()=>+k[i++];while(i<k.length){if(/[MLC]/.test(k[i]))c=k[i++];if(c==='M'){q=[n(),n()];c='L'}else if(c==='L'){const e=[n(),n()];S.push([q,e]);q=e}else{const a=[n(),n()],b=[n(),n()],e=[n(),n()];S.push([q,a,b,e]);q=e}}
 const m=p=>`${-p[0]} ${p[1]}`;return h+S.reverse().map(s=>s.length>2?`C${m(s[2])} ${m(s[1])} ${m(s[0])}`:`L${m(s[0])}`).join('')+'Z'};
// Yumuşak hayvan gövdesi: ayakta yumurta, oturunca (hip arttıkça) yere yayılan armut.
const soft=hip=>{const h=Math.round(Math.max(0,hip)),k=Math.min(1,h/18),n=v=>v.toFixed(1),B=-4-h+k*4,w=52+k*8;
 return sym(`M0 -84C20 -84 ${n(33+k*2)} -78 ${n(41+k*3)} -63C${n(w+1)} ${n(-48-k*2)} ${n(w+4)} ${n(B-31+k*6)} ${n(w)} ${n(B-18+k*3)}C${n(w-6)} ${n(B-2)} ${n(w*.55)} ${n(B)} 0 ${n(B)}`)};
const PAD='#ff9fb0';
// taban: yastıklı pati, tabanı bize bakar
const sole=(p,x,y,rot,f,pad,g=1)=>{const c=p.c;c.save();c.translate(x,y);c.rotate(rot);c.scale(g,g);p.oval(0,0,14.5,15.5,f,1.05);p.oval(0,4.5,6.6,5.2,pad,0);for(const[a,b]of[[-7,-4],[0,-7.5],[7,-4]])p.oval(a,b,2.7,3.2,pad,0);c.restore()};
Object.assign(METELIK,{belly:null,pad:PAD,shape:soft,
 arms:{fill:'M-9 -8C-2 -11.5 8 -11 17 -10.4C26 -10.6 35 -9 36.5 0C35 9.5 26 11 17 10.4C8 11 0 11.5 -5 10.5C-9 8 -11 0 -9 -8Z',
  edge:'M-5 -10.4C2 -11.4 10 -10.9 17 -10.4C26 -10.6 35 -9 36.5 0C35 9.5 26 11 17 10.4C11 10.6 6 11 2 11',more:['M29.5 -4L35 -4.2','M29.5 3L35 3.2']},
 legs(p,o,f){const c=p.c,F=this.foot||this.leg;
  if(o.hip>=12){const d=(f.L[1]-f.R[1])*.035;for(const s of[-1,1]){p.limb([s*27,-15],[s*34,-15],[s*38,-10],29,this.leg,29);sole(p,s*40,-11.5,s*.28+d,F,this.pad,1.12)}return}
  for(const s of[-1,1]){const t=s<0?f.L:f.R,h=[s*22,-20+o.hip];p.limb(h,[(h[0]+t[0]+s*9)/2,(h[1]+t[1]-8)/2],[t[0]+s*9,t[1]-9],26,this.leg,25);
   c.save();c.translate(t[0]+s*10,t[1]);c.scale(1.2,1.06);p.shape('M-14 -4C-15 -13 -7 -16 0 -16C7 -16 15 -13 14 -4C12 2 -12 2 -14 -4Z',F);p.line('M-4.5 -7L-4.5 -1.5',.65);p.line('M4 -7L4 -1.5',.65);c.restore()}},
 body(p,o){const T=soft(o.hip),h=Math.round(o.hip),k=Math.min(1,h/18),B=-4-h+k*4;p.fill(T,this.skin);clip(p,T,()=>{if(this.belly)p.oval(0,B-26+k*2,37+k*7,28-k*3,this.belly,0);this.torsoFn?.(p,o,B);p.c.globalAlpha=.2;p.oval(0,-80,40,20,this.shade,0);p.c.globalAlpha=1;for(let i=0;i<4;i++)p.line(`M${-48-k*6+i*4} ${(B-13+i*2).toFixed(1)}L${-43-k*6+i*4} ${(B-27+i*2).toFixed(1)}`,.6,this.shade,.45)});p.out(T)},
 // yüzüstü: baş patilerin üstünde, arkada yuvarlak sırt ve popo
 lie(p,o,s){const c=p.c,t=performance.now()/1000,b=1+sin(t*1.8)*.018,K=this,H='M-34 0C-44 -36 -16 -72 24 -82C64 -90 100 -68 104 -36C107 -12 96 1 78 1Z';c.translate(-16,0);if(K.tailBig)c.translate(-4,0);
  if(K.tail){c.save();c.translate(90,-34);const g=K.tailLie||.9;c.scale(-g,g);c.translate(20,28);K.tail(p,{...o,hip:0});c.restore()}
  if(s.kick)for(const i of[0,1]){const a=sin(s.kick*3.4+i*2.6),x=80+i*20+a*7,y=-86+a*5+i*4;p.limb([72+i*10,-34],[84+i*12,-54],[x,y],17,K.leg,15);sole(p,x,y-6,.25+a*.3,K.foot||K.leg,K.pad,.8)}
  c.save();c.scale(1,b);K.humpBack?.(p);p.fill(H,K.skin);clip(p,H,()=>{K.hump?.(p);c.globalAlpha=.2;p.oval(40,8,70,16,K.shade,0);c.globalAlpha=1;for(let i=0;i<4;i++)p.line(`M${70+i*5} ${-34+i*4}L${76+i*5} ${-46+i*4}`,.6,K.shade,.45)});p.out(H);
  p.line('M54 -4C46 -24 60 -42 80 -38',.85,INK,.85);c.restore();
  if(!s.kick)sole(p,88,-11,.5,K.foot||K.leg,K.pad,.88);
  c.save();c.translate(-8,-74+s.hy);c.rotate(s.hr);c.scale(1.12,1.12);K.back(p,o);K.head(p,o,s.e);c.restore();
  for(const q of[-1,1]){c.save();c.translate(-8+q*29,-7);p.shape('M-17 0C-18 -9 -9 -12 0 -12C9 -12 18 -9 17 0C16 8 -16 8 -17 0Z',K.leg);p.line('M-5 0L-5 5',.65);p.line('M5 0L5 5',.65);c.restore()}}});
const both=(p,d,f,w)=>{p.shape(d,f,w);p.shape(flip(d),f,w)},clip=(p,d,f)=>{p.c.save();p.c.clip(p.yol(d));f();p.c.restore()};
const coin=(p,x,y,r)=>{p.oval(x,y,r,r,'#ffd452',.8);p.line(`M${x-r*.3} ${y-r*.25}L${x+r*.08} ${y-r*.55}L${x+r*.08} ${y+r*.55}`,.8,INK,1,.85)};
// boyunluklar
const WEAR={
 scarf(p,o,f){p.shape('M-31 -77C-18 -68 18 -68 31 -77C34 -70 32 -64 27 -61C12 -54 -12 -54 -27 -61C-32 -64 -34 -70 -31 -77Z',f);at(p.c,2,-58,o.hair*2,()=>p.shape('M-4 -58L9 -58C11 -50 11 -44 9 -37L4 -41L-1 -36C-3 -44 -4 -51 -4 -58Z',f));coin(p,0,-59,6.5)},
 collar(p,o,f){p.shape('M-30 -76C-16 -67 16 -67 30 -76C33 -72 32 -68 28 -66C12 -58 -12 -58 -28 -66C-32 -68 -33 -72 -30 -76Z',f,.9);at(p.c,0,-62,o.hair*2.4,()=>coin(p,0,-53,8))},
 bow(p,o,f){at(p.c,0,-62,o.hair,()=>{both(p,'M3 -62C10 -72 20 -74 25 -70C27 -64 27 -56 24 -51C18 -50 9 -54 3 -62Z',f,.9);p.line('M8 -62L16 -64',.6,INK,.6);p.line('M-8 -62L-16 -64',.6,INK,.6);coin(p,0,-62,6.5)})},
 kerchief(p,o,f){p.shape('M-31 -77C-16 -69 16 -69 31 -77C33 -70 31 -66 27 -64C18 -52 8 -44 1 -39C-8 -45 -19 -53 -27 -64C-31 -66 -33 -70 -31 -77Z',f);p.line('M-26 -66Q0 -56 26 -66',.6,INK,.55);for(const q of[[-11,-56],[9,-57],[0,-48]])p.oval(q[0],q[1],1.8,1.8,'#fff',0)}};
// k: renk(ana, koyu, açık), baş, kulak, burun, desen, kuyruk, boyunluk
const fur=k=>({...METELIK,skin:k.fur,arm:k.limb||k.fur,leg:k.limb||k.fur,torso:k.fur,foot:k.foot,shade:k.dark,iris:k.iris,eye:k.eye||26,ey:k.ey,lid:k.lid,mz:k.mz,dis:k.dis,lash:k.lash,shut:k.shut,tall:k.tall,browW:k.browW||.95,
 nose:k.nose,under:k.under,tail:k.tail?(p,o)=>{const c=p.c;c.save();c.translate(-20,-28+o.hip*.25);c.rotate(-.2+o.tail*(k.wag||.12));k.tail(p,o);c.restore()}:null,
 belly:k.belly,pad:k.pad||PAD,torsoFn:k.torso,tailLie:k.tailLie,hump:k.hump,humpBack:k.humpBack,
 neck(p,o){WEAR[k.wear[0]](p,o,k.wear[1])},
 head(p,o,e){const c=p.c,H=k.yuz||(k.yuz=tombul(k.head,k.yanak??.17,k.cene??5)),T=o.turn*3;k.behind?.(p,o);
  if(!k.earFront)k.ears(p,o);p.fill(H,k.fur);clip(p,H,()=>{k.mark?.(p,o);for(let i=0;i<6;i++)p.line(`M${-54+i*5} ${-18+i*2}L${-46+i*5} ${-30+i*2}`,.6,k.dark,.5);p.line('M-36 -90C-24 -99 -10 -101 0 -100',2.3,'#fff',k.gloss??.4)});p.out(H);
  o.kafa=H;face(p,e,o);brows(p,e,o);if(k.earFront)k.ears(p,o);c.save();c.translate(T,0);k.top?.(p,o);c.restore()}});
// kulak: sağ yol, iç yol, dönme noktası, savrulma payı
const ears=(d,inn,f,inf,px,py,g=.6)=>(p,o)=>{for(const s of[-1,1])at(p.c,s*px,py,o.ear*s*.5+o.hair*g,()=>{p.shape(s>0?d:flip(d),f);if(inn)p.fill(s>0?inn:flip(inn),inf)})};
const nose=(w,y,f=INK)=>(p,o)=>{p.c.save();p.c.translate(o.turn*4,y);p.c.scale(w,w);p.fill('M-6 -3C-4 -6 4 -6 6 -3C6 1 2 4 0 4C-2 4 -6 1 -6 -3Z',f);p.oval(-1.8,-2.6,1.7,1,'#ffffffb0',0);p.c.restore()};
const muzzle=(y,a,b,f)=>(p,o)=>p.oval(o.turn*3,y,a,b,f,0);
const ROUND=sym('M0 -105C33 -105 57 -84 62 -57C66 -30 44 -1 0 -1');
const DOGE=sym('M0 -106C32 -106 50 -92 55 -72C58 -62 60 -53 59 -45L66 -39L59 -34L63 -26L54 -22C45 -8 24 -1 0 -1');
const PAPEL=fur({fur:'#ffc46b',dark:'#b5651f',belly:'#fff3dc',foot:'#fff3dc',iris:['#3b1f1a','#8a4a1f','#f0a24a','#ffe0a0'],head:DOGE,wear:['collar','#3fb8b0'],mz:[1,1],wag:.42,
 mark(p,o){p.c.translate(o.turn*4,0);p.fill(sym('M0 -108C7 -96 8 -76 11 -62C16 -46 40 -40 44 -22C40 0 14 0 0 0'),'#fff3dc');for(const s of[-1,1])p.oval(s*25,-62,6.5,4.5,'#fff3dc',0,s*.2)},nose:nose(1.15,-20),
 earFront:1,ears:ears('M29 -99C44 -113 66 -106 73 -84C79 -63 77 -45 67 -38C56 -37 50 -51 49 -66C47 -79 40 -90 29 -99Z','M53 -62C54 -50 59 -42 66 -41C74 -47 75 -60 71 -76C70 -62 64 -56 53 -62Z','#e08f3c','#b9682499',38,-98,1.6),
 tail(p){p.shape('M8 6C-14 14 -40 4 -44 -18C-47 -38 -32 -52 -16 -48C-2 -44 0 -28 -10 -23C-16 -20 -22 -24 -21 -30C-28 -24 -22 -10 6 -14Z','#ffc46b');p.fill('M-41 -30C-38 -44 -28 -50 -16 -48C-4 -45 -1 -32 -8 -25C-12 -36 -26 -42 -41 -30Z','#fff3dc');p.line('M-21 -30C-20 -36 -12 -36 -10 -31',.7,INK,.8)},
 top(p,o){at(p.c,0,-104,-o.hair*2,()=>p.shape('M-9 -103C-10 -112 -4 -118 3 -119C2 -115 3 -112 5 -110C8 -113 12 -114 16 -113C12 -110 11 -106 10 -103Z','#ffc46b',.8));p.fill('M-8 -102L9 -102L8 -98L-7 -98Z','#fff3dc')}});
const KUMBARA=fur({lash:0,fur:'#a9663f',dark:'#5c2f1b',belly:'#f0cfa0',iris:['#2d1a16','#6a3a24','#c98a4a','#f5d59a'],head:ROUND,wear:['bow','#f25f5c'],mz:[0,1],under:muzzle(-15,19,13,'#f5dcb4'),nose:nose(1.25,-21),bellyD:sym('M0 -58C20 -58 30 -42 28 -24C24 -12 10 -10 0 -10'),
 ears:ears('M26 -98C24 -114 36 -124 48 -120C62 -116 67 -101 58 -88C50 -80 36 -84 26 -98Z','M38 -100C38 -110 44 -114 50 -111C57 -107 58 -99 53 -93C47 -90 41 -93 38 -100Z','#a9663f','#f0a68c',42,-92,.35),
 tail(p){p.oval(-22,8,11,10,'#a9663f',1)},top(p){p.line('M-6 -104Q-4 -111 1 -114',1);p.line('M3 -104Q5 -109 9 -111',.9)}});
const PD='#5d4a70';
const LIRA=fur({shut:'#fffdf8',fur:'#fffdf8',limb:PD,pad:'#c9b5dc',dark:'#8f7aa3',iris:['#1d1a33','#43407a','#8f9ae0','#e0e6ff'],head:ROUND,wear:['collar','#8bcf6a'],nose:nose(1.05,-21),eye:25.5,browW:.7,gloss:0,
 under(p,o){for(const s of[-1,1]){const d='M12 -41C15 -54 30 -55 38 -46C46 -36 46 -20 38 -15C28 -11 10 -26 12 -41Z';p.fill(s>0?d:flip(d),PD)}},
 torso(p){p.fill(sym('M0 -90L60 -90C60 -66 54 -48 44 -44C30 -56 14 -60 0 -60'),PD)},hump(p){p.fill('M-60 10L-60 -90L26 -90C46 -66 50 -30 40 10Z',PD)},
 ears:ears('M26 -98C24 -114 36 -125 49 -121C63 -116 67 -101 58 -88C50 -80 36 -84 26 -98Z','M40 -100C40 -109 46 -112 51 -109C57 -105 57 -98 53 -94C47 -92 42 -94 40 -100Z',PD,'#7d6893',42,-92,.35),
 tail(p){p.oval(-22,8,10,9,'#fffdf8',1)},
 top(p,o){at(p.c,0,-104,-o.hair*3,()=>{p.line('M0 -103Q-2 -112 1 -119',1.3);p.shape('M1 -118C4 -130 16 -133 24 -128C20 -118 10 -114 1 -118Z','#8bcf6a',.85);p.shape('M1 -118C-4 -127 -14 -128 -20 -122C-15 -114 -6 -113 1 -118Z','#a9e088',.85);p.line('M5 -119Q12 -124 18 -126',.6,INK,.5)})}});
const ZIRNIK=fur({lash:0,tall:1.13,fur:'#a99bb8',dark:'#5b4a70',belly:'#efe4e6',foot:'#5f4d75',pad:'#8f7cab',iris:['#2a1f3a','#5c4a8a','#b79be0','#efdcff'],head:sym('M0 -106C30 -106 49 -90 53 -67C56 -52 57 -42 54 -31C49 -9 27 1 0 1'),wear:['kerchief','#4fae6e'],mz:[3,1.08],eye:25,browW:1.3,
 mark(p,o){p.oval(o.turn*6,-9,35,19,'#f6ecea',0);},nose(p,o){for(const s of[-1,1])p.oval(o.turn*4+s*9,-20.5,2.1,2.7,INK,0,s*.3)},
 ears:ears('M18 -96C16 -122 24 -150 40 -160C54 -148 58 -118 46 -90C38 -82 24 -84 18 -96Z','M27 -100C26 -122 31 -140 39 -149C47 -138 49 -116 41 -96C36 -91 30 -93 27 -100Z','#a99bb8','#ffb9c4',32,-92,1.3),
 tail(p,o){p.limb([2,4],[-30,6],[-38,-18],6,'#a99bb8',5);p.shape('M-34 -16C-42 -14 -50 -22 -50 -34C-48 -40 -44 -44 -40 -46C-40 -42 -37 -40 -34 -40C-28 -34 -28 -22 -34 -16Z','#5f4d75',.9)},
 top(p,o){at(p.c,0,-100,-o.hair*1.4,()=>{p.shape('M-20 -98C-26 -110 -20 -122 -8 -126C-9 -122 -7 -119 -5 -118C-1 -124 8 -128 16 -126C12 -122 12 -118 13 -116C18 -118 23 -117 26 -114C20 -110 20 -102 14 -94C12 -88 8 -84 5 -80C4 -85 2 -88 -1 -90C-3 -85 -7 -82 -11 -80C-10 -88 -16 -92 -20 -98Z','#5f4d75',.95);p.line('M-10 -114Q-8 -102 -3 -96',.7,'#8f7cab',.8);p.line('M6 -116Q6 -104 3 -96',.7,'#8f7cab',.8)})}});
const KESE=fur({lash:0,tall:1.05,fur:'#dfa878',dark:'#8a5632',belly:'#f3cfa3',foot:'#96644a',iris:['#2d1a16','#5d3423','#a8683a','#e8bd8a'],head:sym('M0 -102C28 -102 47 -91 55 -72C62 -57 68 -42 63 -27C55 -7 30 0 0 0'),wear:['scarf','#5b8def'],lid:1,mz:[4,1],eye:31,browW:.9,
 under(p,o){p.fill(sym('M0 -47C13 -47 18 -36 20 -24C22 -10 13 -3 0 -3').replace(/$/,''),'#96644a')},nose(p,o){for(const s of[-1,1])p.line(s>0?'M5 -36Q9 -37 10 -32':'M-5 -36Q-9 -37 -10 -32',1.3);p.line('M0 -29L0 -10',.9)},
 ears:ears('M34 -90C32 -102 40 -110 49 -107C58 -104 61 -94 55 -84C48 -78 38 -82 34 -90Z','M41 -91C41 -98 45 -101 50 -99C54 -96 54 -91 51 -88C47 -86 43 -87 41 -91Z','#dfa878','#96644a',45,-86,.35),
 top(p,o){at(p.c,0,-102,-o.hair*.8,()=>{p.oval(2,-107,17,5.5,'#e8a92e',.9);p.oval(0,-114,17,5.5,'#ffd452',.9);p.oval(3,-121,17,5.5,'#e8a92e',.9);p.oval(1,-127,17,5.5,'#ffd452',.9);p.line('M-9 -127.5Q1 -131 11 -127.5',.7,'#fff',.9)})}});
const SPIKE='#3c8f63';
const FLORIN=fur({tailLie:.62,lash:0,fur:'#7fcf7a',dark:'#2f7a4f',belly:'#fdf3bf',iris:['#1c3324','#2f7a4f','#b6d85a','#f6ffb0'],head:sym('M0 -88C6 -98 14 -108 28 -108C42 -108 50 -98 51 -84C53 -72 52 -62 56 -50C66 -44 68 -28 60 -16C50 -3 26 0 0 0'),wear:['bow','#8a5cc9'],mz:[1,1.4],dis:1,eye:26,ey:-17,
 behind(p){for(const[x,y,z]of[[0,-96,1.25],[-56,-74,.85],[56,-74,.85],[-61,-50,.7],[61,-50,.7]]){p.c.save();p.c.translate(x,y);p.c.scale(z,z);p.shape(x?(x>0?'M-8 -12L14 -6L-6 12Z':'M8 -12L-14 -6L6 12Z'):'M-11 8L0 -18L11 8Z',SPIKE,.9);p.c.restore()}},
 mark(p,o){p.fill(sym('M0 -36C30 -38 58 -40 72 -26L72 4L0 4'),'#c8ec9e');p.oval(-30,-94,4,3,SPIKE,0);p.oval(36,-90,3,2.4,SPIKE,0)},ears(){},
 nose(p,o){for(const s of[-1,1])p.oval(o.turn*4+s*8,-28,2,2.6,INK,0,s*.4);},
 torso(p,o,B){for(let i=0;i<4;i++)p.line(`M-27 ${(B-40+i*10).toFixed(1)}Q0 ${(B-34+i*10).toFixed(1)} 27 ${(B-40+i*10).toFixed(1)}`,.6,'#c9a94a',.8)},humpBack(p){for(const[x,y,a]of[[46,-76,.1],[68,-69,.5],[86,-54,.95]]){p.c.save();p.c.translate(x,y);p.c.rotate(a);p.shape('M-9 6L0 -13L9 6Z',SPIKE,.85);p.c.restore()}},wag:.1,
 tail(p){p.shape('M10 14C-20 24 -52 18 -66 -6C-52 -2 -40 -4 -30 -12C-20 -18 -6 -18 8 -14Z','#7fcf7a');for(const[x,y]of[[-48,-3],[-33,-11],[-17,-16]])p.shape(`M${x-7} ${y+2}L${x-3} ${y-11}L${x+7} ${y-3}Z`,SPIKE,.8)}});
const BAKIR=fur({lash:0,fur:'#a5d65a',dark:'#5a8a2e',belly:'#fbf6c9',iris:['#33230f','#a8641a','#ffb52e','#fff0a0'],head:sym('M0 -78C4 -80 6 -84 8 -90C12 -106 44 -108 50 -88C52 -80 52 -74 56 -64C66 -44 64 -22 52 -11C40 -2 20 0 0 0'),wear:['scarf','#ff8a5c'],mz:[-2,1.5],eye:29,ey:-29,browW:.8,
 mark(p,o){p.fill(sym('M0 -16C24 -18 44 -24 66 -30L66 6L0 6'),'#fbf6c9');p.oval(-2,-68,5,3.4,'#7fb53c',0);p.oval(11,-61,3.4,2.4,'#7fb53c',0)},ears(){},
 nose(p,o){for(const s of[-1,1])p.oval(o.turn*4+s*4.5,-37,1.5,1.9,INK,0)},tail:null,
 torso(p){}});
const LOOKS={kuru:KURU,mangir:MANGIR,metelik:METELIK,papel:PAPEL,kumbara:KUMBARA,lira:LIRA,zirnik:ZIRNIK,kese:KESE,florin:FLORIN,bakir:BAKIR};
// --- hareketler: her an için hedef duruş ---
const rest=()=>({x:0,y:0,hip:0,rot:0,sx:1,sy:1,hr:0,hy:0,turn:0,lh:[-47,-26],rh:[47,-26],lf:[-13,0],rf:[13,0],e:'open',tear:0,talk:0});
const ACTS={
 idle(t,q){const b=sin(t*2.1);q.sy=1+b*.012;q.sx=1-b*.008;q.hy=b*1.2;q.hr=sin(t*.7)*.035;q.lh[1]+=b;q.rh[1]+=b},
 wave(t,q){const p=t%2.2,k=p<1.1?(1-cos(p/1.1*TAU*2))/2:0;q.sy=1+sin(t*2.1)*.006;{const g=mix(-1.02,-.42,k);q.rh=[31+cos(g)*34,-56+sin(g)*34]};q.e='happy';q.mouth='laugh';q.talk=.1},
 walk(t,q,c){const f=t*10.5,d=c.dir;q.lf=[-9+sin(f)*13*d,-Math.max(0,cos(f))*10];q.rf=[9-sin(f)*13*d,-Math.max(0,-cos(f))*10];q.y=-abs(sin(f))*4;q.rot=d*.05+sin(f)*.03;q.hr=-sin(f)*.05;q.turn=d;q.lh=[-48-sin(f)*7*d,-28];q.rh=[48+sin(f)*7*d,-28]},
 // zıplamadan önce yaylanma
 crouch(t,q){const k=Math.min(1,t/.12);q.fast=1;q.sy=1-.17*k;q.sx=1+.12*k;q.hip=10*k;q.hy=5*k;q.lh=[-54,-22];q.rh=[54,-22];q.e='open';q.look=[0,-2]},
 air(t,q,c){q.lh=[-56,-84+sin(t*22)*4];q.rh=[56,-84-sin(t*22)*4];q.lf=[-13,-2];q.rf=[13,-7];q.e=c.vy>500?'wow':'happy';q.sy=1.05;q.sx=.96},
 held(t,q,c){const s=sin(t*9);q.lh=[-50+s*5,-90];q.rh=[50+s*5,-90];q.lf=[-10+s*8,5];q.rf=[10+s*8,5];q.rot=c.lean;q.e=abs(c.lean)>.12?'squint':'wow';q.sy=1.04;q.sx=.97},
 land(t,q){const k=Math.exp(-t*9)*cos(t*20);q.sy=1-.26*k;q.sx=1+.2*k;q.hip=9*k;q.hy=5*k;q.lh=[-60,-42];q.rh=[60,-42];q.e='happy'},
 pat(t,q){const T=.36,n=Math.floor(t/T),p=(t%T)/T,h=p<.45?1-Math.pow(p/.45,2.6):Math.sin((p-.45)/.55*Math.PI/2),a=n%2;q.hip=17;q.lf=[-24,0];q.rf=[24,0];q.rot=(a?-.07:.07)*(1-h*.6);const up=[27,-92],dn=[24,-17],k=(s,z)=>[s*mix(dn[0],up[0],z),mix(dn[1],up[1],z)];q.lh=k(-1,a?h:.82);q.rh=k(1,a?.82:h);q.hr=(1-h)*(a?.07:-.07);q.hy=(1-h)*5;q.sy=1-(1-h)*.04;q.e=p>.36&&p<.62?'squint':'angry';q.mouth='pout';q.talk=n%4<2?1:0;q.mark=1;q.hit=p>.4&&p<.56?n+1:0;q.side=a?-1:1;q.fast=1;q.fume=1},
 joy(t,q){const f=t*7.2,u=abs(sin(f));q.y=-u*27;q.sy=u<.2?.9:1.03;q.sx=u<.2?1.07:.98;q.lh=[-47,-91-u*4];q.rh=[47,-91-u*4];q.lf=[-13,u*-4];q.rf=[13,u*-8];q.e=t%2.6<1.3?'sparkle':'happy';q.hr=sin(f)*.06;q.talk=u;q.spark=1},
 sad(t,q){const b=sin(t*1.6);q.hr=.1;q.hy=5+b;q.lh=[-22,-30];q.rh=[22,-30];q.e='worry';q.tear=.5+.5*sin(t*2);q.sy=.97},
 think(t,q){ACTS.idle(t,q);const b=sin(t*1.3);q.rh=[9,-77+b*1.2];q.lh=[-14,-36];q.hr=.075+b*.02;q.turn=.45;q.e='open';q.mouth='smirk';q.look=[1.1,-1.9+b*.3];q.ask=1},
 nod(t,q){ACTS.idle(t,q);const f=Math.max(0,sin(t*9.5));q.hy=f*7;q.hr=0;q.lh=[-40,-24];q.rh=[40,-24];q.e=t%1.9>1?'happy':'open';q.mouth='smile'},
 hmm(t,q){const b=sin(t*1.6);q.sy=1+b*.008;q.rh=[9,-77+b];q.lh=[-14,-36];q.hr=-.07+b*.02;q.turn=.3;q.e='smug';q.mouth='pout';q.look=[1.2*sin(t*.9),.4];q.dots=t},
 worry(t,q){const b=sin(t*1.9),k=sin(t*17)*.6;q.sy=.985+b*.008;q.lh=[-8+k,-44];q.rh=[8+k,-44];q.hr=.05*b;q.hy=3;q.e='worry';q.mouth='wavy';q.tear=.8;q.look=[1.3*sin(t*.8),-.4]},
 shock(t,q){const j=t<.4?-abs(sin(t/.4*Math.PI))*22:0,k=sin(t*46)*Math.max(.25,1-t*.5);q.y=j;q.x=k*1.8;q.lh=[-27,-86];q.rh=[27,-86];q.lf=[-15,0];q.rf=[15,0];q.e='wow';q.mouth='o';q.hr=k*.02;q.sy=t<.4?1.06:1;q.hy=-1;q.fast=t<.5?1:0;q.bang=t<1.1?1:0},
 // sendeler, sırtüstü devrilir, ağzından hayaleti çıkar
 faint(t,q){if(t<.95){const w=sin(t*11);q.e=t<.5?'wow':'out';q.mouth='o';q.lh=[-46,-70];q.rh=[46,-70];q.rot=w*.1*(1-t*.3)+(t>.5?.08:0);q.lf=[-13,0];q.rf=[13,-Math.max(0,w)*8];return}
  const p=Math.min(1,(t-.95)/.38),e=p*p,d=Math.max(0,t-1.33),h=Math.exp(-d*7)*abs(sin(d*15))*.13;q.fast=1;q.rot=-1.52*e+h;q.x=86*e;q.y=-60*e-h*40;q.lh=[-44,-74];q.rh=[42,-40];q.lf=[-15,-3];q.rf=[17,d>0?-2-h*50:-10];q.hr=-.1*e;q.e='out';q.mouth=d>0?'o':'wavy';q.ghost=Math.max(0,t-1.75)+.001},
 write(t,q){const w=sin(t*13)*(sin(t*1.7)>-.55?1:0);q.lh=[-13,-37];q.rh=[15+w*2.6,-39+abs(w)*1.6];q.hr=.05+sin(t*1.7)*.02;q.hy=2;q.turn=.15;q.e=t%6>4.7?'happy':'open';q.mouth='tiny';q.look=[.4+sin(t*1.7)*.8,2.2];q.book=1},
 sit(t,q,c){const s=sin(t*3);q.hip=23;q.lf=[-15,16+s*5];q.rf=[15,16-s*5];if(LOOKS[c.look].cat){q.lh=[-13,-37];q.rh=[13,-37]}else{q.lh=[-45,-24];q.rh=[45,-24]}q.hr=sin(t*1.5)*.06;q.e=t%7>4.6?'wink':'open'},
 // kenara iki eliyle asılı: ayaklar çırpınır, arada bir el kayar
 hang(t,q){const f=t*17,s=sin(f),k=t>.55&&t<.85?sin((t-.55)/.3*Math.PI):0;q.fast=1;q.lh=[-45,-90];q.rh=[45,-90+k*22];q.lf=[-12+s*10,-4-Math.max(0,s)*17];q.rf=[12+s*10,-4-Math.max(0,-s)*17];q.rot=sin(t*6.5)*.06+k*.1;q.hr=-q.rot*.7;q.hy=-3;q.sy=1.06;q.sx=.96;q.e=k>.2?'wow':t%.9<.5?'wow':'squint';q.mouth=k>.2?'o':'wavy';q.tear=.9;q.look=[0,-1.5]},
 // c.k 0-1: eller kenarda kalır, gövde yükselir; ayaklar duvarı iter, sonda bir ayak yukarı atılır
 climb(t,q,c){const k=c.k||0,s=sin(t*24),y=Math.min(-18,-90*(1-k));q.fast=1;q.lh=[-46-k*6,y];q.rh=[46+k*6,y];q.lf=[-13+s*5,-6-Math.max(0,s)*20*(1-k*.6)];q.rf=k>.62?[30,-26*(1-(k-.62)/.38)]:[13+s*5,-6-Math.max(0,-s)*20];q.rot=s*.035-(k>.62?.1*(1-k)*2.6:0);q.hy=3*abs(s);q.sy=.96+abs(s)*.07;q.e='squint';q.mouth='pout';q.tear=.7},
 // oturur, alnını siler, derin bir oh çeker
 ohh(t,q,c){const n=Math.max(0,t-.95),b=sin(Math.min(1,n/1.1)*Math.PI);q.hip=23;q.lf=[-15,16];q.rf=[15,16];const P=LOOKS[c.look].cat;q.lh=P?[-13,-37]:[-45,-24];if(t<.95){const w=sin(t*13);q.rh=[24+w*7,-88];q.e=t<.4?'worry':'squint';q.mouth='wavy';q.tear=.9;q.hr=.05;q.sy=1+sin(t*15)*.02}else{q.rh=P?[13,-37]:[45,-24];q.sy=1.03-b*.07;q.sx=.99+b*.05;q.hy=b*6;q.hr=-.05+b*.09;q.e='happy';q.mouth=n<1.1?'o':'smile';q.of=n<1?1:0}},
 // yüzüstü yatar, ayaklarını sallar
 lie(t,q){const b=sin(t*1.8);q.lie=1;q.hr=.04+b*.03;q.hy=62+b*.8;q.e=t%8>5.5?'happy':t%8>3?'smug':'open';q.kick=t},
 sleep(t,q,c){const b=sin(t*1.5);if(LOOKS[c.look].cat){q.lie=1;q.hr=.05+b*.012;q.hy=64+b*.9;q.e='sleep';q.zzz=1;return}q.hip=23;q.lf=[-15,15];q.rf=[15,15];q.lh=[-26,-26];q.rh=[26,-26];q.hr=.15+b*.02;q.hy=6+b*2;q.sy=1+b*.015;q.e='sleep';q.zzz=1}};
const BAS=1.2,GX=.93,GY=.82;
const all=new Set();let last=0;
class C{
 constructor(cv,look='kuru',act='idle',o={}){this.cv=cv;this.look=look;this.act=act;this.o=o;this.t=o.t||0;this.x=cv.getContext('2d');this.p=new Pen(this.x);this.s=null;this.v={};this.hair=0;this.hv=0;this.dir=1;this.vy=0;this.lean=0;this.acc=0;this.blink=2;this.fx=[];this.look_=[0,0];all.add(this)}
 set(a){if(a!==this.act){this.act=a;this.t=0;this.lastHit=0}}
 step(dt){this.t+=dt;const q=rest();ACTS[this.act](this.t,q,this);{const m=this.mood;if(m&&['idle','walk','sit','lie','land','air','crouch'].includes(this.act)&&q.e!=='wow'){if(m==='worry'||m==='bad'){q.e='worry';q.mouth=m==='bad'?'pout':'wavy';q.talk=0;if(m==='bad'){q.hr+=.06;q.hy+=2;q.tear=.35+.35*sin(this.t*1.6)}}else if(m==='good'&&this.act==='idle'&&this.t%7>5)q.e='happy',q.mouth='smile'}}
  if(this.o.face)q.e=this.o.face,q.mouth=undefined,q.tear=0;if(this.o.still){Object.assign(q,rest(),{e:'happy',talk:.7,lh:[-30,-20],rh:[30,-20]})}const s=this.s||(this.s=structuredClone(q)),k=1-Math.exp(-dt*(q.fast?42:15));
  const pv=s.hr+s.rot;for(const n of['x','y','hip','rot','sx','sy','hr','hy','turn','tear','talk'])s[n]=mix(s[n],q[n],n==='sy'||n==='sx'||n==='y'?1-Math.exp(-dt*32):k);for(const n of['lh','rh','lf','rf'])for(const i of[0,1])s[n][i]=mix(s[n][i],q[n][i],k);
  {const l=q.look||[0,0];for(const i of[0,1])this.look_[i]=mix(this.look_[i],l[i],k)}s.e=q.e;s.mouth=q.mouth;s.fume=q.fume;s.lie=q.lie;s.kick=q.kick;s.mark=q.mark;s.ask=q.ask;s.book=q.book;s.dots=q.dots;s.bang=q.bang;s.ghost=q.ghost;s.zzz=q.zzz;s.spark=q.spark;s.of=q.of;
  // saç, kulak ve ipler: yaylı gecikme
  const push=this.acc-(s.hr+s.rot-pv)/Math.max(dt,.004)*.09;this.hv+=(-this.hair*120-this.hv*9+push*60)*dt;this.hair=Math.max(-.32,Math.min(.32,this.hair+this.hv*dt));
  {const v=(s.y+s.hip*1.4-(s.sy-1)*70),w=(v-(this.pj??v))/Math.max(dt,.004);this.pj=v;this.jv=(this.jv||0)+(-(this.jl||0)*210-(this.jv||0)*8.5-w*.9)*dt;this.jl=Math.max(-.11,Math.min(.11,(this.jl||0)+this.jv*dt*.11))}
  this.blink-=dt;if(this.blink<-.13)this.blink=1.6+Math.random()*3;
  if(q.hit&&q.hit!==this.lastHit){this.lastHit=q.hit;this.o.onHit?.(q.side);this.fx.push({k:'hit',x:q.side*24,y:-10,t:0})}
  this.ft=(this.ft||0)-dt;if(this.ft<0){if(s.fume){this.fx.push({k:'puff',x:-66,y:-132,d:-1,t:0},{k:'puff',x:66,y:-140,d:1,t:0});this.ft=.62}if(s.spark){this.fx.push({k:'star',x:(Math.random()-.5)*150,y:-90-Math.random()*90,t:0});this.ft=.13}if(s.of){this.fx.push({k:'puff',x:34,y:-96,d:1,t:0});this.ft=.42}if(s.zzz){this.fx.push({k:'z',x:44,y:-140,t:0});this.ft=.95}}
  this.fx=this.fx.filter(f=>(f.t+=dt)<(f.k==='z'?2:f.k==='hit'?.24:.6))}
 lieDown(c,p,K,o,s){if(K.lie)return K.lie(p,o,s);const k=s.kick||0;c.translate(-10,0);
  for(const [i,z] of[[0,0],[1,1]]){const a=sin(k*3.2+i*2.4),F=[80+i*17+a*4,-50-a*7+i*5];p.limb([72+i*8,-18],[80+i*12,-32],F,18,K.leg,17);c.save();c.translate(F[0],F[1]);c.rotate(-2.6+a*.25);p.shape('M-9 0C-11 -10 -5 -13 1 -12C9 -11 14 -6 13 0Q2 2 -9 0Z',K.cat?K.leg:'#fff');c.restore()}
  p.shape('M-14 -50C18 -64 58 -60 80 -42C96 -28 94 -4 78 0L-22 0Z',K.torso||K.arm);p.line('M56 -38Q66 -22 60 -2',.7,INK,.5);for(let i=0;i<4;i++)p.line(`M${30+i*6} -3L${38+i*6} -14`,.6,K.shade,.4);
  const h=fn=>{c.save();c.translate(-14,-74+s.hy);c.rotate(s.hr);c.scale(1.12,1.12);if(!K.cat)c.scale(1.13,.94);fn();c.restore()};h(()=>K.back(p,o));h(()=>K.head(p,o,s.e));
  for(const q of[-1,1]){c.save();c.translate(-14+q*38,1);c.rotate(q*-1.95+(q<0?Math.PI:0));c.scale(.82,q<0?-1.12:1.12);p.shape(K.arms.fill,K.arm,1.1);if(K.arms.hand)p.shape(K.arms.hand,K.skin,.9);c.restore()}}
 draw(){const cv=this.cv,w=cv.clientWidth,h=cv.clientHeight;if(!w)return;const d=Math.min(2,devicePixelRatio||1);if(cv.width!==Math.round(w*d)||cv.height!==Math.round(h*d)){cv.width=Math.round(w*d);cv.height=Math.round(h*d)}
  const c=this.x,s=this.s,p=this.p,K=LOOKS[this.look],u=h/((this.o.view||246)*(this.o.face||this.o.still?1.13:K.tall||1));c.setTransform(d,0,0,d,0,0);c.clearRect(0,0,w,h);c.translate(w/2,h*(this.o.foot??.9));c.scale(u,u);
  p.lw=Math.min(4.2,Math.max(2.7,1.5/u));p.seed=still?0:Math.floor(performance.now()/170)%3;
  const jl=still?0:this.jl||0,o={zip:jl*38,turn:s.turn,hair:this.hair,hip:s.hip,blink:this.blink<0,lookX:this.look_[0],lookY:this.look_[1],mouth:s.mouth,talk:s.talk,tear:s.tear,cat:K.cat,ey:K.ey||0,lid:K.lid,mz:K.mz,dis:K.dis,nose:K.nose,under:K.under,eye:K.eye,iris:K.iris,browW:K.browW,lash:K.lash,shut:K.shut,tail:sin(performance.now()/420)+this.hair*3,ear:sin(performance.now()/1900)>.93?.12:0};
  const f={L:s.lf,R:s.rf},hand=(q,sd,low)=>()=>{
   // Kol gövdenin devamıdır: kökü açık çizilir, omuzda çizgi yoktur, dolgu gövde çizgisini örter.
   const X=sd*(K.cat?37:36),Y=K.cat?-55:-56,ox=q[0]*sd,dx=q[0]+sd*(ox>24?Math.min(9,(ox-24)*.7):0)-X,dy=q[1]-(q[1]<-60?(-60-q[1])*.55+4:0)-Y,k=Math.max(.82,Math.min(q[1]<-60?1.3:1.04,Math.hypot(dx,dy)/33)),A=K.arms;
   const kk=1.24;c.save();c.translate(X,Y);c.rotate(Math.atan2(dy,dx));c.scale(k,-sd*kk);
   if(low){c.save();c.translate(1,-3.2);c.globalAlpha=.28;p.fill(A.fill,K.shade);c.globalAlpha=1;c.restore()}
   if(A.hand)p.shape(A.hand,K.skin,.85);
   p.out(A.fill,1.05);p.fill(A.fill,K.arm);c.restore();
   // omuz başı: kolun gövde içinde kalan çizgisi gövde rengiyle kapanır, dış hat kesintisiz kalır
   c.save();c.beginPath();c.arc(X-sd*4,Y+2,15.5,0,TAU);c.clip();p.trace(K.shape?K.shape(s.hip):K.trunk);c.clip();c.beginPath();c.rect(-90,-90,180,90);c.fillStyle=K.arm;c.fill();c.restore();
   c.save();c.translate(X,Y);c.rotate(Math.atan2(dy,dx));c.scale(k,-sd*kk);p.line(A.edge,1.12,INK,1,.05);for(const d of A.more)p.line(d,.6,INK,.6);c.restore()};
  c.save();c.translate(s.x,s.y);c.rotate(s.rot);c.scale(s.sx,s.sy);
  if(s.lie){this.lieDown(c,p,K,o,s)}else{
  const alt=fn=>{c.save();c.scale(GX,GY);fn();c.restore()};if(K.tail)alt(()=>K.tail(p,o));
  const headAt=fn=>{c.save();c.translate(0,(-74+s.hip)*GY+s.hy);c.rotate(s.hr);c.scale(BAS,BAS);if(!K.cat)c.scale(1.13,.94);fn();c.restore()};
  headAt(()=>K.back(p,o));if(s.hip<12)alt(()=>K.legs(p,o,f));
  const upper=fn=>{c.save();c.scale(GX,GY);c.translate(0,s.hip);fn();c.restore()};upper(()=>{c.translate(0,-30);c.scale(1+jl,1-jl*.7);c.translate(0,30);K.body(p,o)});if(s.hip>=12)alt(()=>K.legs(p,o,f));
  const L=hand(s.lh,-1,s.lh[1]>=-60),R=hand(s.rh,1,s.rh[1]>=-60),up=s.lh[1]<-78||s.rh[1]<-60;
  const book=()=>{c.save();c.translate(0,-27);p.shape('M-25 -15C-16 -19 -6 -18 0 -14C6 -18 16 -19 25 -15L27 9C17 5 7 6 0 10C-7 6 -17 5 -27 9Z','#ffd452',1);p.fill('M-22 -13C-14 -16 -5 -15 -1 -12L-1 6C-7 3 -16 2 -24 5Z','#fffdf8');p.fill('M22 -13C14 -16 5 -15 1 -12L1 6C7 3 16 2 24 5Z','#fffdf8');p.line('M0 -14L0 9',.7);for(let i=0;i<3;i++){p.line(`M-19 ${-8+i*4.5}Q-11 ${-10+i*4.5} -5 ${-7.5+i*4.5}`,.55,INK,.4);if(i<2)p.line(`M5 ${-7.5+i*4.5}Q11 ${-10+i*4.5} 18 ${-8+i*4.5}`,.55,INK,.4)}c.restore()},pen=()=>{c.save();c.translate(s.rh[0]-3,s.rh[1]+2);c.rotate(.5);p.shape('M-2.6 -22L2.6 -22L2.6 6L0 12L-2.6 6Z','#ff5a78',.75);p.fill('M-2 6L2 6L0 11Z','#fff1d8');c.restore()};
  const low=()=>{if(s.book){upper(book);upper(pen)}if(s.lh[1]>=-60)upper(L);if(s.rh[1]>=-60)upper(R)},high=()=>{if(s.lh[1]<-60)upper(L);if(s.rh[1]<-60)upper(R)};
  low();upper(()=>K.neck(p,o));headAt(()=>K.head(p,o,s.e));high();const nl=s.lh[1]<-60&&s.lh[0]<-38,nr=s.rh[1]<-60&&s.rh[0]>38;if(nl||nr)upper(()=>{c.beginPath();c.rect(nl?-60:0,-64+s.hy,nl&&nr?120:60,60);c.clip();K.neck(p,o)})}c.restore();
  if(s.mark){const k=1+sin(performance.now()/90)*.12;c.save();c.translate(58,-184+s.hip);c.scale(k,k);for(let i=0;i<4;i++){c.rotate(Math.PI/2);p.line('M3 10Q4 4 10 3',1.5,'#e8385c',1,.3)}c.restore()}
  if(s.bang){c.save();c.translate(0,-208+s.y);for(const a of[-.75,-.35,0,.35,.75]){c.save();c.rotate(a);p.line('M0 -20L0 -33',1.7,'#e8385c',1,.4);c.restore()}c.restore()}
  if(s.dots!=null){const n=Math.floor(s.dots*2.6)%4;for(let i=0;i<n;i++)p.oval(76+i*12,-184-i*3,3.1,3.1,INK,0)}
  if(s.ghost){const g=s.ghost,k=Math.min(1,g/1.1),z=.3+.95*k,mx=88*sin(s.rot)+s.x,my=-88*cos(s.rot)+s.y-10,gx=mx+10+sin(g*2.1)*7*k,gy=my-24-k*66+sin(g*2.6)*4;c.save();c.globalAlpha=.55*k;p.line(`M${mx.toFixed(1)} ${my.toFixed(1)}Q${(mx-14+sin(g*3)*6).toFixed(1)} ${((my+gy)/2+12).toFixed(1)} ${gx.toFixed(1)} ${(gy+26*z).toFixed(1)}`,1.6,'#8f7aa3',.55*k,.3);c.globalAlpha=.94;c.translate(gx,gy);c.rotate(sin(g*2.1)*.1);c.scale(z,z);const w=sin(g*5)*2;p.shape(`M-21 20C-25 -8 -18 -29 0 -29C18 -29 25 -8 21 20C17 ${26+w} 13 ${25-w} 10 19C6 ${27-w} 1 ${27+w} -2 20C-6 ${27+w} -11 ${26-w} -13 19C-15 ${25+w} -19 ${25-w} -21 20Z`,'#fdfbff',.85);p.oval(-7,-9,2.4,3.2,INK,0);p.oval(7,-9,2.4,3.2,INK,0);p.oval(0,0,3.4,4.2,'#e0567a',.6);p.oval(-12,-2,3.6,2,'#ff9fb080',0);p.oval(12,-2,3.6,2,'#ff9fb080',0);c.restore()}
  if(s.ask){c.save();c.translate(94,-192+sin(performance.now()/300)*3);p.line('M-6 -8C-5 -17 9 -16 7 -7C6 -2 0 -2 0 5',1.5,INK,1,.4);p.oval(0,11,1.9,1.9,INK,0);c.restore()}
  for(const e of this.fx){c.save();c.translate(e.x,e.y);
   if(e.k==='hit'){const r=8+e.t*70;for(let i=0;i<7;i++){const a=i/7*TAU+.3;p.line(`M${(cos(a)*r).toFixed(1)} ${(sin(a)*r).toFixed(1)}L${(cos(a)*(r+9)).toFixed(1)} ${(sin(a)*(r+9)).toFixed(1)}`,1.2,'#ff5a78')}}
   if(e.k==='puff'){const k=e.t/.6;c.translate(e.d*k*18,-k*8);c.scale(e.d*(.6+k*.5),.6+k*.5);c.globalAlpha=1-k;p.shape('M0 0C-2 -10 8 -13 12 -8C18 -11 24 -3 18 2C22 8 13 12 9 7C5 11 -2 7 0 0Z','#fff',.8)}
   if(e.k==='star'){const k=sin(e.t/.6*Math.PI);c.scale(k,k);p.shape('M0 -10Q1.5 -1.5 9 0Q1.5 1.5 0 10Q-1.5 1.5 -9 0Q-1.5 -1.5 0 -10Z','#ffd452',.6)}
   if(e.k==='z'){c.translate(e.t*12,-e.t*20);const k=.6+e.t*.4;c.scale(k,k);c.globalAlpha=Math.min(1,2-e.t);p.line('M-6 -6L6 -6L-6 6L6 6',1.3,INK,1,.7)}
   c.restore()}}
}
// konum her karede, çizim saniyede en çok 34 kez; ekranda görünmeyen hiç çizilmez
let cz=0;function loop(n){const dt=Math.min(.04,(n-last)/1000||0);last=n;Chibi.tick?.(dt);if(n-cz<28)return requestAnimationFrame(loop);const D=Math.min(.05,(n-cz)/1000);cz=n;for(const k of all){if(!k.cv.isConnected){all.delete(k);continue}const r=k.cv.getBoundingClientRect();if(Chibi.dur&&k.s||!r.width||k.s&&(r.bottom<0||r.top>innerHeight||r.right<0||r.left>innerWidth))continue;if(still&&k.s&&k.act===k.pa){k.t+=D;k.draw();continue}k.pa=k.act;k.step(still?.3:D);k.draw()}requestAnimationFrame(loop)}
requestAnimationFrame(loop);
return{looks:LOOKS,make:(...a)=>new C(...a),still,tick:null}})();
