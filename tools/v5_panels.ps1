$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a.Substring(0,[Math]::Min(80,$a.Length)) }; $script:t = $script:t.Replace($a,$b) }
function Cut($start,$end,$new){ $i=$script:t.IndexOf($start); $j=$script:t.IndexOf($end,$i+1); if($i -lt 0 -or $j -lt 0){ $script:miss += "CUT "+$start; return }; $script:t=$script:t.Substring(0,$i)+$new+$script:t.Substring($j) }

# middle panel: your words with their meanings
Cut "  const wp={x:566,y:76,w:404,h:404};" "  const dp={x:984,y:76,w:376,h:404};" @'
  const wp={x:566,y:76,w:404,h:404}; rr(wp.x,wp.y,wp.w,wp.h,12,'#24222b','#3a3744');
  txt('Your words',wp.x+16,wp.y+24,'bold 18px Georgia','#f3ead7');
  {const pw=boardPower(PF), was=S.prevPower==null?pw:S.prevPower, d=pw-was;
   txt('Power '+pw,wp.x+wp.w-16,wp.y+24,'bold 18px Georgia','#ffd75e','right');
   if(d) txt((d>0?'+':'')+d+' since last fight',wp.x+wp.w-16,wp.y+44,'bold 12px Georgia',d>0?'#9fe0a8':'#ff8f8f','right');}
  let y=wp.y+66; const rows=[];
  for(const {a,b,result} of rec){txt(`${PIECE[a.id].name} + ${PIECE[b.id].name} become ${PIECE[result].name} next round`,wp.x+16,y,'bold 13px Georgia','#ffe066'); y+=22;}
  if(!PF.runs.length) wrap('Drag letters from the shop onto the grid to spell words. Every word across and down must be a real Scrabble word.',wp.w-32,'15px Georgia').forEach(l=>{txt(l,wp.x+16,y,'15px Georgia','#b9b1a0');y+=22;});
  const runs=[...PF.runs].sort((a,b)=>(a.valid-b.valid)||b.cells.length-a.cells.length);
  for(const run of runs){ if(y>wp.y+wp.h-40){txt('...',wp.x+16,y,'15px Georgia','#888');break;}
    const row={x:wp.x+8,y:y-14,w:wp.w-16,h:24,cells:run.cells};
    let x=wp.x+16; ctx.font='bold 18px Georgia'; ctx.textAlign='left'; ctx.textBaseline='middle'; ctx.lineJoin='round';
    for(const [r,c] of run.cells){const L2=S.model.grid[r][c]; ctx.lineWidth=4; ctx.strokeStyle='#120c10'; ctx.strokeText(L2.ch,x,y); ctx.fillStyle=SCHOOLS[L2.col].col; ctx.fillText(L2.ch,x,y); x+=ctx.measureText(L2.ch).width+2;}
    if(!run.valid){txt('not a word',x+12,y,'bold 13px Georgia','#ff6a5a'); y+=28; rows.push(row); continue;}
    const d=defOf(run.text); y+=20;
    for(const l of wrap(d===null?'looking up the meaning...':d,wp.w-44,'13px Georgia').slice(0,2)){txt(l,wp.x+26,y,'13px Georgia','#a9a196'); y+=16;}
    y+=10; row.h=y-row.y-6; rows.push(row);}
  {let total=0; for(const row of g) for(const x of row) if(x) total++; const idle=total-PF.cells.size;
   if(idle>0) txt(idle+' letter'+(idle>1?'s are':' is')+' not in a word yet',wp.x+16,wp.y+wp.h-16,'bold 13px Georgia','#e5a13a');}
  for(const row of rows) if(!drag&&inside(row)){rr(row.x,row.y,row.w,row.h,8,null,'#ffffff40',1.5); for(const [r,c] of row.cells) rr(G.x+c*G.cs+2,G.y+r*G.cs+2,G.cs-4,G.cs-4,8,null,'#ffffff',3);}
'@

# right panel: a short guide, or plain facts about what you point at
Cut "function drawDetail(dp){" "// --- battle drawing ---" @'
let DEFS={}; try{DEFS=JSON.parse(localStorage.getItem('wb.defs')||'{}');}catch(e){}
const defBusy=new Set();
function defOf(w){const k=w.toLowerCase(); if(DEFS[k]!==undefined) return DEFS[k];
  if(!defBusy.has(k)&&typeof fetch!=='undefined'&&!/test|fuzz|balance|parts/.test(location.search)){defBusy.add(k);
    fetch('https://api.dictionaryapi.dev/api/v2/entries/en/'+k).then(r=>r.ok?r.json():null).then(j=>{let d='';
      try{const m=j[0].meanings[0]; d=(m.partOfSpeech?'('+m.partOfSpeech+') ':'')+m.definitions[0].definition;}catch(e){}
      DEFS[k]=d||'A Scrabble word (no meaning found).'; try{localStorage.setItem('wb.defs',JSON.stringify(DEFS));}catch(e){}})
    .catch(()=>{DEFS[k]='(could not load the meaning)';});}
  return null;}
function drawDetail(dp){
  const h=hovered(); let L=[];
  if(!h){txt('How it works',dp.x+16,dp.y+24,'bold 18px Georgia','#f3ead7');
    let y=dp.y+54;
    for(const s of ['Spell real words. Every letter fires at the enemy on its own.','Same-color letters that touch form a group. Bigger groups hit harder and faster.','Long words and crossing letters are stronger.','Point at a letter, a word or an item to learn more.'])
      for(const l of wrap(s,dp.w-32,'14px Georgia')){txt(l,dp.x+16,y,'14px Georgia','#c9c1ae'); y+=20;}
    y+=12;
    COLOR_KEYS.forEach((k,i)=>{const sc=SCHOOLS[k], x=dp.x+16+(i%2)*176, yy=y+Math.floor(i/2)*46; rr(x,yy,168,40,8,sc.col,'#120c10',2);
      txt(sc.n+': '+sc.d,x+10,yy+14,'bold 14px Georgia','#120c10'); txt(sc.role,x+10,yy+30,'12px Georgia','#120c10');});
    return;}
  const letterHead=(ch,col,col2,star)=>{const sc=SCHOOLS[col]; return [[ch+'   '+PTS[ch]+' point'+(PTS[ch]>1?'s':'')+(star>1?'   '+'★'.repeat(star-1):''),'bold 24px Georgia',sc.col],
    [sc.n+' '+sc.role.toLowerCase()+': '+sc.d+(col2?'  +  '+SCHOOLS[col2].n+' '+SCHOOLS[col2].d:''),'bold 15px Georgia',sc.col]];};
  if(h.k==='C'){const sc=SCHOOLS[h.col]; L=[[sc.n+' paint','bold 22px Georgia',sc.col],['Drop it on a letter to make that letter '+sc.n+' ('+sc.d+').','14px Georgia','#e8dfcc']];}
  else if(h.k==='L'){L=letterHead(h.ch,h.col,h.col2,h.star); L.push([SCHOOLS[h.col].act,'14px Georgia','#e8dfcc']);
    if(h.col2) L.push(['Two colors: it joins both colors\' groups.','13px Georgia','#c9c1ae']);
    L.push(['Drop the same letter on it to combine them (up to 3 stars).','13px Georgia','#9a93a6']);
    if(h.gem) L.push([GEMS[h.gem].n+': '+GEMS[h.gem].d,'13px Georgia',GEMS[h.gem].col]); if(h.price) L.push(['Costs '+h.price+' gold','bold 14px Georgia','#ffd75e']);}
  else if(h.k==='P') L=pieceLines(h.id,h.lvl).slice(0,3);
  else if(h.k==='G') L=[[GEMS[h.id].n,'bold 22px Georgia',GEMS[h.id].col],[GEMS[h.id].d,'14px Georgia','#e8dfcc'],['Drag it onto a letter.','13px Georgia','#9a93a6']];
  else if(h.k==='X') L=[['More room','bold 20px Georgia','#cfe8d0'],['Click to add a '+(h.side==='left'||h.side==='right'?'column':'row')+' on the '+h.side+' for '+expandCost()+' gold.','14px Georgia','#e8dfcc']];
  else {L=letterHead(h.ch,h.col,h.col2,h.star);
    const cl=PF.cells.get(h.r+','+h.c);
    if(!cl) L.push(['Not in a real word yet, so it does nothing.','bold 14px Georgia','#e5a13a']);
    else {for(const u of PF.words.filter(u=>u.cells[0]===cl)){const st=u.st, g2=u.group;
        L.push([`Fires every ${st.cd.toFixed(1)}s: ${fxSummary(st)}`,'14px Georgia','#e8dfcc']);
        L.push([`${SCHOOLS[g2.school].n} group of ${g2.cells.length}: +${pct(st.sizeF-1)} power, ${pct(st.conn-1)} faster`,'13px Georgia','#c9c1ae']);
        for(const r of g2.reacts) L.push([`Touches ${SCHOOLS[r.with].n}: ${r.n}. ${r.d}`,'13px Georgia','#ffd9a0']);}
      if(cl.nw>1) L.push(['Two words cross here, so it is worth double.','13px Georgia','#c9c1ae']);
      if(h.gem) L.push([GEMS[h.gem].n+': '+GEMS[h.gem].d,'13px Georgia',GEMS[h.gem].col]);
      if(h.piece) L.push([PIECE[h.piece.id].name+': '+PIECE[h.piece.id].d(LV[h.piece.lvl]),'13px Georgia',PIECE[h.piece.id].color]);
      for(const run of PF.wordRuns) if(run.cells.some(([a,b])=>a===h.r&&b===h.c)){const d=defOf(run.text); L.push([run.text,'bold 16px Georgia','#f3ead7'],[d===null?'looking up the meaning...':d,'13px Georgia','#a9a196']);}}}
  let y=dp.y+24;
  for(const [s,f,c] of L){ for(const l of wrap(s,dp.w-32,f)){ if(y>dp.y+dp.h-10) return; const sz=parseInt(f.match(/(\d+)px/)[1]);
    txt(l,dp.x+16,y,f,c,'left','middle'); y+=sz+7;} y+=3;}
}

'@
# quieter shop labels
Swap "txt('same piece + same stars = upgrade',876,642,'12px Georgia','#8f887c','right');" ""
[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
