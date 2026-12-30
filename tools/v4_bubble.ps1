$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a.Substring(0,[Math]::Min(70,$a.Length)) }; $script:t = $script:t.Replace($a,$b) }

# faster shield: same shield per second
Swap "role:'Defense',cd:4.5,fx:[['shield',1.65]]" "role:'Defense',cd:2.5,fx:[['shield',.92]]"

# remember whether a hit was stopped by Shield
Swap "damage(foe,a,'hit'); note('hit',a,w,{crit:VOL&&VOL.crit});" "const thru=damage(foe,a,'hit'); note('hit',a,w,{crit:VOL&&VOL.crit,blocked:a-thru>=1,thru});"

# the bubble: an oval around the board
Swap "function zap(f,a,b,col){" @'
function bubbleOf(f){const rx=f.gw*f.cs/2+26, ry=f.gh*f.cs/2+26; return {cx:f.ox+f.gw*f.cs/2,cy:f.oy+f.gh*f.cs/2,rx,ry};}
const inBubble=(B,x,y)=>((x-B.cx)/B.rx)**2+((y-B.cy)/B.ry)**2<1;
function bubbleEdge(B,x0,y0,x1,y1){let lo=0,hi=1; for(let i=0;i<18;i++){const m=(lo+hi)/2; if(inBubble(B,x0+(x1-x0)*m,y0+(y1-y0)*m)) hi=m; else lo=m;} return {x:x0+(x1-x0)*hi,y:y0+(y1-y0)*hi};}
function zap(f,a,b,col){
'@
# a fully blocked hit stops at the bubble edge
Swap "    arc:{bolt:30,knife:45,fire:100,glob:130,ice:55,hex:70,mini:80,spike:35}[kind]||50});`n}" @'
    arc:{bolt:30,knife:45,fire:100,glob:130,ice:55,hex:70,mini:80,spike:35}[kind]||50});
  const p=fight.proj[fight.proj.length-1], side=ff===P?SP:SE;
  if(ev&&ev.length&&ev.every(e=>e.type==='hit'&&e.blocked&&e.thru<1)){const B=bubbleOf(ff), q=bubbleEdge(B,p.x0,p.y0,p.x1,p.y1); p.x1=q.x; p.y1=q.y; p.blocked=true; p.cl=null; p.arc*=.5;}
  else if(side&&side.shield>=1) p.pass=true;
}
'@
# impact on the bubble: a ripple and "blocked"
Swap "  const x=p.x1,y=p.y1, big=p.kind==='fire'||p.kind==='glob';" @'
  const x=p.x1,y=p.y1, big=p.kind==='fire'||p.kind==='glob';
  if(p.blocked){const side=p.ff===P?SP:SE; side.shFl=.35; fx({k:'ripple',b:p.ff,x,y,life:.45}); burst(x,y,'#cfeaff',8,'dot');
    let am=0; for(const e of p.ev) am+=e.amt; pop(x,y-14,'blocked '+Math.round(am),'#bfe6ff',0); return;}
'@
# poison and fire that pass through make a small ripple where they cross
Swap "    if(p.t>=p.dur&&!p.hit){p.hit=true; impact(p);}}" @'
    if(p.pass&&!p.crossed&&p.t>0&&!skipping){const B=bubbleOf(p.ff), q=projXY(p); if(inBubble(B,q.x,q.y)){p.crossed=true; fx({k:'ripple',b:p.ff,x:q.x,y:q.y,life:.35,soft:true});}}
    if(p.t>=p.dur&&!p.hit){p.hit=true; impact(p);}}
'@
# draw the bubble
Swap "  if(s.shield>=1){const a=clamp(.25+s.shield/s.max*1.5,.25,.8)+(s.shFl>0?.2:0), pad=16+Math.sin(T*4)*2;`n    rr(gx-pad,gy-pad,gw+pad*2,gh+pad*2,22,``rgba(110,180,255,`${a*.18})``,``rgba(160,210,255,`${a})``,3+(s.shFl>0?3:0));}" "  if(s.shield>=1) drawBubble(f,s,T);"
Swap "function drawProj(p){" @'
function drawBubble(f,s,T){
  const B=bubbleOf(f), str=clamp(.3+s.shield/s.max*2,.3,1), fl=s.shFl>0?s.shFl*2:0, wob=Math.sin(T*3)*2;
  ctx.save(); ctx.beginPath(); ctx.ellipse(B.cx,B.cy,B.rx+wob,B.ry-wob,0,0,7);
  const gr=ctx.createRadialGradient(B.cx,B.cy,Math.min(B.rx,B.ry)*.5,B.cx,B.cy,Math.max(B.rx,B.ry));
  gr.addColorStop(0,'rgba(120,190,255,0)'); gr.addColorStop(.8,`rgba(130,200,255,${.08+.1*str+fl*.15})`); gr.addColorStop(1,`rgba(190,230,255,${.25+.3*str+fl*.3})`);
  ctx.fillStyle=gr; ctx.fill(); ctx.strokeStyle=`rgba(200,235,255,${.5+.5*str})`; ctx.lineWidth=2+3*str+fl*4; ctx.stroke();
  // a shine sweeping around the bubble
  const a0=(T*.8)%(Math.PI*2); ctx.strokeStyle=`rgba(255,255,255,${.35+.3*str})`; ctx.lineWidth=3; ctx.beginPath(); ctx.ellipse(B.cx,B.cy,B.rx+wob,B.ry-wob,0,a0,a0+.6); ctx.stroke();
  ctx.restore();
}
function drawProj(p){
'@
# draw ripples
Swap "    else if(f.k==='ring'){ctx.globalAlpha=a;" @'
    else if(f.k==='ripple'){const B=bubbleOf(f.b), ang=Math.atan2((f.y-B.cy)/B.ry,(f.x-B.cx)/B.rx), sp=(f.soft?.25:.5)+u*.6;
      ctx.globalAlpha=a; ctx.strokeStyle=f.soft?'#c8ffb0':'#ffffff'; ctx.lineWidth=f.soft?3:6; ctx.beginPath(); ctx.ellipse(B.cx,B.cy,B.rx+u*6,B.ry+u*6,0,ang-sp,ang+sp); ctx.stroke();
      if(!f.soft){ctx.strokeStyle='#bfe6ff'; ctx.lineWidth=2; ctx.beginPath(); ctx.arc(f.x,f.y,6+u*26,0,7); ctx.stroke();} ctx.globalAlpha=1;}
    else if(f.k==='ring'){ctx.globalAlpha=a;
'@
[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
