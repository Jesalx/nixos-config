#!/usr/bin/env bash
# Tests check.sh by feeding it commands as hook input. None of them are run.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

status=0
while IFS='|' read -r want command; do
  got=0
  jq -n --arg command "$command" '{tool_input: {$command}}' | bash check.sh 2>/dev/null || got=$?
  case $want:$got in
    allow:0 | block:2) ;;
    *)
      echo "careful/check.sh: want $want, got exit $got: $command" >&2
      status=1
      ;;
  esac
done <<'EOF'
block|rm -rf build
block|rm --recursive build
block|rm build -rf
block|/bin/rm -r build
block|find . -name x -exec rm -rf {} +
block|find . -name x -delete
block|find . -name x -rm
block|psql -c "DROP TABLE users"
block|git push -f
block|git push --force origin main
block|git push --force-with-lease
block|git push origin +main
block|git push origin --delete feat
block|git push -d origin feat
block|git push origin :feat
block|jj git push
block|kubectl -n x delete pod y
allow|rm file.txt
allow|rm my-report.txt
allow|find . -name x
allow|rg drop src
allow|git push origin main
allow|git push -u origin fix-delete
allow|git push --dry-run origin main
allow|git push origin main:feat
allow|git branch -d feat
allow|jj log
allow|jj desc -m "explain push"
allow|kubectl get pods
EOF

exit "$status"
