$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a.Substring(0,[Math]::Min(70,$a.Length)) }; $script:t = $script:t.Replace($a,$b) }
# right-click a shop item to freeze it (like Super Auto Pets)
Swap @'
    if(e.button===2&&!drag&&!howto&&screen==='shop'&&S&&!S.ruleOffer){selBox={x0:mx,y0:my}; return;}
'@ @'
    if(e.button===2&&!drag&&!howto&&screen==='shop'&&S&&!S.ruleOffer){const it=shopItemAt(); if(it){it.frozen=!it.frozen; snd(it.frozen?1200:500,.08,'triangle',.04); save(); return;} selBox={x0:mx,y0:my}; return;}
'@
Swap "function lockIcon(r,on){" @'
function shopItemAt(){ if(!S||!S.shop) return null;
  for(let i=0;i<S.shop.L.length;i++) if(S.shop.L[i]&&inside(LSLOT(i))) return S.shop.L[i];
  for(let i=0;i<S.shop.P.length;i++) if(S.shop.P[i]&&inside(PSLOT(i))) return S.shop.P[i];
  if(S.shop.G&&inside(GSLOT)) return S.shop.G; if(S.shop.C&&inside(CSLOT)) return S.shop.C; return null;}
function frostOver(r){ // icy cover on a frozen shop slot
  rr(r.x+2,r.y+2,r.w-4,r.h-4,9,'rgba(170,220,255,.28)','#bfe8ff',2);
  ctx.strokeStyle='rgba(255,255,255,.75)'; ctx.lineWidth=1.5; const cx=r.x+12, cy=r.y+r.h-14; ctx.beginPath();
  for(let k=0;k<3;k++){const a=k*Math.PI/3; ctx.moveTo(cx-Math.cos(a)*7,cy-Math.sin(a)*7); ctx.lineTo(cx+Math.cos(a)*7,cy+Math.sin(a)*7);} ctx.stroke();}
function lockIcon(r,on){
'@
# draw the icy cover on every frozen slot (after the item so it sits on top)
Swap "tile(r.x+8,r.y+10,56,it.ch,{col:it.col,col2:it.col2}); priceTxt(it,r.x+r.w/2,r.y+r.h-13,'center'); lockIcon(LOCK(r),it.frozen);});" "tile(r.x+8,r.y+10,56,it.ch,{col:it.col,col2:it.col2}); priceTxt(it,r.x+r.w/2,r.y+r.h-13,'center'); lockIcon(LOCK(r),it.frozen); if(it.frozen) frostOver(r);});"
Swap "    priceTxt(it,r.x+r.w-8,r.y+r.h-13,'right'); lockIcon(LOCK(r),it.frozen);});" "    priceTxt(it,r.x+r.w-8,r.y+r.h-13,'right'); lockIcon(LOCK(r),it.frozen); if(it.frozen) frostOver(r);});"
Swap "priceTxt(it,r.x+r.w/2,r.y+r.h-13,'center'); lockIcon(LOCK(r),it.frozen);}}" "priceTxt(it,r.x+r.w/2,r.y+r.h-13,'center'); lockIcon(LOCK(r),it.frozen); if(it.frozen) frostOver(r);}}"
Swap "txt('click or drag to buy  ·  lock keeps it',1072,506,'12px Georgia','#8f887c','right');" "txt('click or drag to buy  ·  right-click to freeze for next round',1072,506,'12px Georgia','#8f887c','right');"
Swap "Right-drag: pick a group  ·" "Right-click shop item: freeze  ·  Right-drag: pick a group  ·"
[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
