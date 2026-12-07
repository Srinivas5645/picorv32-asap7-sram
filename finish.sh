#!/bin/bash
# Usage: ./finish.sh edge   or   ./finish.sh diagonal
case "$1" in edge|diagonal) ;; *) echo "Say edge or diagonal"; exit 1;; esac
export FP=$1 OUT=out_$1; source stage.sh
stage SS 04d 04e_hold
stage SS 04e 05_route
grep "Number of violations" $OUT/05_route.log | tail -1; wc -l $OUT/05_route_drc.rpt
for c in SS TT FF; do
  stage $c 05 06_signoff; cp $OUT/06_signoff.log $OUT/06_signoff_$c.log
  grep -E "=== CORNER|worst slack|tns|^Total" $OUT/06_signoff.log
done
grep -c VIOLATED $OUT/06_drv_*.rpt
