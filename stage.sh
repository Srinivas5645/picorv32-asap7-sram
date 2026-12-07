# stage <corner> <input db> <script>: run one step and stop on errors
stage() {
  echo "$(date +%H:%M:%S)  $FP: $3 ($1)"
  C=$1 DB=$2 openroad -exit $3.tcl > $OUT/$3.log 2>&1 && return 0
  echo "FAILED at $3. Last lines:"; tail -15 $OUT/$3.log; exit 1
}
