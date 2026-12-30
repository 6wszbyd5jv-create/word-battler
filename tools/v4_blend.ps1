$f = Join-Path $PSScriptRoot '..\index.html'
$script:t = [IO.File]::ReadAllText($f); $script:miss = @()
function Swap($a,$b){ if(-not $script:t.Contains($a)){ $script:miss += $a.Substring(0,[Math]::Min(70,$a.Length)) }; $script:t = $script:t.Replace($a,$b) }
function Cut($start,$end,$new){ $i=$script:t.IndexOf($start); $j=$script:t.IndexOf($end,$i+1); if($i -lt 0 -or $j -lt 0){ $script:miss += "CUT "+$start; return }; $script:t=$script:t.Substring(0,$i)+$new+$script:t.Substring($j) }

# motifs can be tinted to the blended color near a neighbor group
Swap "function motif(k,x,y,nx,ny,sz,T,i){ // nx,ny = outward direction" "let TINT=null;`nfunction motif(k,x,y,nx,ny,sz,T,i){ // nx,ny = outward direction; TINT overrides fill colors"
$i=$script:t.IndexOf("function motif("); $j=$script:t.IndexOf("`n}`n",$i); $body=$script:t.Substring($i,$j-$i)
$body2=[regex]::Replace($body,"ctx\.fillStyle=([^;]+);",'ctx.fillStyle=TINT||($1);'); $script:t=$script:t.Substring(0,$i)+$body2+$script:t.Substring($j)

Cut "    ctx.strokeStyle=col; ctx.lineWidth=lw; ctx.globalAlpha=.45+.5*glow; ctx.lineCap='round'; ctx.beginPath();" "function mixCol(" @'
    const edges=[];
    // the outline runs around the whole crossword shape; where a different-color group touches,
    // the color fades: own color at the middle of the letter, the mix of both at the boundary
    const partner=(r,c)=>{const y=f.cells.get(r+','+c); if(!y) return null; return g.links.find(h=>h.cells.includes(y))||null;};
    const mixAt=(r,c)=>{const h=partner(r,c); return h?mixCol(col,SCHOOLS[h.school].col):col;};
    for(const cl of g.cells){const x=ox+cl.c*cs, y=oy+cl.r*cs, L=mixAt(cl.r,cl.c-1), R=mixAt(cl.r,cl.c+1), U=mixAt(cl.r-1,cl.c), D=mixAt(cl.r+1,cl.c);
      if(!set.has((cl.r-1)+','+cl.c)&&!partner(cl.r-1,cl.c)) edges.push([x-pad,y-pad,x+cs+pad,y-pad,0,-1,L,R]);
      if(!set.has((cl.r+1)+','+cl.c)&&!partner(cl.r+1,cl.c)) edges.push([x-pad,y+cs+pad,x+cs+pad,y+cs+pad,0,1,L,R]);
      if(!set.has(cl.r+','+(cl.c-1))&&!partner(cl.r,cl.c-1)) edges.push([x-pad,y-pad,x-pad,y+cs+pad,-1,0,U,D]);
      if(!set.has(cl.r+','+(cl.c+1))&&!partner(cl.r,cl.c+1)) edges.push([x+cs+pad,y-pad,x+cs+pad,y+cs+pad,1,0,U,D]);}
    ctx.lineWidth=lw; ctx.globalAlpha=.45+.5*glow; ctx.lineCap='round';
    for(const e of edges){let st=col; if(e[6]!==col||e[7]!==col){st=ctx.createLinearGradient(e[0],e[1],e[2],e[3]); st.addColorStop(0,e[6]); st.addColorStop(.5,col); st.addColorStop(1,e[7]);}
      ctx.strokeStyle=st; ctx.beginPath(); ctx.moveTo(e[0],e[1]); ctx.lineTo(e[2],e[3]); ctx.stroke();}
    ctx.globalAlpha=1; ctx.lineCap='butt';
    const sz=cs*.14+cs*.1*str+Math.min(cs*.12,n*cs*.015); let i=0;
    for(const e of edges){const k=Math.max(1,Math.round(cs/Math.max(10,cs*.34))); for(let j=0;j<k;j++){const u=(j+.5)/k;
        TINT=u>.5&&e[7]!==col&&(u-.5)*2>.5?e[7]:u<.5&&e[6]!==col&&(.5-u)*2>.5?e[6]:null;
        motif(g.school,e[0]+(e[2]-e[0])*u,e[1]+(e[3]-e[1])*u,e[4],e[5],sz,T,i++); TINT=null;}}}
}
'@

# no separate seam line any more: the outer border carries the blend
Cut "  // seams: where two different-color groups touch" "function bonusChips(" @'
}
'@
[IO.File]::WriteAllText($f,$script:t)
"missing: "+$script:miss.Count; $script:miss
