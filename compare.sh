#!/bin/bash
for f in edge diagonal; do
  o=out_$f; [ -f $o/04d.odb ] || { echo "$f: not finished"; continue; }
  echo "===== $f ====="
  echo "Placed wirelength: $(grep 'legalized HPWL' $o/03_place.log | tail -1)"
  echo "Routed wirelength: $(grep -i 'wirelength' $o/04d_grt_repair.log | head -1)"
  echo "Track use:         $(grep '^Total  ' $o/04d_grt_repair.log | head -1)"
  echo "Slack (setup, hold) on planned routes, before repair:"
  sed -n '/BEFORE REPAIR/,$p' $o/04d_grt_repair.log | grep 'worst slack' | head -2
  echo "Hold buffers:      $(grep -E 'RSZ-0032|RSZ-0033' $o/04b_hold.log | tail -1)"
  grep 'Design area' $o/04d_grt_repair.log
done
