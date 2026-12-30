# One-time patch: switch Word Battler from letter schools to tile colors.
$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a.Substring(0,[Math]::Min(70,$a.Length)) }; $script:t = $script:t.Replace($a,$b) }
function Cut($start,$end,$new){ $i=$script:t.IndexOf($start); $j=$script:t.IndexOf($end,$i+1); if($i -lt 0 -or $j -lt 0){ $script:miss += "CUT "+$start; return }; $script:t=$script:t.Substring(0,$i)+$new+$script:t.Substring($j) }

# 1. colors replace schools and letter moves
Cut 'const SCHOOLS={' 'const SH={' @'
// Colors. Internal keys stay from v2 (strike=Red, ward=Blue, venom=Green, bloom=Pink, flame=Orange, spark=Yellow).
// A word's color is the color most of its tiles have. The loop: Blue beats Red beats Pink beats Green beats Blue.
const SCHOOLS={
strike:{n:'Red',col:'#e8463a',d:'Hits',cd:2.5,fx:[['dmg',.8]],splash:'hitF',sk:.8,act:'Hits the enemy. Hits cut their healing in half for 3s.'},
ward:{n:'Blue',col:'#3a7ef0',d:'Shield',cd:3,fx:[['shield',1]],splash:'shieldF',sk:1,act:'Gives you Shield. Shield blocks hits and halves Burn.'},
venom:{n:'Green',col:'#38b848',d:'Poison',cd:3.5,fx:[['poison',.12]],splash:'poisF',sk:.12,act:'Poisons the enemy. Poison goes through Shield and never fades.'},
bloom:{n:'Pink',col:'#e650b0',d:'Heal',cd:3.5,fx:[['heal',.9]],splash:'healF',sk:.9,act:'Heals you and washes off 30% of your Poison and Burn.'},
flame:{n:'Orange',col:'#f08218',d:'Burn',cd:3,fx:[['burn',.3]],splash:'burnF',sk:.3,act:'Burns the enemy. Shield halves Burn, and healing washes it off.'},
spark:{n:'Yellow',col:'#e8c020',d:'Speed',cd:3.5,fx:[['dmg',.25],['chargeLinks',1]],splash:'spd',sk:.05,act:'A small hit, and words crossing it charge 1s.'},
};
const COLOR_KEYS=Object.keys(SCHOOLS);
const BEATS={ward:'strike',strike:'bloom',bloom:'venom',venom:'ward'};
const PTS={A:1,B:3,C:3,D:2,E:1,F:4,G:2,H:4,I:1,J:8,K:5,L:1,M:3,N:1,O:1,P:3,Q:10,R:1,S:1,T:1,U:1,V:4,W:4,X:8,Y:4,Z:10};
const tileVal=ch=>PTS[ch]+2;
const POWER=.65;
'@
Swap "const letterCost=ch=>'FHVWYKJXQZ'.includes(ch)?3:2;" "const letterCost=ch=>PTS[ch]<=1?2:PTS[ch]<=4?3:4;"
Swap "const schoolOf=ch=>LETTERS[ch].s;`nconst scol=ch=>SCHOOLS[schoolOf(ch)].col;" "const colName=c=>SCHOOLS[c].n;"

# 2. word power from letters, length, color match and crossings
Cut 'function wordStats(w,f){' 'function buildFighter(model){' @'
function wordStats(w,f){
  const L=w.cells.length, sc=SCHOOLS[w.school];
  let lenEff=L; for(const cl of w.cells) if(cl.gem==='topaz') lenEff++; if(f.writer==='poet'&&L>=5) lenEff++;
  const lenF=(1+lenEff*lenEff/10)/1.9;
  let base=0; for(const cl of w.cells) base+=tileVal(cl.ch);
  const match=w.cells.filter(c=>c.col===w.school).length, colF=1+.2*(match-1);
  let amt=1,spd=0,slowF=0,chargeX=0,twin=0,crit=0,leech=0,dotAmp=0,healAmp=0,linkAmp=0,startCharge=0;
  const fl={hitF:0,shieldF:0,poisF:0,healF:0,burnF:0,spd:0}, off={};
  for(const cl of w.cells) if(cl.col!==w.school){const o=SCHOOLS[cl.col]; fl[o.splash]+=o.splash==='spd'?o.sk:tileVal(cl.ch)*o.sk*.5; off[cl.col]=(off[cl.col]||0)+1;}
  let {hitF,shieldF,poisF,healF,burnF}=fl; spd+=fl.spd;
  if(f.rules.includes('harmony')){let v=0; for(let i=1;i<L;i++) if(VOWELS.includes(w.text[i])) v++; shieldF+=v; healF+=v;}
  const pcs=new Set();
  for(const cl of w.cells){const m=cl.mods; for(const k of cl.pids) pcs.add(k);
    amt+=m.amt||0; spd+=m.spd||0; burnF+=m.burnF||0; poisF+=m.poisF||0; healF+=m.healF||0; shieldF+=m.shieldF||0; slowF+=m.slowF||0;
    chargeX+=m.chargeX||0; twin+=m.twin||0; crit+=m.crit||0; leech+=m.leech||0; dotAmp+=m.dotAmp||0; healAmp+=m.healAmp||0; linkAmp+=m.linkAmp||0; startCharge+=m.startCharge||0;
    if(L>=6) amt+=m.longAmt||0; if(L>=5) spd+=m.longSpd||0;}
  const linkF=w.links.length*(f.writer==='editor'?.25:.15)*(f.rules.includes('cross')?2:1)*(1+linkAmp); amt+=linkF;
  if(f.writer==='speed'&&w.school==='spark') spd+=.2;
  if(f.writer==='speed') startCharge+=1;
  if(f.rules.includes('tempo')) spd+=.15;
  if(f.rules.includes('short')&&L<=3) amt+=.6;
  const m=base*lenF*colF*amt*POWER;
  return {L:{n:sc.n},fx:sc.fx,cd:sc.cd*Math.max(.35,1-spd),m,tm:1,lenF,colF,match,base,amt,linkF,off,
    burnF,poisF,healF,shieldF,hitF,slowF,chargeX,twin:Math.min(.9,twin),crit:Math.min(.9,crit),leech,dotAmp,healAmp,
    pass:0,startCharge,pieces:[...pcs],spd};
}
function wordColor(cells){const n={}; for(const c of cells) n[c.col]=(n[c.col]||0)+1; let best=cells[0].col; for(const k in n) if(n[k]>n[best]) best=k; return best;}
'@
Swap "if(!cells.has(k)) cells.set(k,{ch:L.ch,gem:L.gem||null,r,c,mods:{},pids:[]});}" "if(!cells.has(k)) cells.set(k,{ch:L.ch,col:L.col||'strike',gem:L.gem||null,r,c,mods:{},pids:[]});}"
Swap "const words=valid.map(run=>({text:run.text,dir:run.dir,school:schoolOf(run.text[0]),cells:run.cells.map(([r,c])=>cells.get(r+','+c)),links:[],st:null}));" "const words=valid.map(run=>{const cs=run.cells.map(([r,c])=>cells.get(r+','+c)); return {text:run.text,dir:run.dir,school:wordColor(cs),cells:cs,links:[],st:null};});"

# 3. AI opponents use colors
Swap "function tryPlace(grid,word,sr,sc,dr,dc,gw,gh){" "function tryPlace(grid,word,sr,sc,dr,dc,gw,gh,colFn){"
Swap "else {grid[r][c]={ch:word[i]}; placed.push([r,c]);}}" "else {grid[r][c]={ch:word[i],col:colFn?colFn():'strike'}; placed.push([r,c]);}}"
Swap "const target=Math.min(34,5+Math.round(2.4*(round-1)));" "const target=Math.min(34,4+Math.round(2*(round-1)));"
Swap "const writer=R(Object.keys(WRITERS)), sch=Object.keys(SCHOOLS), favor=new Set([R(sch),R(sch)]);`n  const wants=w=>favor.has(schoolOf(w[0]));`n  const choose=list=>{for(let k=0;k<14;k++){const w=R(list); if(wants(w)||k===13) return w;} };" "const writer=R(Object.keys(WRITERS)), favor=[R(COLOR_KEYS),R(COLOR_KEYS)];`n  const choose=list=>R(list);`n  const wordCol=()=>{if(rng()<.7){const c=R(favor); return ()=>c;} return ()=>rng()<.5?R(favor):R(COLOR_KEYS);};"
Swap "for(let i=0;i<L0;i++) grid[r0][c0+i]={ch:w0[i]};" "{const cf=wordCol(); for(let i=0;i<L0;i++) grid[r0][c0+i]={ch:w0[i],col:cf()};}"
Swap "count+=tryPlace(grid,word,cr-(down?i:0),cc-(down?0:i),down?1:0,down?0:1,gw,gh);" "count+=tryPlace(grid,word,cr-(down?i:0),cc-(down?0:i),down?1:0,down?0:1,gw,gh,wordCol());"

# 4. combat: flat splash hits, Wound, pink cleanse
Swap "  if(st.burnF) applyBurn(me,foe,w,st.burnF*cm);" "  if(st.hitF) hit(me,foe,w,st.hitF*cm);`n  if(st.burnF) applyBurn(me,foe,w,st.burnF*cm);"
Swap "  damage(foe,a,'hit'); note('hit',a,w,{crit:VOL&&VOL.crit});" "  damage(foe,a,'hit'); if(w.school==='strike') foe.wound=3; note('hit',a,w,{crit:VOL&&VOL.crit});"
Swap "  if(!(a>0)) return; a*=(s.f.writer==='monk'?1.25:1)*(1+(w?w.st.healAmp:0));" "  if(!(a>0)) return; a*=(s.f.writer==='monk'?1.25:1)*(1+(w?w.st.healAmp:0))*(s.wound>0?.5:1);`n  if(w&&w.school==='bloom'&&w.st.fx===SCHOOLS.bloom.fx){s.poison*=.7; s.burn*=.7;}"
Swap "fl:0,lag:max,shFl:0,hlFl:0," "fl:0,lag:max,shFl:0,hlFl:0,wound:0,"
Swap "  s.fl=Math.max(0,s.fl-dt);" "  s.fl=Math.max(0,s.fl-dt); s.wound=Math.max(0,s.wound-dt);"
Swap "['spike','Thorns',s.thorns,'#ff6a6a']];" "['spike','Thorns',s.thorns,'#ff6a6a'],['plus','Wounded',s.wound>0?1:0,'#ff4040']];"
Swap "for(const [ic,n,v,c] of st) if(v>=.5){const t2=`${n} `${Math.round(v)}`;" "for(const [ic,n,v,c] of st) if(v>=.5){const t2=n==='Wounded'?'Wounded: half healing':`${n} `${Math.round(v)}`;"

# 5. why you lost: name the word, its color, and its counter
Swap "  const tips={hit:'Shield words (D M W) block hits.',burnD:'Shield halves Burn, and healing words (L C Y J) clean it off.',poisD:'Shield does not stop Poison. Healing words (L C Y J) clean it off.'};`n  const main=r.dmg>=r.burnD&&r.dmg>=r.poisD?'hit':r.burnD>=r.poisD?'burnD':'poisD';`n  return `${who}: `${top.text} (`${LETTERS[top.text[0]].n}) did" "  const ctr=Object.keys(BEATS).find(k=>BEATS[k]===top.school);`n  const tip=ctr?`${colName(ctr)} beats `${colName(top.school)}.`:top.school==='flame'?'Blue Shield halves Burn, and Pink healing washes it off.':'Yellow speeds up words. Beat the words it helps.';`n  return `${who}: `${top.text} (`${colName(top.school)}) did"
Swap "(`${how}).`+(win<0?' '+tips[main]:'');" "(`${how}).`+(win<0?' '+tip:'');"

[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
