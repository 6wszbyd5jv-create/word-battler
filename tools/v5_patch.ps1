$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a.Substring(0,[Math]::Min(80,$a.Length)) }; $script:t = $script:t.Replace($a,$b) }
function Cut($start,$end,$new){ $i=$script:t.IndexOf($start); $j=$script:t.IndexOf($end,$i+1); if($i -lt 0 -or $j -lt 0){ $script:miss += "CUT "+$start; return }; $script:t=$script:t.Substring(0,$i)+$new+$script:t.Substring($j) }
function InFn($fname,$a,$b){ $i=$script:t.IndexOf("function $fname("); if($i -lt 0){$script:miss+="FN $fname"; return}; $j=$script:t.IndexOf("`nfunction ",$i+10); $body=$script:t.Substring($i,$j-$i); if(-not $body.Contains($a)){$script:miss+="IN $fname : $a"}; $script:t=$script:t.Substring(0,$i)+$body.Replace($a,$b)+$script:t.Substring($j) }

Cut 'function groupStats(g,f){' '// ---------- AI opponents' ([IO.File]::ReadAllText((Join-Path $PSScriptRoot 'v5_units.js')))
# NO_REACT is declared in the balance lab further down; make sure it exists before buildFighter runs
Swap "let NO_REACT=false;" ""
Swap "const reactKey=(a,b)=>[a,b].sort().join('+');" "const reactKey=(a,b)=>[a,b].sort().join('+');`nlet NO_REACT=false;"

# looks and panels use groups; battle uses letters
InFn 'drawWordFrames' 'f.words' 'f.groups'
InFn 'drawWordFrames' 'f.words' 'f.groups'
InFn 'drawWordShine' 'for(const g of f.words)' 'for(const g of f.groups)'
InFn 'drawWordShine' 'for(const g of f.words)' 'for(const g of f.groups)'
Swap "const boardPower=f=>Math.round(f.words.reduce((s,w)=>s+w.st.m,0));" "const boardPower=f=>Math.round(f.words.reduce((s,w)=>s+w.st.m*3/w.st.cd,0));"
Swap "for(const g of [...PF.words].sort((a,b)=>b.st.m-a.st.m)){" "for(const g of [...PF.groups].sort((a,b)=>b.st.m-a.st.m)){"
Swap "txt(``Power `${Math.round(st.m)}, every `${st.cd.toFixed(1)}s``,wp.x+130,y,'13px Georgia','#e8dfcc');" "txt(``Power `${Math.round(st.m)}  ·  `${g.cells.length} shots, every `${st.cd.toFixed(1)}``+(st.cdMax-st.cd>.05?``-`${st.cdMax.toFixed(1)}``:'')+'s',wp.x+130,y,'13px Georgia','#e8dfcc');"
Swap "function colorCounts(f,cx,y,who){const n={}; for(const w of f.words) n[w.school]=(n[w.school]||0)+1;" "function colorCounts(f,cx,y,who){const n={}; for(const w of f.groups) n[w.school]=(n[w.school]||0)+1;"
Swap "const side=win>=0?SP:SE, words=[...side.f.words].sort((a,b)=>dealt(b)-dealt(a)), top=words[0];" "const side=win>=0?SP:SE, words=[...side.f.groups].sort((a,b)=>gDealt(b)-gDealt(a)), top=words[0];"
Swap "if(!top||dealt(top)<1)" "if(!top||gDealt(top)<1)"
Swap "const r=top.rec, how=" "const r=gRec(top), how="
Swap "did `${Math.round(dealt(top))} damage" "did `${Math.round(gDealt(top))} damage"
Swap "for(const wd of P.words){const t=wd.rec.dmg+wd.rec.burn+wd.rec.poison+wd.rec.heal+wd.rec.shield;" "for(const wd of P.groups){const t=gTot(wd);"
Swap "const ws=[...s.f.words].sort((a,c)=>tot(c)-tot(a)).slice(0,9), mx2=Math.max(1,...ws.map(tot));" "const ws=[...s.f.groups].sort((a,c)=>gTot(c)-gTot(a)).slice(0,9), mx2=Math.max(1,...ws.map(gTot));"
Swap "rr(x+100,y-8,180*tot(q)/mx2,16,4,c);" "rr(x+100,y-8,180*gTot(q)/mx2,16,4,c); const qr=gRec(q);"
Swap "if(q.rec[k]>=1) parts.push(n+' '+Math.round(q.rec[k]));" "if(qr[k]>=1) parts.push(n+' '+Math.round(qr[k]));"
Swap "  const words=[...f.words].sort((a,b)=>tot(b)-tot(a)), ly=gy+gh+26;" "  const words=[...f.groups].sort((a,b)=>gTot(b)-gTot(a)), ly=gy+gh+26;"
Swap "txt(``$`{w.text} `${Math.round(tot(w))}``,bx+col*250" "txt(``$`{w.text} `${Math.round(gTot(w))}``,bx+col*250"

# slows and freezes hit a whole enemy group
Cut "function slowEnemy(foe,n,d){" "function fire(me,foe,w,isRepeat){" @'
function slowEnemy(foe,n,d){const gs=foe.f.groups.slice(); for(let i=0;i<n&&gs.length;i++){const g=gs.splice(Math.random()*gs.length|0,1)[0]; for(const u of g.units) u.slow=Math.min(6,u.slow+d); note('slow',d,null,{words:[g.units[0]]});}}
function freezeEnemy(foe,d){if(!foe.f.groups.length) return; const g=pick(foe.f.groups); for(const u of g.units) u.freeze=Math.min(4,u.freeze+d); note('freeze',d,null,{words:[g.units[0]]});}
'@
Swap "(me.f.has('epic')&&w.cells.length>=6))) fire(me,foe,w,true);" "(me.f.has('epic')&&w.gsize>=6&&Math.random()<.35))) fire(me,foe,w,true);"
Swap "{id:'epic',n:'Epic Verse',d:'Groups of 6+ letters fire twice.'}" "{id:'epic',n:'Epic Verse',d:'Letters in groups of 6+ have a 35% chance to fire twice.'}"
# stagger start so a group's letters don't all fire at once
Swap "for(const w of f.words){w.t=Math.min(w.st.cd*.95,w.st.startCharge);" "for(const w of f.words){w.t=Math.min(w.st.cd*.95,w.st.startCharge+w.st.cd*Math.random()*.35);"

# water-tank cooldown: the tile fills up from the bottom
Swap "  if(o.glow) rr(x+p,y+p,z,z,s*.14,'rgba(255,250,200,'+Math.min(.6,o.glow*2)+')');" @'
  if(o.glow) rr(x+p,y+p,z,z,s*.14,'rgba(255,250,200,'+Math.min(.6,o.glow*2)+')');
  if(o.fill!=null&&o.fill>0){const h=z*Math.min(1,o.fill), top=y+p+z-h, T=performance.now()/1000, wave=Math.min(3,h*.5);
    ctx.save(); ctx.beginPath(); ctx.roundRect(x+p,y+p,z,z,s*.14); ctx.clip();
    ctx.fillStyle=o.fillCol?o.fillCol+'55':'rgba(20,15,30,.35)'; ctx.beginPath(); ctx.moveTo(x+p,y+p+z);
    for(let k=0;k<=10;k++){const xx=x+p+z*k/10; ctx.lineTo(xx,top+Math.sin(T*4+k*.9+x*.05)*wave);} ctx.lineTo(x+p+z,y+p+z); ctx.closePath(); ctx.fill();
    ctx.fillStyle='rgba(15,10,25,.22)'; ctx.fill(); ctx.restore();}
'@
Swap "  for(const cl of f.cells.values()){const p=pieceAt(f.pieces,cl.r,cl.c); let glow=0; for(const w of f.words) if(w.cells.includes(cl)) glow=Math.max(glow,w.glow);" "  for(const cl of f.cells.values()){const p=pieceAt(f.pieces,cl.r,cl.c); let glow=0, fill=0, fillCol=null; for(const w of f.words) if(w.cells.includes(cl)){glow=Math.max(glow,w.glow); const pr=w.freeze>0?w.t/w.st.cd:clamp(w.t/w.st.cd,0,1); if(pr>=fill){fill=pr; fillCol=SCHOOLS[w.school].col;}}"
Swap "tile(tx,ty,f.cs,cl.ch,{bg:p?PIECE[p.id].color:null,gem:cl.gem,glow,col:cl.col,col2:cl.col2,star:cl.star});" "tile(tx,ty,f.cs,cl.ch,{bg:p?PIECE[p.id].color:null,gem:cl.gem,glow,col:cl.col,col2:cl.col2,star:cl.star,fill,fillCol});"
Cut "  // cooldown rings on first letters" "  // word scores under the board" ""

# hover text for one letter in battle and in the shop
Swap "function wordLines(w){const st=w.st, n=w.cells.length," "function wordLines(w){ if(w.group) return unitLines(w); const st=w.st, n=w.cells.length,"
Swap "function pieceLines(id,lvl){" @'
function unitLines(u){const st=u.st, g=u.group, c=SCHOOLS[u.school].col;
  const L=[[`${u.text}: ${st.L.n} letter in a group of ${g.cells.length}`,'bold 15px Georgia',c],
    [`Fires every ${st.cd.toFixed(2)}s for ${fxSummary(st)}`,'13px Georgia','#e8dfcc'],
    [`Power ${r1(st.m)}: letter ${st.base} x group ${r1(st.sizeF)}`+(st.amt>1.001?` x pieces ${r1(st.amt)}`:''),'12px Georgia','#a9a196'],
    [`Speed: ${PTS[u.text]}-point letter x${r1(1/st.valF)}, group and crossings x${r1(st.conn)}`,'12px Georgia','#a9a196']];
  for(const r of g.reacts||[]) L.push([`Touching ${SCHOOLS[r.with].n}: ${r.n}. ${r.d}`,'12px Georgia','#ffd9a0']);
  return L;}
function pieceLines(id,lvl){
'@
[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
