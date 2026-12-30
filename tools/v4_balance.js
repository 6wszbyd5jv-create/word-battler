let NO_REACT=false;
function paintRuns(m,colorOf){ // color whole words: colorOf(index) per valid word
  const g=m.grid.map(row=>row.map(x=>x?{t:'L',ch:x.ch,col:'strike'}:null)); const runs=getRuns(g).filter(r=>r.valid);
  runs.forEach((r,i)=>{for(const [a,b] of r.cells) g[a][b].col=colorOf(i);}); return {grid:g,pieces:[],gw:m.gw,gh:m.gh,rules:[]};}
function balanceReport(N){
  const t0=performance.now(), AT=COLOR_KEYS.filter(isAttack), DF=COLOR_KEYS.filter(k=>!isAttack(k)), out=[];
  const pairs=[]; for(const round of [3,6,9]) for(let i=0;i<N;i++) pairs.push([genOpponent(round,9001+i*31+round),genOpponent(round,7001+i*17+round),round]);
  const rate=(mk1,mk2)=>{let s=0,n=0; for(const [A,B,round] of pairs) for(const [x,y] of [[A,B],[B,A]]){const w=runFight(mk1(x),mk2(y),round); s+=w>0?1:w<0?0:.5; n++;} return s/n;};
  // 1. attacks against each other: power the column color needs to tie the row color
  const winAt=(x,y,k)=>{let s=0,n=0; for(const [A,B,round] of pairs.slice(0,Math.min(pairs.length,30))) for(const [ma,mb] of [[A,B],[B,A]]){
      P=buildFighter(paintModel(ma,x)); E=buildFighter(paintModel(mb,y)); for(const g of E.words) g.st.m*=k;
      startFight(round); skipping=true; let t=0; while(!fight.done&&t<9000){step(1/30);t++;} skipping=false; s+=fight.win>0?1:fight.win<0?0:.5; n++;} return s/n;};
  const need=(x,y)=>{let lo=.25,hi=4; for(let it=0;it<7;it++){const mid=Math.sqrt(lo*hi); if(winAt(x,y,mid)>.5) lo=mid; else hi=mid;} return Math.sqrt(lo*hi);};
  out.push('1. Attack vs attack: power the COLUMN color needs to tie the ROW color (aim 0.8-1.25)');
  out.push('        '+AT.map(k=>SCHOOLS[k].n.padStart(7)).join(''));
  for(const a of AT) out.push(SCHOOLS[a].n.padEnd(8)+AT.map(b=>a===b?'     - ':need(a,b).toFixed(2).padStart(7)).join(''));
  // 2. does adding a defense color pay? every 3rd word becomes the defense color
  out.push('2. Win % when every 3rd word is a defense color, vs the same attack without it (aim 55-70)');
  out.push('        '+DF.map(k=>SCHOOLS[k].n.padStart(8)).join(''));
  for(const a of AT) out.push(SCHOOLS[a].n.padEnd(8)+DF.map(d=>String(Math.round(rate(m=>paintRuns(m,i=>i%3===2?d:a),m=>paintModel(m,a))*100)).padStart(8)).join(''));
  // 3. reactions: words alternate two colors; gain from having reactions on
  out.push('3. Reaction gain: words alternate two colors, vs a plain board of the first color (aim +5 to +15)');
  for(const key in REACT){const [x,y]=key.split('+'); const att=isAttack(x)?x:y, oth=att===x?y:x, mk=m=>paintRuns(m,i=>i%2?oth:att), base=m=>paintModel(m,att);
    NO_REACT=true; const r0=rate(mk,base); NO_REACT=false; const r1v=rate(mk,base);
    out.push('   '+(REACT[key].n+' ('+SCHOOLS[x].n+'+'+SCHOOLS[y].n+')').padEnd(30)+'with '+Math.round(r1v*100)+'%  without '+Math.round(r0*100)+'%  gain '+(r1v>=r0?'+':'')+Math.round((r1v-r0)*100));}
  // 4. grouping pays: the AI's planned colors vs random colors on the same letters
  {let s=0,n=0; for(const [A,,round] of pairs){const rg=mulberry(n*7+round); const R2={grid:A.grid.map(row=>row.map(x=>x?{t:'L',ch:x.ch,col:COLOR_KEYS[Math.floor(rg()*6)]}:null)),pieces:[],gw:A.gw,gh:A.gh,rules:[]};
      const M={grid:A.grid,pieces:[],gw:A.gw,gh:A.gh,rules:[]}; for(const [x,y,sw] of [[M,R2,1],[R2,M,0]]){const w=runFight(x,y,round); const v=w>0?1:w<0?0:.5; s+=sw?v:1-v; n++;}}
   out.push('4. Planned colors vs random colors on the same letters: planned wins '+Math.round(s/n*100)+'%');}
  // 5. per-second output of each color on its own vs a Red board
  out.push('5. Per second vs Red, round 6:   hits   burn  poison  heal  shield  (fight s)');
  for(const x of COLOR_KEYS){let hit=0,bu=0,po=0,he=0,sh=0,tt=0,k=0; for(const [A,B,round] of pairs){ if(round!==6) continue; runFight(paintModel(A,x),paintModel(B,'strike'),6); const r=q=>P.words.reduce((s,w)=>s+w.rec[q],0); hit+=r('dmg'); bu+=r('burnD'); po+=r('poisD'); he+=r('heal'); sh+=r('shield'); tt+=fight.endT; k++;}
    const f=v=>(v/tt).toFixed(1).padStart(6); out.push('   '+SCHOOLS[x].n.padEnd(29)+f(hit)+' '+f(bu)+' '+f(po)+' '+f(he)+' '+f(sh)+'   '+(tt/k).toFixed(1));}
  out.push('time '+Math.round(performance.now()-t0)+'ms'); P=E=fight=null; return out.join('\n');
}

