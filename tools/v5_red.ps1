$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a.Substring(0,[Math]::Min(80,$a.Length)) }; $script:t = $script:t.Replace($a,$b) }
# Red: crits that grow with the group, and a finisher
Swap "act:'Attack. Hits the enemy right away.'" "act:'Attack. Fast hits that can crit for double. Bigger Red groups crit more often, and Red hits 50% harder once the enemy is below 40% health.'"
Swap "    burnF:M('burnF'),poisF:M('poisF'),healF,shieldF,hitF:0,slowF:M('slowF'),chargeX:M('chargeX'),twin:Math.min(.9,M('twin')),crit:Math.min(.9,M('crit'))," "    burnF:M('burnF'),poisF:M('poisF'),healF,shieldF,hitF:0,slowF:M('slowF'),chargeX:M('chargeX'),twin:Math.min(.9,M('twin')),crit:Math.min(.9,M('crit')+(g.school==='strike'?Math.min(.5,.15+.025*(n-1)):0)),"
Swap "  const thru=damage(foe,a,'hit');" "  if(w.school==='strike'&&foe.hp<foe.max*.4) a*=1.5;`n  const thru=damage(foe,a,'hit');"
# big crits shake the screen
Swap "    if(e.type==='hit'){pop(x,y-16-dy,(e.crit?'CRIT ':'')+Math.round(e.amt),e.crit?'#ffe066':'#ffffff',e.crit?2:1); dmg+=e.amt; dy+=24;}" "    if(e.type==='hit'){pop(x,y-16-dy,(e.crit?'CRIT ':'')+Math.round(e.amt),e.crit?'#ffe066':'#ffffff',e.crit?2:1); dmg+=e.amt; dy+=24; if(e.crit){shake=Math.max(shake,4); burst(x,y,'#ffe066',10,'dot');}}"
# Shield: blocks a third of Poison, and attacks fire 10% faster while it is up
Swap "if(s.poison>0){damage(s,s.poison,'poison',null,true);" "if(s.poison>0){let pd=s.poison; if(s.shield>0){const ab=Math.min(s.shield,pd/3); s.shield-=ab; pd-=ab;} damage(s,pd,'poison',null,true);"
Swap "    let r=1; if(w.haste>0){r*=2; w.haste-=dt;} if(w.slow>0){r*=.5; w.slow-=dt;}" "    let r=1; if(w.haste>0){r*=2; w.haste-=dt;} if(w.slow>0){r*=.5; w.slow-=dt;} if(s.shield>=1&&isAttack(w.school)) r*=1.1;"
Swap "act:'Defense. Gives you a Shield that soaks up hits and half of any Burn.'" "act:'Defense. A Shield that soaks up hits, half of Burn and a third of Poison. While it is up, your attack letters fire 10% faster.'"
Swap "act:'Attack. Poison stacks up, never fades, and goes right through Shield.'" "act:'Attack. Poison stacks up, never fades, and mostly goes through Shield.'"
Swap "'Shield soaks up hits, and half of Burn.','Poison goes right through Shield.'" "'Shield soaks up hits, half of Burn, a third of Poison.','Shield also speeds up your attacks.'"
Swap "ward:'Green Poison goes right through Shield.'" "ward:'Green Poison mostly goes through Shield.'"
Swap "venom:'Pink Heal washes off Poison. Shield does not stop it.'" "venom:'Pink Heal washes off Poison. Shield only stops a third of it.'"
Swap "Shield soaks up hits. Poison goes through Shield. Heal washes off Poison. Burn cuts healing." "Red hits can crit and finish off a weak enemy. Shield soaks up hits, half of Burn and a third of Poison, and speeds up your attacks. Heal washes off Poison. Burn cuts healing."
[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
