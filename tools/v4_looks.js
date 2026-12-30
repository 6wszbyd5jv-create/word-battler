// ---------- group looks: a themed outline around each color group, reaction sparks, big-group shine ----------
const boardPower=f=>Math.round(f.words.reduce((s,w)=>s+w.st.m,0));
function motif(k,x,y,nx,ny,sz,T,i){ // nx,ny = outward direction
  const ang=Math.atan2(ny,nx); ctx.save(); ctx.translate(x,y); ctx.rotate(ang);
  if(k==='venom'){ctx.fillStyle=i%2?'#3fbf4a':'#2a8a34'; ctx.beginPath(); ctx.ellipse(sz*.5,(i%2?-1:1)*sz*.3,sz*.55,sz*.25,(i%2?-.6:.6),0,7); ctx.fill();}
  else if(k==='spark'){ctx.fillStyle='#dff4ff'; ctx.strokeStyle='#5a9ae8'; ctx.lineWidth=1; ctx.beginPath(); ctx.moveTo(sz*.9,0); ctx.lineTo(0,-sz*.28); ctx.lineTo(0,sz*.28); ctx.closePath(); ctx.fill(); ctx.stroke();}
  else if(k==='flame'){const f=1+Math.sin(T*9+i*1.7)*.25; ctx.fillStyle=i%2?'#ffb030':'#ff6a18'; ctx.beginPath(); ctx.moveTo(sz*f,0); ctx.quadraticCurveTo(sz*.2,-sz*.4,0,-sz*.25); ctx.lineTo(0,sz*.25); ctx.quadraticCurveTo(sz*.2,sz*.4,sz*f,0); ctx.fill();}
  else if(k==='strike'){ctx.fillStyle='#a8231a'; ctx.beginPath(); ctx.moveTo(sz*.75,0); ctx.lineTo(0,-sz*.2); ctx.lineTo(0,sz*.2); ctx.closePath(); ctx.fill();}
  else if(k==='bloom'){ctx.fillStyle=i%2?'#ff9ad8':'#e650b0'; ctx.beginPath(); ctx.arc(sz*.35,0,sz*.3,0,7); ctx.fill(); ctx.fillStyle='#ffe066'; ctx.beginPath(); ctx.arc(sz*.35,0,sz*.1,0,7); ctx.fill();}
  else if(k==='ward'){ctx.fillStyle='#f5d43a'; ctx.strokeStyle='#8a6a10'; ctx.lineWidth=1; ctx.beginPath(); ctx.roundRect(0,-sz*.3,sz*.45,sz*.6,sz*.12); ctx.fill(); ctx.stroke();}
  ctx.restore();
}
// outline every outer edge of a group's letters, with motifs pointing out
function drawWordFrames(f,ox,oy,cs){
  if(!f.words.length) return; const T=performance.now()/1000, maxM=Math.max(...f.words.map(w=>w.st.m));
  for(const g of [...f.words].sort((a,b)=>a.st.m-b.st.m)){
    const col=SCHOOLS[g.school].col, str=g.st.m/maxM, set=new Set(g.cells.map(c=>c.r+','+c.c)), n=g.cells.length;
    const glow=Math.min(1,.25+n*.12), pad=2, lw=2+3*str+Math.min(4,n*.5);
    for(const cl of g.cells) rr(ox+cl.c*cs+1,oy+cl.r*cs+1,cs-2,cs-2,cs*.16,col+(n>=3?'48':'28'));
    ctx.strokeStyle=col; ctx.lineWidth=lw; ctx.globalAlpha=.45+.5*glow; ctx.lineCap='round'; ctx.beginPath();
    const edges=[];
    for(const cl of g.cells){const x=ox+cl.c*cs, y=oy+cl.r*cs;
      if(!set.has((cl.r-1)+','+cl.c)) edges.push([x-pad,y-pad,x+cs+pad,y-pad,0,-1]);
      if(!set.has((cl.r+1)+','+cl.c)) edges.push([x-pad,y+cs+pad,x+cs+pad,y+cs+pad,0,1]);
      if(!set.has(cl.r+','+(cl.c-1))) edges.push([x-pad,y-pad,x-pad,y+cs+pad,-1,0]);
      if(!set.has(cl.r+','+(cl.c+1))) edges.push([x+cs+pad,y-pad,x+cs+pad,y+cs+pad,1,0]);}
    for(const e of edges){ctx.moveTo(e[0],e[1]); ctx.lineTo(e[2],e[3]);} ctx.stroke(); ctx.globalAlpha=1; ctx.lineCap='butt';
    const sz=cs*.14+cs*.1*str+Math.min(cs*.12,n*cs*.015); let i=0;
    for(const e of edges){const k=Math.max(1,Math.round(cs/Math.max(10,cs*.34))); for(let j=0;j<k;j++){const u=(j+.5)/k; motif(g.school,e[0]+(e[2]-e[0])*u,e[1]+(e[3]-e[1])*u,e[4],e[5],sz,T,i++);}}}
}
function drawWordShine(f,ox,oy,cs){
  const T=performance.now()/1000;
  // big groups (5+) pulse brighter
  for(const g of f.words){ if(g.cells.length<5) continue; const a=.18+.14*Math.sin(T*3+g.cells.length);
    for(const cl of g.cells) rr(ox+cl.c*cs+3,oy+cl.r*cs+3,cs-6,cs-6,cs*.14,`rgba(255,255,255,${a})`);}
  // stars on combined letters
  // reaction sparks where two reacting groups touch
  const done=new Set();
  for(const g of f.words) for(const h of g.links){const key=reactKey(g.school,h.school); if(!REACT[key]) continue;
    for(const a of g.cells) for(const b of h.cells){ if(Math.abs(a.r-b.r)+Math.abs(a.c-b.c)!==1) continue; const k2=[a.r,a.c,b.r,b.c].sort().join(); if(done.has(k2)) continue; done.add(k2);
      const x=ox+((a.c+b.c)/2+.5)*cs, y=oy+((a.r+b.r)/2+.5)*cs, p=.6+.4*Math.sin(T*8+a.r*3+a.c);
      ctx.fillStyle=SCHOOLS[g.school].col; ctx.beginPath(); ctx.arc(x-3,y,5*p+2,0,7); ctx.fill(); ctx.fillStyle=SCHOOLS[h.school].col; ctx.beginPath(); ctx.arc(x+3,y,5*p+2,0,7); ctx.fill();
      ctx.strokeStyle='#fff'; ctx.lineWidth=1.5; ctx.beginPath(); ctx.arc(x,y,8*p+3,0,7); ctx.stroke();}}
}
function bonusChips(st){const c=[]; if(st.match>1) c.push(['size x'+r1(st.sizeF),'#ffffff']); if(st.lenF>1.02) c.push(['words x'+r1(st.lenF),'#ffd75e']);
  if(st.crosses) c.push([st.crosses+' cross','#e8e8ff']); if(st.stars) c.push(['★'.repeat(Math.min(4,st.stars)),'#ffe066']); if(st.pieces.length) c.push([st.pieces.length+' piece'+(st.pieces.length>1?'s':''),'#c9b6ff']); return c;}

