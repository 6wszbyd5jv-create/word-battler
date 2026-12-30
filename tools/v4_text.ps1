# Version 4 text and panels.
$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a.Substring(0,[Math]::Min(70,$a.Length)) }; $script:t = $script:t.Replace($a,$b) }
function Cut($start,$end,$new){ $i=$script:t.IndexOf($start); $j=$script:t.IndexOf($end,$i+1); if($i -lt 0 -or $j -lt 0){ $script:miss += "CUT "+$start; return }; $script:t=$script:t.Substring(0,$i)+$new+$script:t.Substring($j) }

Cut 'function letterLines(ch,col=' 'function pieceLines(id,lvl){' @'
function letterLines(ch,col='strike',col2=null,star=1){
  const sc=SCHOOLS[col], L=[[ch+'  '+PTS[ch]+' points'+(star>1?'  '+'★'.repeat(star-1):''),'bold 26px Georgia',sc.col],[sc.n+' ('+sc.role+'): '+sc.d,'bold 16px Georgia',sc.col],[sc.act,'14px Georgia','#e8dfcc']];
  if(col2){const s2=SCHOOLS[col2]; L.push(['Also '+s2.n+' ('+s2.role+'): '+s2.act,'14px Georgia',s2.col],['A two-color letter joins both colors\' groups, at 70% strength in each. Great where two words of different colors cross.','13px Georgia','#c9c1ae']);}
  L.push(['Touching letters of the same color join one group and fire together. Each extra letter makes the whole group 15% stronger.','13px Georgia','#c9c1ae']);
  L.push(['Drop the same letter (same colors, same stars) on it to combine them: up to 3 stars.','13px Georgia','#9a93a6']);
  return L;
}
function wordLines(w){const st=w.st, n=w.cells.length, L=[[`${st.L.n} group of ${n}: ${w.text}, every ${st.cd.toFixed(2)}s`,'bold 15px Georgia',SCHOOLS[w.school].col],
  [fxSummary(st),'13px Georgia','#e8dfcc'],[`Power ${r1(st.m)} = letters ${st.base} x size ${r1(st.sizeF)}`+(st.amt>1.001?` x pieces ${r1(st.amt)}`:''),'12px Georgia','#a9a196']];
  for(const r of w.reacts||[]) L.push([`Touching ${SCHOOLS[r.with].n}: ${r.n}. ${r.d}`,'12px Georgia','#ffd9a0']);
  const ex=[]; if(st.crit) ex.push(pct(st.crit)+' crit'); if(st.twin) ex.push(pct(st.twin)+' fire twice'); if(st.leech) ex.push(pct(st.leech)+' leech'); if(st.chargeX) ex.push('charges touching groups '+r1(st.chargeX)+'s'); if(st.slowF) ex.push('slows '+r1(st.slowF)+'s');
  if(ex.length) L.push(['Pieces: '+ex.join(', '),'12px Georgia','#c9b6ff']); return L;}
'@

# the group list replaces the word list
Cut "  const runs=[...PF.runs].sort((a,b)=>b.valid-a.valid);" "  const dp={x:984,y:76,w:376,h:404};" @'
  if(!PF.runs.length) wrap('Drag letters from the shop onto the grid. Every word across and down must be a real Scrabble word. Touching letters of the same color join one group and fire together. Bigger groups hit much harder.',wp.w-32,'14px Georgia').forEach(l=>{txt(l,wp.x+16,y,'14px Georgia','#b9b1a0');y+=20;});
  else {let x=wp.x+16; ctx.font='bold 12px Georgia';
    for(const run of [...PF.runs].sort((a,b)=>a.valid-b.valid)){const s2=run.text+(run.valid?'':' ✗'), tw=ctx.measureText(s2).width+8; if(x+tw>wp.x+wp.w-12){x=wp.x+16; y+=16;} txt(s2,x,y,'bold 12px Georgia',run.valid?'#cfc6b3':'#ff6a5a','left'); x+=tw;}
    y+=22;}
  for(const g of [...PF.words].sort((a,b)=>b.st.m-a.st.m)){ if(y>wp.y+wp.h-30){txt('...',wp.x+16,y,'14px Georgia','#888');break;}
    const st=g.st, c=SCHOOLS[g.school].col;
    rr(wp.x+16,y-8,16,16,4,c,'#120c10',1.5);
    txt(`${st.L.n} x${g.cells.length}`,wp.x+40,y,'bold 15px Georgia',c);
    txt(`Power ${Math.round(st.m)}, every ${st.cd.toFixed(1)}s`,wp.x+130,y,'13px Georgia','#e8dfcc');
    let px=wp.x+wp.w-16; for(const id of st.pieces.slice().reverse()){rr(px-12,y-6,12,12,3,PIECE[id].color,'#000',1);px-=16;}
    y+=16; {let cx=wp.x+130; ctx.font='bold 11px Georgia'; for(const [s2,c2] of bonusChips(st)){const tw=ctx.measureText(s2).width+10; if(cx+tw>wp.x+wp.w-8) break; rr(cx,y-7,tw,15,5,'#1a1820',c2,1); txt(s2,cx+5,y+1,'bold 11px Georgia',c2,'left'); cx+=tw+4;}}
    y+=16; for(const l of wrap(fxSummary(st)+(g.reacts.length?'  ·  '+g.reacts.map(r=>r.n).join(', '):''),wp.w-146,'12px Georgia')){txt(l,wp.x+130,y,'12px Georgia','#a9a196'); y+=15;} y+=6;}
'@
Swap "txt('Your words',wp.x+16,wp.y+20,'bold 17px Georgia','#f3ead7');" "txt('Your groups',wp.x+16,wp.y+20,'bold 17px Georgia','#f3ead7');"

# color guide replaces the wheel
Cut '// The counter loop. Each arrow points' 'function colorCounts(' @'
// Color guide: 4 attacks, 2 defenses, and the simple rules between them
function drawWheel(cx,cy,R,big){
  const at=['strike','flame','venom','spark'], df=['ward','bloom'], w=big?84:66, h=big?46:34, gap=6;
  txt(big?'Colors':'Colors',cx,cy-R-(big?6:0),'bold '+(big?17:13)+'px Georgia','#f3ead7','center');
  const row=(keys,y,label)=>{const tot=keys.length*w+(keys.length-1)*gap; let x=cx-tot/2; txt(label,cx,y-10,'bold 11px Georgia','#a9a196','center');
    for(const k of keys){const sc=SCHOOLS[k]; rr(x,y,w,h,8,sc.col,'#120c10',2); txt(sc.n,x+w/2,y+(big?15:12),'bold '+(big?14:11)+'px Georgia','#120c10','center'); txt(sc.d,x+w/2,y+(big?33:25),(big?'12':'10')+'px Georgia','#120c10','center'); x+=w+gap;}};
  row(at,cy-R+(big?24:18),'ATTACK'); row(df,cy-R+(big?94:72),'DEFENSE');
  if(big){const tips=['Shield soaks up hits, and half of Burn.','Poison goes right through Shield.','Heal washes off Poison and Burn.','While you burn, healing is cut.','Ice slows the group it hits.','Touching groups of some color pairs react.'];
    tips.forEach((s,i)=>txt(s,cx,cy-R+160+i*17,'12px Georgia','#c9c1ae','center'));}
}
'@
Swap "  if(!h){drawWheel(dp.x+dp.w/2,dp.y+140,78,true);`n    let y=dp.y+336;" "  if(!h){drawWheel(dp.x+dp.w/2,dp.y+30,0,true);`n    let y=dp.y+322;"
Swap "'A word does what its FIRST letter\'s color does. More letters of that color = stronger.'," "'Same-color letters that touch form a group that fires as one. Bigger groups = much stronger.',"
Swap "'Long words and crossings are strong in any color. Point at anything to learn more.'" "'Long words, crossing letters and stars add power too. Point at anything to learn more.'"
Swap "  drawWheel(cx,300,70,false);" "  drawWheel(cx,200,0,false);"
Swap "else if(h.k==='L'){L=letterLines(h.ch,h.col);" "else if(h.k==='L'){L=letterLines(h.ch,h.col,h.col2,h.star);"
Swap "else {L=letterLines(h.ch,h.col).slice(0,3);" "else {L=letterLines(h.ch,h.col,h.col2,h.star).slice(0,3);"
Swap "return {k:'L',ch:it.ch,col:it.col,price:priceOf(it)};}" "return {k:'L',ch:it.ch,col:it.col,col2:it.col2,price:priceOf(it)};}"
Swap "return it.t==='L'?{k:'L',ch:it.ch,col:it.col,gem:it.gem}:" "return it.t==='L'?{k:'L',ch:it.ch,col:it.col,col2:it.col2,star:it.star,gem:it.gem}:"
Swap "if(L) return {k:'B',r:c.r,c:c.c,ch:L.ch,col:L.col,gem:L.gem,piece:p};" "if(L) return {k:'B',r:c.r,c:c.c,ch:L.ch,col:L.col,col2:L.col2,star:L.star,gem:L.gem,piece:p};"

# why you lost
Cut '  const ctr=Object.keys(BEATS).find' '}' @'
  const tips={strike:'Yellow Shield soaks up hits.',flame:'Yellow Shield blocks half of Burn, and Pink Heal washes it off.',venom:'Pink Heal washes off Poison. Shield does not stop it.',spark:'Bigger groups shrug off slows. Fast Red hits also help.',ward:'Green Poison goes right through Shield.',bloom:'Orange Burn cuts healing.'};
  return `${who}: ${colName(top.school)} group of ${top.cells.length} (${top.text}) did ${Math.round(dealt(top))} damage (${how}).`+(win<0?' '+tips[top.school]:'');
'@
Swap "  const side=win>=0?SP:SE, words=[...side.f.words].sort((a,b)=>dealt(b)-dealt(a)), top=words[0];`n  const who=win>=0?'Your best word':'Their best word';" "  const side=win>=0?SP:SE, words=[...side.f.words].sort((a,b)=>dealt(b)-dealt(a)), top=words[0];`n  const who=win>=0?'Your best group':'Their best group';"

# Fight warning when there is no attack
Swap "   const bad=pf.runs.filter(r=>!r.valid).map(r=>r.text), idle=total-pf.cells.size;" "   const bad=pf.runs.filter(r=>!r.valid).map(r=>r.text), idle=total-pf.cells.size, noAtk=pf.cells.size>0&&!pf.words.some(g=>isAttack(g.school));"
Swap "   if((bad.length||idle>0)&&performance.now()-fightWarn>5000){fightWarn=performance.now();" "   if((bad.length||idle>0||noAtk)&&performance.now()-fightWarn>5000){fightWarn=performance.now(); if(noAtk){flash('No attack colors! Shield and Heal alone cannot win. Press Fight again to go anyway.'); return;}"

# help text
Swap "['Colors','Every letter tile has a color. A word does what its FIRST letter\'s color does, and each other letter of that color in the word gives +20% power. Red hits. Blue shields. Green poisons. Pink heals. Orange burns. Yellow speeds up the words it crosses. A letter of another color adds a little of its own color to the word. Paint in the shop recolors a letter.']," "['Colors and groups','Every letter has a color. Same-color letters that touch, up, down, left or right, form a group that fires as one. Each extra letter makes the whole group 15% stronger. Attacks: Red hits, Orange burns, Green poisons, Blue shoots ice that slows. Defenses: Yellow shields, Pink heals. Some letters have two colors and join both groups. Paint recolors a letter.'],"
Swap "['Power and counters','A word gets stronger from its letters\' Scrabble points, its length, matching colors and crossings. Colors counter each other in a loop: Blue Shield beats Red hits. Red hits cut Pink healing in half. Pink healing washes off Green Poison. Green Poison goes through Blue Shield.']," "['Power and reactions','A letter is stronger with more Scrabble points, longer words, and where two words cross. Drop the same letter on itself to combine it, up to 3 stars. When groups of certain colors touch they react, like Orange + Green making Toxic smoke. Shield soaks up hits. Poison goes through Shield. Heal washes off Poison. Burn cuts healing.'],"
Swap "['Pieces and gems','Pieces sit on letters and buff the words there." "['Pieces and gems','Pieces sit on letters and buff the groups there."

# writers and rules that talked about words
Swap "editor:{n:'Editor',col:'#3ab0a0',d:'Crossings. Crossing bonuses +50%, and Strike gets +25% (not 15%) per crossing word.'}" "editor:{n:'Editor',col:'#3ab0a0',d:'Crossings and reactions. Letters where words cross are worth 1.8x (not 1.5x), and reactions are 50% stronger.'}"
Swap "speed:{n:'Speedwriter',col:'#e0c040',d:'All words start fights 1s charged. Spark words fire 20% faster.'}" "speed:{n:'Speedwriter',col:'#e0c040',d:'All groups fire 10% faster and start each fight 1s charged.'}"
Swap "{id:'epic',n:'Epic Verse',d:'Words of 6+ letters fire twice.'}" "{id:'epic',n:'Epic Verse',d:'Groups of 6+ letters fire twice.'}"
Swap "{id:'harmony',n:'Vowel Harmony',d:'Each vowel inside a word adds +1 Shield and +1 Heal when that word fires.'}" "{id:'harmony',n:'Vowel Harmony',d:'Each vowel in a group adds +1 Shield and +1 Heal when that group fires.'}"
Swap "{id:'short',n:'Short and Sweet',d:'Words of 2-3 letters get +100% power.'}" "{id:'short',n:'Short and Sweet',d:'Groups of 1-3 letters get +100% power.'}"
Swap "{id:'cross',n:'Crossroads',d:'Crossing bonuses are doubled.'}" "{id:'cross',n:'Crossroads',d:'Letters where words cross are worth much more (+0.7x).'}"
Swap "{id:'tempo',n:'Tempo',d:'All your words fire 15% faster.'}" "{id:'tempo',n:'Tempo',d:'All your groups fire 15% faster.'}"

[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
