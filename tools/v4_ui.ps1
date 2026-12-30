# Version 4 UI: group panel, color guide, two-color letters, stars, shop colors, starters.
$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a.Substring(0,[Math]::Min(70,$a.Length)) }; $script:t = $script:t.Replace($a,$b) }
function Cut($start,$end,$new){ $i=$script:t.IndexOf($start); $j=$script:t.IndexOf($end,$i+1); if($i -lt 0 -or $j -lt 0){ $script:miss += "CUT "+$start; return }; $script:t=$script:t.Substring(0,$i)+$new+$script:t.Substring($j) }

# group looks
Cut '// ---------- word looks: themed borders' '// ---------- drawing ----------' ([IO.File]::ReadAllText((Join-Path $PSScriptRoot 'v4_looks.js')))

# tiles: two-color letters get a split fill, combined letters show stars
Swap @'
  if(o.col){ctx.lineJoin='round';ctx.lineWidth=Math.max(4,s*.12);ctx.strokeStyle='#120c10';ctx.strokeText(ch,lx,ly);ctx.fillStyle=SCHOOLS[o.col].col;}
'@ @'
  if(o.col){ctx.lineJoin='round';ctx.lineWidth=Math.max(4,s*.12);ctx.strokeStyle='#120c10';ctx.strokeText(ch,lx,ly);
    if(o.col2){const gr=ctx.createLinearGradient(x,y+s*.25,x+s,y+s*.75); gr.addColorStop(.48,SCHOOLS[o.col].col); gr.addColorStop(.52,SCHOOLS[o.col2].col); ctx.fillStyle=gr;} else ctx.fillStyle=SCHOOLS[o.col].col;}
'@
Swap @'
  if(o.gem) gemIcon(x+p+s*.15,y+s-p-s*.18,s*.12,o.gem);
'@ @'
  if(o.gem) gemIcon(x+p+s*.15,y+s-p-s*.18,s*.12,o.gem);
  if(o.star>1) txt('★'.repeat(o.star-1),x+s/2,y+p+s*.1,'bold '+Math.round(s*.2)+'px Georgia','#ffcf33','center');
'@
# pass col2 and star everywhere a letter tile is drawn
Swap "fade:!cl,bad,gem:L.gem,cross,col:L.col});}" "fade:!cl,bad,gem:L.gem,cross,col:L.col,col2:L.col2,star:L.star});}"
Swap "tile(r.x+8,r.y+10,56,it.ch,{col:it.col});" "tile(r.x+8,r.y+10,56,it.ch,{col:it.col,col2:it.col2});"
Swap "if(it.t==='L') tile(r.x+18,r.y+22,60,it.ch,{gem:it.gem,col:it.col});" "if(it.t==='L') tile(r.x+18,r.y+22,60,it.ch,{gem:it.gem,col:it.col,col2:it.col2,star:it.star});"
Swap "tile(mx-28,my-28,56,drag.item.ch,{hl:true,gem:drag.item.gem,col:drag.item.col});" "tile(mx-28,my-28,56,drag.item.ch,{hl:true,gem:drag.item.gem,col:drag.item.col,col2:drag.item.col2,star:drag.item.star});"
Swap "tile(tx,ty,f.cs,cl.ch,{bg:p?PIECE[p.id].color:null,gem:cl.gem,glow,col:cl.col});" "tile(tx,ty,f.cs,cl.ch,{bg:p?PIECE[p.id].color:null,gem:cl.gem,glow,col:cl.col,col2:cl.col2,star:cl.star});"
Swap "tile(G.x+c*G.cs,G.y+r*G.cs,G.cs,it.L.ch,{col:it.L.col,gem:it.L.gem});" "tile(G.x+c*G.cs,G.y+r*G.cs,G.cs,it.L.ch,{col:it.L.col,col2:it.L.col2,star:it.L.star,gem:it.L.gem});"

# shop: each run leans toward 3 colors, some letters are two-colored
Swap "{t:'L',ch:pick(POOL),col:pick(COLOR_KEYS),frozen:false,sale:sale()}" "rollLetter()"
Swap "L[i]={t:'L',ch:pick('AAEEEIIOOU'),col:pick(COLOR_KEYS),frozen:false,sale:sale()};" "L[i]=rollLetter(pick('AAEEEIIOOU'));"
Swap "function rollShop(){" @'
const shopColor=()=>Math.random()<.8&&S.colors?pick(S.colors):pick(COLOR_KEYS);
function rollLetter(ch=pick(POOL)){const col=shopColor(); let col2=null; if(Math.random()<.12){col2=shopColor(); if(col2===col) col2=pick(COLOR_KEYS.filter(k=>k!==col));} return {t:'L',ch,col,col2,frozen:false,sale:sale()};}
function rollShop(){
'@
Swap "const priceOf=it=>it.t==='L'?(it.sale?1:letterCost(it.ch)):" "const priceOf=it=>it.t==='L'?(it.sale?1:letterCost(it.ch))+(it.col2?1:0):"
Swap "()=>({t:'L',ch:it.ch,col:it.col}))) return true;}" "()=>({t:'L',ch:it.ch,col:it.col,col2:it.col2}))) return true;}"
Swap "const sellValue=it=>it.t==='GRP'?it.n:(it.t==='L'||it.ch)?1+(it.gem?1:0):" "const sellValue=it=>it.t==='GRP'?it.n:(it.t==='L'||it.ch)?(it.star||1)+(it.gem?1:0):"
# new run: run colors, two-color starter
Swap "function newRun(writer,starter,scol=pick(COLOR_KEYS)){" "function newRun(writer,starter,scols){"
Swap "bench:Array(BENCH).fill(null),shop:{L:[],P:[],G:null},history:[],best:null,starter,needsAdvance:false,recipeMsg:null};" @'
bench:Array(BENCH).fill(null),shop:{L:[],P:[],G:null},history:[],best:null,starter,needsAdvance:false,recipeMsg:null};
  {const at=COLOR_KEYS.filter(isAttack).sort(()=>Math.random()-.5), df=COLOR_KEYS.filter(k=>!isAttack(k)).sort(()=>Math.random()-.5); S.colors=[at[0],at[1],df[0]];}
  if(!scols){scols=starterColors(starter,S.colors);}
'@
Swap "S.model.grid[2][c0+i]={t:'L',ch:starter[i],col:scol};" "S.model.grid[2][c0+i]={t:'L',ch:starter[i],col:scols[i]};"
Swap "function pickStarters(){const s=new Set(); while(s.size<3) s.add(pick(STARTERS)); const cs=COLOR_KEYS.slice().sort(()=>Math.random()-.5); return [...s].map((w,i)=>({w,col:cs[i]}));}" @'
function starterColors(w,pool){const a=pick((pool||COLOR_KEYS).filter(isAttack).concat(pool?[]:[])), b=pick(COLOR_KEYS.filter(k=>k!==a)); const cs=w.split('').map((_,i)=>i<2?a:b); return cs;}
function pickStarters(){const s=new Set(); while(s.size<3) s.add(pick(STARTERS)); const at=COLOR_KEYS.filter(isAttack).sort(()=>Math.random()-.5);
  return [...s].map((w,i)=>{const a=at[i%at.length], b=pick(COLOR_KEYS.filter(k=>k!==a)); return {w,cols:w.split('').map((_,j)=>j<2?a:b)};});}
'@
Swap "buttons.push({...r,on:()=>newRun(chosenWriter,w,sw.col)});" "buttons.push({...r,on:()=>newRun(chosenWriter,w,sw.cols)});"
Swap "tile(x+145-w.length*30+j*60,y+30,58,w[j],{col:sw.col});" "tile(x+145-w.length*30+j*60,y+30,58,w[j],{col:sw.cols[j]});"
Swap "    const sc=SCHOOLS[sw.col]; txt(``${sc.n}: ``${sc.d}``,x+145,y+130,'bold 21px Georgia',sc.col,'center');" "    const sc=SCHOOLS[sw.cols[0]], sc2=SCHOOLS[sw.cols[sw.cols.length-1]]; txt(sc.n+' '+sc.d+' + '+sc2.n+' '+sc2.d,x+145,y+130,'bold 18px Georgia','#f3ead7','center');"

# combine: drop a letter on the same letter (same colors, same stars) to add a star
Swap "      if(!ex){g[cell.r][cell.c]=it; paid(); snd(520,.04,'triangle',.04); return;}" @'
      if(!ex){g[cell.r][cell.c]=it; paid(); snd(520,.04,'triangle',.04); return;}
      if(canCombine(ex,it)){combine(ex,it); paid(); return;}
'@
Swap "      if(!ex){S.bench[bi]=it; paid(); return;}" @'
      if(!ex){S.bench[bi]=it; paid(); return;}
      if(ex.t==='L'&&canCombine(ex,it)){combine(ex,it); paid(); return;}
'@
Swap "function dropDrag(){" @'
const canCombine=(a,b)=>a&&b&&a.ch===b.ch&&a.col===b.col&&(a.col2||null)===(b.col2||null)&&(a.star||1)===(b.star||1)&&(a.star||1)<3;
function combine(into,from){into.star=(into.star||1)+1; if(!into.gem&&from.gem) into.gem=from.gem; snd(660,.1,'triangle',.06); setTimeout(()=>snd(990,.15,'triangle',.06),90); flash(into.ch+' combined: '+'★'.repeat(into.star-1));}
function dropDrag(){
'@

[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
