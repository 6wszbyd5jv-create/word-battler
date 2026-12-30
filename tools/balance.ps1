# Runs the color balance lab in headless Edge and prints the win-rate table.
param([int]$n=30)
$edge = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
$sc = if($env:KIROCREW_SCRATCH){$env:KIROCREW_SCRATCH}else{$env:TEMP}
$page = (Resolve-Path (Join-Path $PSScriptRoot '..\index.html')).Path -replace '\\','/'
$prof = Join-Path $sc ("bal"+(Get-Random))
Start-Process $edge -ArgumentList @('--headless=new','--disable-gpu',"--user-data-dir=$prof",'--virtual-time-budget=900000','--dump-dom',"file:///$page`?balance&n=$n") -RedirectStandardOutput "$sc\bal.txt" -RedirectStandardError "$sc\bal.e" -Wait
$o = Get-Content -Raw "$sc\bal.txt"; $i = $o.IndexOf('id="out"')
if($i -lt 0){ "no output"; exit 1 }
$s = $o.Substring($i+9); $s.Substring(0,$s.IndexOf('</div>'))
