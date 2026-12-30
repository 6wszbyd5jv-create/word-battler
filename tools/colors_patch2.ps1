# One-time patch part 2: shop, paint, tiles, text. Single-quoted strings so JS backticks survive.
$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a.Substring(0,[Math]::Min(70,$a.Length)) }; $script:t = $script:t.Replace($a,$b) }

# economy: less gold early, 6 letter slots max, a paint slot
Swap 'const incomeNext=()=>INCOME+interest()' 'const baseIncome=r=>Math.min(INCOME,4+r);
const incomeNext=()=>baseIncome(S.round+1)+interest()'
Swap 'const letterSlots=()=>5+(S.round>=4)+(S.round>=7);' 'const letterSlots=()=>5+(S.round>=4);'
Swap "{t:'L',ch:pick(POOL),frozen:false,sale:sale()}" "{t:'L',ch:pick(POOL),col:pick(COLOR_KEYS),frozen:false,sale:sale()}"
Swap "L[i]={t:'L',ch:pick('AAEEEIIOOU'),frozen:false,sale:sale()};" "L[i]={t:'L',ch:pick('AAEEEIIOOU'),col:pick(COLOR_KEYS),frozen:false,sale:sale()};"
Swap "  S.shop={L,P:Pp,G};" "  const oc=S.shop.C; const C=oc&&oc.frozen?oc:{t:'C',col:pick(COLOR_KEYS),frozen:false,sale:sale()};
  S.shop={L,P:Pp,G,C};"
Swap "S={v:2,seed:(Math.random()*1e9)|0,round:1,lives:START_LIVES,trophies:0,gold:INCOME," "S={v:3,seed:(Math.random()*1e9)|0,round:1,lives:START_LIVES,trophies:0,gold:baseIncome(1),"
Swap "function newRun(writer,starter){" "function newRun(writer,starter,scol=pick(COLOR_KEYS)){"
Swap "S.model.grid[2][c0+i]={t:'L',ch:starter[i]};" "S.model.grid[2][c0+i]={t:'L',ch:starter[i],col:scol};"
Swap "':(it.sale?2:GEM_COST);" "':it.t==='C'?(it.sale?1:2):(it.sale?2:GEM_COST);"
Swap "const sellValue=it=>(it.t==='L'||it.ch)?1+(it.gem?1:0):it.t==='G'?1:" "const sellValue=it=>(it.t==='L'||it.ch)?1+(it.gem?1:0):(it.t==='G'||it.t==='C')?1:"
Swap "if(!S.best||t>S.best.total) S.best={text:wd.text,total:Math.round(t)};" "if(!S.best||t>S.best.total) S.best={text:wd.text,total:Math.round(t),school:wd.school};"
Swap "'wb2." "'wb3."

# tiles: letter drawn in its color with a black outline, Scrabble points in the corner
Swap "  ctx.fillStyle=SCHOOLS[schoolOf(ch)].col; ctx.beginPath(); ctx.moveTo(x+p+1,y+p+1); ctx.lineTo(x+p+s*.32,y+p+1); ctx.lineTo(x+p+1,y+p+s*.32); ctx.closePath(); ctx.fill();
" ""
Swap "  if(o.bg){ctx.lineWidth=Math.max(3,s*.08);ctx.strokeStyle='#1b1322';ctx.strokeText(ch,lx,ly);ctx.fillStyle='#fff';} else ctx.fillStyle='#2b2018';
  ctx.fillText(ch,lx,ly);" "  if(o.col){ctx.lineJoin='round';ctx.lineWidth=Math.max(4,s*.11);ctx.strokeStyle='#120c10';ctx.strokeText(ch,lx,ly);ctx.fillStyle=SCHOOLS[o.col].col;}
  else if(o.bg){ctx.lineWidth=Math.max(3,s*.08);ctx.strokeStyle='#1b1322';ctx.strokeText(ch,lx,ly);ctx.fillStyle='#fff';} else ctx.fillStyle='#2b2018';
  ctx.fillText(ch,lx,ly);
  if(PTS[ch]&&s>=34) txt(String(PTS[ch]),x+s-p-3,y+s-p-2,'bold '+Math.round(s*.2)+'px Georgia',o.bg?'#ffffffcc':'#4a3a28','right','bottom');"
Swap "tile(G.x+c*G.cs,G.y+r*G.cs,G.cs,L.ch,{bg:p?PIECE[p.id].color:null,fade:!cl,bad,gem:L.gem,cross});}" "tile(G.x+c*G.cs,G.y+r*G.cs,G.cs,L.ch,{bg:p?PIECE[p.id].color:null,fade:!cl,bad,gem:L.gem,cross,col:L.col});}"
Swap "tile(r.x+8,r.y+10,56,it.ch,{});" "tile(r.x+8,r.y+10,56,it.ch,{col:it.col});"
Swap "if(it.t==='L') tile(r.x+18,r.y+22,60,it.ch,{gem:it.gem});" "if(it.t==='L') tile(r.x+18,r.y+22,60,it.ch,{gem:it.gem,col:it.col});
    else if(it.t==='C'){paintIcon(r.x+r.w/2,r.y+44,it.col); txt(colName(it.col)+' paint',r.x+r.w/2,r.y+r.h-16,'bold 13px Georgia',SCHOOLS[it.col].col,'center');}"
Swap "if(drag){ if(drag.item.t==='L') tile(mx-28,my-28,56,drag.item.ch,{hl:true,gem:drag.item.gem});" "if(drag){ if(drag.item.t==='L') tile(mx-28,my-28,56,drag.item.ch,{hl:true,gem:drag.item.gem,col:drag.item.col});
    else if(drag.item.t==='C') paintIcon(mx,my,drag.item.col);"
Swap "tile(tx,ty,f.cs,cl.ch,{bg:p?PIECE[p.id].color:null,gem:cl.gem,glow});" "tile(tx,ty,f.cs,cl.ch,{bg:p?PIECE[p.id].color:null,gem:cl.gem,glow,col:cl.col});"
Swap "['W','O','R','D'].forEach((c,i)=>tile(LW/2-120+i*60,260,56,c,{bg:i<3?'#8e4fc9':null}));" "['W','O','R','D'].forEach((c,i)=>tile(LW/2-120+i*60,260,56,c,{col:['ward','venom','bloom','flame'][i]}));"
Swap "const hc=drag&&(drag.item.t==='L'||drag.item.t==='G')?boardCell(mx,my):null;" "const hc=drag&&(drag.item.t==='L'||drag.item.t==='G'||drag.item.t==='C')?boardCell(mx,my):null;"

# paint slot in the shop
Swap "  {const r=GSLOT, it=S.shop.G;" "  {const r=CSLOT, it=S.shop.C; rr(r.x,r.y,r.w,r.h,10,'#2a2832',it&&it.frozen?'#7fd0ff':'#3a3744');
    if(it&&!(drag&&drag.src==='shopC')){paintIcon(r.x+r.w/2,r.y+38,it.col); txt(colName(it.col)+' paint',r.x+r.w/2,r.y+66,'bold 12px Georgia',SCHOOLS[it.col].col,'center'); priceTxt(it,r.x+r.w/2,r.y+r.h-13,'center'); lockIcon(LOCK(r),it.frozen);}}
  {const r=GSLOT, it=S.shop.G;"
Swap "for(let i=S.shop.L.length;i<7;i++){const r=LSLOT(i); rr(r.x,r.y,r.w,r.h,10,'#201f26'); txt('Round '+(i===5?4:7),r.x+r.w/2,r.y+r.h/2,'12px Georgia','#5c5866','center');}" "for(let i=S.shop.L.length;i<6;i++){const r=LSLOT(i); rr(r.x,r.y,r.w,r.h,10,'#201f26'); txt('Round 4',r.x+r.w/2,r.y+r.h/2,'12px Georgia','#5c5866','center');}"
Swap "GSLOT={x:988,y:512,w:80,h:100};" "GSLOT={x:988,y:512,w:80,h:100}, CSLOT={x:520,y:512,w:72,h:100};
function paintIcon(x,y,col){const c=SCHOOLS[col].col; rr(x-14,y-10,28,24,5,c,'#120c10',2); rr(x-16,y-14,32,8,3,'#cfcfd8','#120c10',1.5); ctx.strokeStyle='#120c10';ctx.lineWidth=2;ctx.beginPath();ctx.arc(x,y-14,10,Math.PI,0);ctx.stroke();}"
Swap "if(d.src==='shopL') S.shop.L[d.idx]=null; else if(d.src==='shopP') S.shop.P[d.idx]=null; else S.shop.G=null;" "if(d.src==='shopL') S.shop.L[d.idx]=null; else if(d.src==='shopP') S.shop.P[d.idx]=null; else if(d.src==='shopC') S.shop.C=null; else S.shop.G=null;"
Swap "  if(S.shop.G&&tryShop(S.shop.G,GSLOT,'shopG',0,()=>({t:'G',id:S.shop.G.id}))) return true;" "  if(S.shop.G&&tryShop(S.shop.G,GSLOT,'shopG',0,()=>({t:'G',id:S.shop.G.id}))) return true;
  if(S.shop.C&&tryShop(S.shop.C,CSLOT,'shopC',0,()=>({t:'C',col:S.shop.C.col}))) return true;"
Swap "  if(it.t==='G'){" "  if(it.t==='C'){
    const target=cell?S.model.grid[cell.r][cell.c]:bi!=null&&S.bench[bi]&&S.bench[bi].t==='L'?S.bench[bi]:null;
    if(target){target.col=it.col; paid(); snd(760,.1,'triangle',.05); return;}
    if(bi!=null&&!S.bench[bi]){S.bench[bi]=it; paid(); return;}
    return fail();
  }
  if(it.t==='G'){"

# hover help for tiles and paint
Swap "function letterLines(ch){" "function letterLines(ch,col='strike'){
  const sc=SCHOOLS[col];
  return [[ch+'  '+PTS[ch]+' points','bold 26px Georgia',sc.col],[sc.n+': '+sc.d,'bold 16px Georgia',sc.col],[sc.act,'14px Georgia','#e8dfcc'],
    ['A word takes the color most of its tiles have. Each extra tile of that color gives +20% power.','13px Georgia','#c9c1ae'],
    ['In a word of another color, this tile adds a little '+sc.d+'.','13px Georgia','#c9c1ae']];
}
function oldLetterLines(ch){"
Swap "if(it&&inside(LSLOT(i))) return {k:'L',ch:it.ch,price:priceOf(it)};}" "if(it&&inside(LSLOT(i))) return {k:'L',ch:it.ch,col:it.col,price:priceOf(it)};}
  if(S.shop.C&&inside(CSLOT)) return {k:'C',col:S.shop.C.col};"
Swap "return it.t==='L'?{k:'L',ch:it.ch,gem:it.gem}:it.t==='G'?" "return it.t==='L'?{k:'L',ch:it.ch,col:it.col,gem:it.gem}:it.t==='C'?{k:'C',col:it.col}:it.t==='G'?"
Swap "if(L) return {k:'B',r:c.r,c:c.c,ch:L.ch,gem:L.gem,piece:p};" "if(L) return {k:'B',r:c.r,c:c.c,ch:L.ch,col:L.col,gem:L.gem,piece:p};"
Swap "else if(h.k==='L'){L=letterLines(h.ch);" "else if(h.k==='C'){const sc=SCHOOLS[h.col]; L=[[sc.n+' paint','bold 22px Georgia',sc.col],['Drop it on a letter to make that letter '+sc.n+'.','14px Georgia','#e8dfcc'],[sc.n+' words: '+sc.act,'13px Georgia','#c9c1ae']];}
  else if(h.k==='L'){L=letterLines(h.ch,h.col);"
Swap "else {L=letterLines(h.ch).slice(0,3);" "else {L=letterLines(h.ch,h.col).slice(0,3);"

# word list and word tooltips
$A=@'
txt(`${st.L.n} every ${st.cd.toFixed(1)}s`+(w.links.length?
'@
$B=@'
txt(`${st.L.n} ${st.match}/${w.cells.length}, every ${st.cd.toFixed(1)}s`+(w.links.length?
'@
Swap $A $B
$A=@'
[`Power x${r1(st.m)} (length x${r1(st.lenF)})`,'12px Georgia','#a9a196']];
'@
$B=@'
[`Power ${r1(st.m)} = letters ${st.base} x length ${r1(st.lenF)} x color ${r1(st.colF)} (${st.match} of ${w.cells.length} ${st.L.n})`+(st.linkF?` + crossings ${pct(st.linkF)}`:''),'12px Georgia','#a9a196']];
  const offs=Object.entries(st.off||{}); if(offs.length) L.push(['Other colors add: '+offs.map(([c,n])=>n+' '+SCHOOLS[c].n+' ('+SCHOOLS[c].d+')').join(', '),'12px Georgia','#a9a196']);
'@
Swap $A $B
$A=@'
  if(st.burnF) out.push(`+${r1(st.burnF)} burn`);
'@
$B=@'
  if(st.hitF) out.push(`+${r1(st.hitF)} dmg`);
  if(st.burnF) out.push(`+${r1(st.burnF)} burn`);
'@
Swap $A $B

# starter and end screens
Swap "function pickStarters(){const s=new Set(); while(s.size<3) s.add(pick(STARTERS)); return [...s];}" "function pickStarters(){const s=new Set(); while(s.size<3) s.add(pick(STARTERS)); const cs=COLOR_KEYS.slice().sort(()=>Math.random()-.5); return [...s].map((w,i)=>({w,col:cs[i]}));}"
Swap "  starterChoices.forEach((w,i)=>{const x=LW/2-465+i*320" "  starterChoices.forEach((sw,i)=>{const w=sw.w, x=LW/2-465+i*320"
Swap "buttons.push({...r,on:()=>newRun(chosenWriter,w)});" "buttons.push({...r,on:()=>newRun(chosenWriter,w,sw.col)});"
Swap "for(let j=0;j<w.length;j++) tile(x+145-w.length*30+j*60,y+30,58,w[j],{});" "for(let j=0;j<w.length;j++) tile(x+145-w.length*30+j*60,y+30,58,w[j],{col:sw.col});"
$A=@'
    const Ld=LETTERS[w[0]], sc=SCHOOLS[Ld.s]; txt(`${Ld.n} (${sc.n})`,x+145,y+130,'bold 21px Georgia',sc.col,'center');
'@
$B=@'
    const sc=SCHOOLS[sw.col]; txt(`${sc.n}: ${sc.d}`,x+145,y+130,'bold 21px Georgia',sc.col,'center');
'@
Swap $A $B
Swap "    wrap(Ld.d,250,'15px Georgia')" "    wrap(sc.act,250,'15px Georgia')"
Swap "    wrap('Inside: '+w.slice(1).split('').map(c=>c+' '+SCHOOLS[schoolOf(c)].inner).join(', '),250,'13px Georgia')" "    wrap('Letters are worth '+w.split('').map(c=>PTS[c]).join(' + ')+' points.',250,'13px Georgia')"
Swap "SCHOOLS[schoolOf(S.best.text[0])].col,'center');" "SCHOOLS[S.best.school||'strike'].col,'center');"

# text that explained the old schools
Swap "'Drag letters from the shop onto the grid. Every word across and down must be a real Scrabble word. The first letter picks what a word does. Words that cross are linked and help each other.'" "'Drag letters from the shop onto the grid. Every word across and down must be a real Scrabble word. A word takes the color most of its letters have, and more matching letters make it stronger. Long words and crossings help too.'"
Swap "Drop gems on letters. Enter = Fight." "Drop gems and paint on letters. Enter = Fight."
$A=@'
`(${INCOME} + ${interest()} interest)`
'@
$B=@'
`(${baseIncome(S.round+1)} + ${interest()} interest)`
'@
Swap $A $B
$A=@'
`You get ${INCOME} gold a round,
'@
$B=@'
`You get 5 gold in round 1, then 1 more each round up to ${INCOME},
'@
Swap $A $B

[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
