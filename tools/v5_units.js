// Every letter fires on its own. Its group (same-color letters that touch) makes it stronger and faster.
const PIECE_MUL=3;   // pieces now buff only the letters they cover, so each covered letter gets more
function unitStats(cl,g,f){
  const sc=SCHOOLS[g.school], n=g.cells.length, m0=cl.mods;
  const cross=f.writer==='editor'?1.8:1.5, crossR=f.rules.includes('cross')?cross+.5:cross;
  let L=cl.wlen+(cl.gem==='topaz'?1:0); if(f.writer==='poet'&&L>=5) L++; const lenF=(1+L*L/10)/1.9;
  const base=tileVal(cl.ch)*STAR_MUL[cl.star||1]*lenF*(cl.nw>1?crossR:1)*(cl.col2?.7:1);
  const M=k=>(m0[k]||0)*(cl.gem&&GEMS[cl.gem].fx[k]?1:PIECE_MUL);
  let amt=1+M('amt'), spd=M('spd'), startCharge=M('startCharge');
  if(cl.wlen>=6) amt+=M('longAmt'); if(cl.wlen>=5) spd+=M('longSpd');
  if(f.writer==='speed'){spd+=.1; startCharge+=1;}
  if(f.rules.includes('tempo')) spd+=.12;
  if(f.rules.includes('short')&&n<=3) amt+=1;
  let shieldF=M('shieldF'), healF=M('healF');
  if(f.rules.includes('harmony')&&VOWELS.includes(cl.ch)){shieldF+=3; healF+=3;}
  // cooldown: rare letters are slower but hit harder; bigger groups and crossings fire faster
  const valF=.75+.06*PTS[cl.ch], conn=1+.06*(n-1)+(cl.nw>1?.1:0);
  const cd=sc.cd*valF/conn*Math.max(.35,1-spd);
  const sizeF=1+.08*(n-1);
  const m=base*sizeF*amt*POWER*(cd/sc.cd);
  return {L:{n:sc.n},fx:sc.fx,cd,m,tm:1,lenF,sizeF,conn,valF,base:Math.round(base*10)/10,amt,linkF:0,colF:1,match:n,off:{},
    stars:(cl.star||1)-1,crosses:cl.nw>1?1:0,reactAmp:1+M('linkAmp')/PIECE_MUL+(f.writer==='editor'?.5:0),
    burnF:M('burnF'),poisF:M('poisF'),healF,shieldF,hitF:0,slowF:M('slowF'),chargeX:M('chargeX'),twin:Math.min(.9,M('twin')),crit:Math.min(.9,M('crit')),
    leech:M('leech'),dotAmp:M('dotAmp'),healAmp:M('healAmp'),pass:0,startCharge,pieces:cl.pids.slice(),spd};
}
// a summary of a group for the shop panel and hover box
function groupSummary(g){const us=g.units, n=us.length, st0=us[0].st;
  const m=us.reduce((s,u)=>s+u.st.m,0), cds=us.map(u=>u.st.cd), pcs=new Set(); for(const u of us) for(const p of u.st.pieces) pcs.add(p);
  const sum=k=>us.reduce((s,u)=>s+(u.st[k]||0),0);
  return {L:st0.L,fx:st0.fx,m,cd:Math.min(...cds),cdMax:Math.max(...cds),tm:1,sizeF:st0.sizeF,lenF:us.reduce((s,u)=>s+u.st.lenF,0)/n,match:n,colF:1,linkF:0,
    stars:sum('stars'),crosses:sum('crosses'),pieces:[...pcs],amt:1,base:Math.round(us.reduce((s,u)=>s+u.st.base,0)),
    burnF:sum('burnF'),poisF:sum('poisF'),healF:sum('healF'),shieldF:sum('shieldF'),hitF:0,crit:0,twin:0,leech:0,chargeX:0,slowF:0};}
const gRec=g=>{const r={dmg:0,burn:0,poison:0,burnD:0,poisD:0,heal:0,shield:0,fires:0}; for(const u of g.units) if(u.rec) for(const k in r) r[k]+=u.rec[k]||0; return r;};
const gTot=g=>{const r=gRec(g); return r.dmg+r.burnD+r.poisD+r.heal+r.shield;};
const gDealt=g=>{const r=gRec(g); return r.dmg+r.burnD+r.poisD;};
function buildFighter(model){
  const runs=getRuns(model.grid), valid=runs.filter(r=>r.valid), cells=new Map();
  for(const run of valid) for(const [r,c] of run.cells){const k=r+','+c, L=model.grid[r][c];
    if(!cells.has(k)) cells.set(k,{ch:L.ch,col:L.col||'strike',col2:L.col2||null,star:L.star||1,gem:L.gem||null,r,c,mods:{},pids:[],wlen:0,nw:0});
    const cl=cells.get(k); cl.wlen=Math.max(cl.wlen,run.cells.length); cl.nw++;}
  for(const p of model.pieces){const d=PIECE[p.id]; for(const [r,c] of pieceCells(p)){const cl=cells.get(r+','+c); if(!cl) continue; cl.pids.push(p.id);
    for(const k in d.fx) cl.mods[k]=(cl.mods[k]||0)+d.fx[k]*LV[p.lvl];}}
  for(const cl of cells.values()) if(cl.gem){const fx=GEMS[cl.gem].fx; for(const k in fx) cl.mods[k]=(cl.mods[k]||0)+fx[k];}
  const groups=[];
  for(const k of COLOR_KEYS){const seen=new Set();
    for(const cl of cells.values()){ if(!hasCol(cl,k)||seen.has(cl)) continue;
      const list=[], q=[cl]; seen.add(cl);
      while(q.length){const x=q.pop(); list.push(x); for(const [dr,dc] of [[1,0],[-1,0],[0,1],[0,-1]]){const y=cells.get((x.r+dr)+','+(x.c+dc)); if(y&&!seen.has(y)&&hasCol(y,k)){seen.add(y); q.push(y);}}}
      list.sort((a,b)=>a.r-b.r||a.c-b.c);
      groups.push({text:list.map(x=>x.ch).join(''),school:k,cells:list,links:[],reacts:[],units:[],st:null});}}
  const touch=(a,b)=>a.cells.some(x=>b.cells.some(y=>x===y||Math.abs(x.r-y.r)+Math.abs(x.c-y.c)===1));
  for(const a of groups) for(const b of groups) if(a!==b&&a.school!==b.school&&touch(a,b)){a.links.push(b); const R=REACT[reactKey(a.school,b.school)]; if(R&&!NO_REACT&&!a.reacts.some(x=>x.key===reactKey(a.school,b.school))) a.reacts.push({key:reactKey(a.school,b.school),with:b.school,n:R.n,d:R.d});}
  const f={cells,groups,words:[],runs,wordRuns:valid,pieces:model.pieces,name:model.name||'',writer:model.writer||null,rules:model.rules||[],gw:model.gw||START_W,gh:model.gh||START_H,ox:0,oy:0,cs:40,shield0:0,thorns0:0};
  f.has=id=>f.rules.includes(id);
  // one firing unit per letter per color (a two-color letter fires once for each of its colors)
  for(const g of groups) for(const cl of g.cells){const u={text:cl.ch,school:g.school,cells:[cl],group:g,gsize:g.cells.length,reacts:g.reacts,links:[],st:null}; u.st=unitStats(cl,g,f); g.units.push(u); f.words.push(u);}
  for(const u of f.words) u.links=u.group.links.flatMap(h=>h.units);
  for(const g of groups) g.st=groupSummary(g);
  for(const cl of cells.values()){f.shield0+=(cl.mods.shieldS||0); f.thorns0+=(cl.mods.thornsS||0);}
  return f;
}

