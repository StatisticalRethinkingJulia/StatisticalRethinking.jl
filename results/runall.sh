#!/bin/zsh
# runall.sh <project dir> <outdir>
D=${0:A:h}; P=$1; O=${2:A}; mkdir -p $O; cd $P
for nb in notebooks/SR2/*.jl; do
  b=${nb:t:r}; k=${b%%-*}
  [[ -f $O/${k}_nb.txt ]] && continue
  julia --project=. $D/collect.jl "$nb" "$O/$k" > "$O/${k}.log" 2>&1
  echo "$k exit=$?" >> $O/progress.txt
done
echo DONE >> $O/progress.txt
