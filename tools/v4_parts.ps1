$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a }; $script:t = $script:t.Replace($a,$b) }
# piece numbers: the fx value and the text that shows it
$pairs = @(
 @('{spd:.08},v=>`Groups with these letters fire ${pct(.08*v)}', '{spd:.06},v=>`Groups with these letters fire ${pct(.06*v)}'),
 @('{amt:.15},v=>`+${pct(.15*v)}', '{amt:.12},v=>`+${pct(.12*v)}'),
 @('{healF:4},v=>`Groups with these letters heal ${r1(4*v)}', '{healF:9},v=>`Groups with these letters heal ${r1(9*v)}'),
 @('{shieldS:35},v=>`Start each fight with ${r1(35*v)}', '{shieldS:70},v=>`Start each fight with ${r1(70*v)}'),
 @('{thornsS:1},v=>`Start fights with ${r1(1*v)}', '{thornsS:2.2},v=>`Start fights with ${r1(2.2*v)}'),
 @('{chargeX:.25},v=>`When a group here fires, groups touching it charge ${r1(.25*v)}', '{chargeX:.35},v=>`When a group here fires, groups touching it charge ${r1(.35*v)}'),
 @('{leech:.15},v=>`Hits from groups here heal you ${pct(.15*v)}', '{leech:.35},v=>`Hits from groups here heal you ${pct(.35*v)}'),
 @('{slowF:.8},v=>`When a group here fires, slow an enemy group ${r1(.8*v)}', '{slowF:1.4},v=>`When a group here fires, slow an enemy group ${r1(1.4*v)}'),
 @('{longAmt:.6},v=>`Letters here in 6+ letter words give their group +${pct(.6*v)}', '{longAmt:.9},v=>`Letters here in 6+ letter words give their group +${pct(.9*v)}'),
 @('{longSpd:.15},v=>`Letters here in 5+ letter words make their group fire ${pct(.15*v)}', '{longSpd:.1},v=>`Letters here in 5+ letter words make their group fire ${pct(.1*v)}'),
 @('{chargeX:.22},v=>`When a group here fires, groups touching it charge ${r1(.22*v)}', '{chargeX:.35},v=>`When a group here fires, groups touching it charge ${r1(.35*v)}'),
 @('{linkAmp:1},v=>`Reactions from groups here are +${pct(1*v)}', '{linkAmp:2},v=>`Reactions from groups here are +${pct(2*v)}'),
 @('{burnF:.8,poisF:.5},v=>`Per tile: groups with these letters apply ${r1(.8*v)} Burn and ${r1(.5*v)} Poison.`', '{burnF:2,poisF:1.2},v=>`Per tile: groups with these letters apply ${r1(2*v)} Burn and ${r1(1.2*v)} Poison.`'),
 @('{shieldF:2},v=>`Groups here gain ${r1(2*v)}', '{shieldF:6},v=>`Groups here gain ${r1(6*v)}'),
 @('{spd:.1},v=>`Groups with these letters fire ${pct(.1*v)}', '{spd:.07},v=>`Groups with these letters fire ${pct(.07*v)}')
)
foreach($p in $pairs){ Swap $p[0] $p[1] }
# writers and rules
Swap "const dotMul=(s,w)=>(s.f.writer==='alchemist'?1.4:1)" "const dotMul=(s,w)=>(s.f.writer==='alchemist'?1.6:1)"
Swap "d:'Burn and Poison you apply are 40% stronger.'" "d:'Burn and Poison you apply are 60% stronger.'"
Swap "for(const cl of g.cells) if(VOWELS.includes(cl.ch)) v++; shieldF+=v; healF+=v;}" "for(const cl of g.cells) if(VOWELS.includes(cl.ch)) v++; shieldF+=3*v; healF+=3*v;}"
Swap "{id:'harmony',n:'Vowel Harmony',d:'Each vowel in a group adds +1 Shield and +1 Heal when that group fires.'}" "{id:'harmony',n:'Vowel Harmony',d:'Each vowel in a group adds +3 Shield and +3 Heal when that group fires.'}"
Swap "(me.f.has('vamp')?.15:0)" "(me.f.has('vamp')?.3:0)"
Swap "{id:'vamp',n:'Vampire',d:'Your hits heal you for 15% of their damage.'}" "{id:'vamp',n:'Vampire',d:'Your hits heal you for 30% of their damage.'}"
Swap "crossR=f.rules.includes('cross')?cross+.7:cross" "crossR=f.rules.includes('cross')?cross+.5:cross"
Swap "Letters where words cross are worth much more (+0.7x)." "Letters where words cross are worth more (+0.5x)."
Swap "if(f.rules.includes('tempo')) spd+=.15;" "if(f.rules.includes('tempo')) spd+=.12;"
Swap "{id:'tempo',n:'Tempo',d:'All your groups fire 15% faster.'}" "{id:'tempo',n:'Tempo',d:'All your groups fire 12% faster.'}"
[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
