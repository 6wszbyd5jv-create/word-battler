# Version 4 core: letters fight in same-color groups, not words.
$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a.Substring(0,[Math]::Min(70,$a.Length)) }; $script:t = $script:t.Replace($a,$b) }
function Cut($start,$end,$new){ $i=$script:t.IndexOf($start); $j=$script:t.IndexOf($end,$i+1); if($i -lt 0 -or $j -lt 0){ $script:miss += "CUT "+$start; return }; $script:t=$script:t.Substring(0,$i)+$new+$script:t.Substring($j) }

Cut 'const SCHOOLS={' 'const COLOR_KEYS' @'
// Colors. Internal keys stay from v2. Attacks: strike=Red, flame=Orange, venom=Green, spark=Blue. Defenses: ward=Yellow, bloom=Pink.
// Same-color letters that touch (up, down, left, right) form one group, and each group fires as one.
const SCHOOLS={
strike:{n:'Red',col:'#e8463a',d:'Hits',role:'Attack',cd:2.5,fx:[['dmg',.7]],act:'Attack. Hits the enemy right away.'},
flame:{n:'Orange',col:'#f08218',d:'Burn',role:'Attack',cd:3,fx:[['burn',.45]],act:'Attack. Sets the enemy on fire. Burn is fast, then fades. While they burn, their healing is cut.'},
venom:{n:'Green',col:'#38b848',d:'Poison',role:'Attack',cd:3.5,fx:[['poison',.12]],act:'Attack. Poison stacks up, never fades, and goes right through Shield.'},
spark:{n:'Blue',col:'#3a7ef0',d:'Ice',role:'Attack',cd:3,fx:[['dmg',.35],['slow',1.6]],act:'Attack. An ice shot that hits and slows one enemy group.'},
ward:{n:'Yellow',col:'#e8c020',d:'Shield',role:'Defense',cd:3,fx:[['shield',.62]],act:'Defense. Gives you a Shield that soaks up hits and half of any Burn.'},
bloom:{n:'Pink',col:'#e650b0',d:'Heal',role:'Defense',cd:3.5,fx:[['heal',.8]],act:'Defense. Heals you and washes off Poison and Burn.'},
};
'@
Swap "const BEATS={ward:'strike',strike:'bloom',bloom:'venom',venom:'ward'};" @'
const BEATS={};
// Reactions: when two groups of these colors touch, both get an extra effect.
const REACT={
'flame+venom':{n:'Toxic smoke',d:'Orange also adds Poison, and Green also adds Burn.'},
'flame+spark':{n:'Steam',d:'Orange and Blue shots also hit for a little.'},
'strike+ward':{n:'Spikes',d:'Red hits 30% harder while you have Shield.'},
'bloom+venom':{n:'Leech',d:'Green shots also heal you a little.'},
'spark+strike':{n:'Shatter',d:'Red hits 50% harder while an enemy group is slowed.'},
'bloom+ward':{n:'Blessing',d:'Healing past full health becomes Shield, and Yellow also heals a little.'},
};
const reactKey=(a,b)=>[a,b].sort().join('+');
const STAR_MUL=[1,1,1.8,2.6];
const isAttack=k=>SCHOOLS[k].role==='Attack';
const hasCol=(cl,k)=>cl.col===k||cl.col2===k;
'@

Cut 'function wordStats(w,f){' '// ---------- AI opponents' @'
function groupStats(g,f){
  const sc=SCHOOLS[g.school], n=g.cells.length;
  const cross=f.writer==='editor'?1.8:1.5, crossR=f.rules.includes('cross')?cross+.7:cross;
  let base=0, len=0;
  for(const cl of g.cells){let L=cl.wlen+(cl.gem==='topaz'?1:0); if(f.writer==='poet'&&L>=5) L++; const lf=(1+L*L/10)/1.9; len+=lf;
    base+=tileVal(cl.ch)*STAR_MUL[cl.star||1]*lf*(cl.nw>1?crossR:1)*(cl.col2?.7:1);}
  const sizeF=1+.15*(n-1);
  let amt=1,spd=0,burnF=0,poisF=0,healF=0,shieldF=0,slowF=0,chargeX=0,twin=0,crit=0,leech=0,dotAmp=0,healAmp=0,linkAmp=0,startCharge=0;
  const pcs=new Set();
  for(const cl of g.cells){const m=cl.mods; for(const k of cl.pids) pcs.add(k);
    amt+=m.amt||0; spd+=m.spd||0; burnF+=m.burnF||0; poisF+=m.poisF||0; healF+=m.healF||0; shieldF+=m.shieldF||0; slowF+=m.slowF||0;
    chargeX+=m.chargeX||0; twin+=m.twin||0; crit+=m.crit||0; leech+=m.leech||0; dotAmp+=m.dotAmp||0; healAmp+=m.healAmp||0; linkAmp+=m.linkAmp||0; startCharge+=m.startCharge||0;
    if(cl.wlen>=6) amt+=m.longAmt||0; if(cl.wlen>=5) spd+=m.longSpd||0;}
  if(f.rules.includes('harmony')){let v=0; for(const cl of g.cells) if(VOWELS.includes(cl.ch)) v++; shieldF+=v; healF+=v;}
  if(f.writer==='speed'){spd+=.1; startCharge+=1;}
  if(f.rules.includes('tempo')) spd+=.15;
  if(f.rules.includes('short')&&n<=3) amt+=1;
  const m=base*sizeF*amt*POWER;
  const stars=g.cells.reduce((s,c)=>s+((c.star||1)-1),0), crosses=g.cells.filter(c=>c.nw>1).length;
  return {L:{n:sc.n},fx:sc.fx,cd:sc.cd*Math.max(.35,1-spd),m,tm:1,lenF:len/n,sizeF,base:Math.round(base),amt,linkF:0,colF:1,match:n,off:{},stars,crosses,
    reactAmp:1+linkAmp+(f.writer==='editor'?.5:0),
    burnF,poisF,healF,shieldF,hitF:0,slowF,chargeX,twin:Math.min(.9,twin),crit:Math.min(.9,crit),leech,dotAmp,healAmp,
    pass:0,startCharge,pieces:[...pcs],spd};
}
function buildFighter(model){
  const runs=getRuns(model.grid), valid=runs.filter(r=>r.valid), cells=new Map();
  for(const run of valid) for(const [r,c] of run.cells){const k=r+','+c, L=model.grid[r][c];
    if(!cells.has(k)) cells.set(k,{ch:L.ch,col:L.col||'strike',col2:L.col2||null,star:L.star||1,gem:L.gem||null,r,c,mods:{},pids:[],wlen:0,nw:0});
    const cl=cells.get(k); cl.wlen=Math.max(cl.wlen,run.cells.length); cl.nw++;}
  for(const p of model.pieces){const d=PIECE[p.id]; for(const [r,c] of pieceCells(p)){const cl=cells.get(r+','+c); if(!cl) continue; cl.pids.push(p.id);
    for(const k in d.fx) cl.mods[k]=(cl.mods[k]||0)+d.fx[k]*LV[p.lvl];}}
  for(const cl of cells.values()) if(cl.gem){const fx=GEMS[cl.gem].fx; for(const k in fx) cl.mods[k]=(cl.mods[k]||0)+fx[k];}
  // groups: same-color letters that touch
  const groups=[];
  for(const k of COLOR_KEYS){const seen=new Set();
    for(const cl of cells.values()){ if(!hasCol(cl,k)||seen.has(cl)) continue;
      const list=[], q=[cl]; seen.add(cl);
      while(q.length){const x=q.pop(); list.push(x); for(const [dr,dc] of [[1,0],[-1,0],[0,1],[0,-1]]){const y=cells.get((x.r+dr)+','+(x.c+dc)); if(y&&!seen.has(y)&&hasCol(y,k)){seen.add(y); q.push(y);}}}
      list.sort((a,b)=>a.r-b.r||a.c-b.c);
      const cr=list.reduce((s,x)=>s+x.r,0)/list.length, cc=list.reduce((s,x)=>s+x.c,0)/list.length;
      const hub=list.reduce((a,x)=>(x.r-cr)**2+(x.c-cc)**2<(a.r-cr)**2+(a.c-cc)**2?x:a);
      groups.push({text:list.map(x=>x.ch).join(''),school:k,cells:[hub,...list.filter(x=>x!==hub)],links:[],reacts:[],st:null});}}
  const touch=(a,b)=>a.cells.some(x=>b.cells.some(y=>x===y||Math.abs(x.r-y.r)+Math.abs(x.c-y.c)===1));
  for(const a of groups) for(const b of groups) if(a!==b&&a.school!==b.school&&touch(a,b)){a.links.push(b); const R=REACT[reactKey(a.school,b.school)]; if(R&&!a.reacts.some(x=>x.key===reactKey(a.school,b.school))) a.reacts.push({key:reactKey(a.school,b.school),with:b.school,n:R.n,d:R.d});}
  const f={cells,words:groups,runs,wordRuns:valid,pieces:model.pieces,name:model.name||'',writer:model.writer||null,rules:model.rules||[],gw:model.gw||START_W,gh:model.gh||START_H,ox:0,oy:0,cs:40,
    shield0:0,thorns0:0};
  f.has=id=>f.rules.includes(id);
  for(const g of groups) g.st=groupStats(g,f);
  for(const cl of cells.values()){f.shield0+=cl.mods.shieldS||0; f.thorns0+=cl.mods.thornsS||0;}
  return f;
}

'@

# reactions and the new heal rule
Swap "  if(!(a>0)) return; a*=(s.f.writer==='monk'?1.4:1)*(1+(w?w.st.healAmp:0))*(s.wound>0?.35:1)*" "  if(!(a>0)) return; a*=(s.f.writer==='monk'?1.4:1)*(1+(w?w.st.healAmp:0))*(s.burn>1?.6:1)*"
Swap "  if(w&&w.school==='bloom'&&w.st.fx===SCHOOLS.bloom.fx){s.poison=Math.max(0,s.poison-a*.12); s.burn=Math.max(0,s.burn-a*.18);}" "  if(w&&w.school==='bloom'){s.poison=Math.max(0,s.poison-a*.12); s.burn=Math.max(0,s.burn-a*.18);}"
Swap "  if(s.f.has('overflow')&&a>h) s.shield+=a-h;" "  if((s.f.has('overflow')||(w&&w.school==='bloom'&&w.reacts.some(r=>r.key==='bloom+ward')))&&a>h) s.shield+=a-h;"
Swap "  damage(foe,a,'hit'); if(w.school==='strike') foe.wound=3; note('hit',a,w,{crit:VOL&&VOL.crit});" "  if(w.school==='strike'&&w.reacts){for(const r of w.reacts){if(r.key==='strike+ward'&&me.shield>0) a*=1+.3*w.st.reactAmp; if(r.key==='spark+strike'&&foe.f.words.some(x=>x.slow>0||x.freeze>0)) a*=1+.5*w.st.reactAmp;}}`n  damage(foe,a,'hit'); note('hit',a,w,{crit:VOL&&VOL.crit});"
Swap "  if(st.chargeX){note('charge',0,null,{words:w.links}); for(const lw of w.links) charge(lw,st.chargeX);}" @'
  if(st.chargeX){note('charge',0,null,{words:w.links}); for(const lw of w.links) charge(lw,st.chargeX);}
  for(const r of w.reacts||[]){const ra=st.reactAmp*cm;
    if(r.key==='flame+venom'){ if(w.school==='flame') applyPoison(me,foe,w,.035*m*ra); else applyBurn(me,foe,w,.12*m*ra);}
    else if(r.key==='flame+spark') hit(me,foe,w,.18*m*ra);
    else if(r.key==='bloom+venom'&&w.school==='venom') heal(me,w,.2*m*ra);
    else if(r.key==='bloom+ward'&&w.school==='ward') heal(me,w,.2*m*ra);}
'@
[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
