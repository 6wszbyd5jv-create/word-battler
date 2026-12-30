$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a }; $script:t = $script:t.Replace($a,$b) }
Swap '{twin:.12},v=>`${pct(.12*v)}' '{twin:.09},v=>`${pct(.09*v)}'
Swap '{leech:.35},v=>`Hits from groups here heal you ${pct(.35*v)}' '{leech:.5},v=>`Hits from groups here heal you ${pct(.5*v)}'
Swap '{burnF:.8,poisF:.5},v=>`Per tile: words here apply ${r1(.8*v)} Burn and ${r1(.5*v)} Poison.`' '{burnF:2,poisF:1.2},v=>`Per tile: groups here apply ${r1(2*v)} Burn and ${r1(1.2*v)} Poison.`'
Swap '{shieldF:6},v=>`Groups here gain ${r1(6*v)}' '{shieldF:10},v=>`Groups here gain ${r1(10*v)}'
Swap '{startCharge:2},v=>`Groups here start each fight ${r1(2*v)}' '{startCharge:3},v=>`Groups here start each fight ${r1(3*v)}'
Swap "*(s.f.has('overflow')?1.2:1)" "*(s.f.has('overflow')?1.35:1)"
Swap "d:'Healing is 20% stronger, and healing past full health turns into Shield.'" "d:'Healing is 35% stronger, and healing past full health turns into Shield.'"
[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
