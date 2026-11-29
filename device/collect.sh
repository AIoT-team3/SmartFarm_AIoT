#!/usr/bin/env bash
# 파를 잘라 가며 스캔 모으기 — 자를 때마다: Enter → 스캔(한 바퀴 12장) → 자로 잰 키 입력 → data/cuts.csv 에 한 줄
#   ./collect.sh        끝내려면 q
# 자로 재는 법: 하이드로볼 윗면에서 가장 높은 잎 끝까지, 잎을 펴지 말고 서 있는 그대로 (카메라가 보는 키와 같게)
cd "$(dirname "$0")" && eval "$(tr -d '\r' < "${CONFIG:-./config.env}")" && mkdir -p "$DATA"
f="$DATA/cuts.csv"
[ -f "$f" ] || echo "scan_id,scan_cm,ruler_cm,note" > "$f"
n=$(($(wc -l < "$f") - 1))
while true; do
  echo; read -r -p "[$((n + 1))번째] 파를 자르고 뚜껑을 닫은 뒤 Enter (끝 = q) > " a
  [ "$a" = q ] && break
  echo "   스캔 중… (1~2분)"
  r=$(camera/camera.sh 2>/dev/null < /dev/null | tail -1)
  line=$(echo "$r" | python3 -c "import json,sys
d = json.loads(sys.stdin.read() or '{}')
if not d.get('ok'): print('ERR', d.get('error')); raise SystemExit
print(d['scan_id'], d.get('height_cm'), ' / '.join(d.get('notes') or []))")
  case "$line" in ERR*) echo "   [실패] ${line#ERR } — 다시 Enter"; continue ;; esac
  sid=${line%% *}; rest=${line#* }; cm=${rest%% *}; note=${rest#* }; [ "$note" = "$rest" ] && note=""
  echo "   스캔 $sid — 카메라가 본 키 ${cm} cm ${note:+($note)}"
  read -r -p "   자로 잰 키 (cm, 모르면 Enter) > " ruler
  echo "$sid,$cm,$ruler,\"${note//\"/\'}\"" >> "$f"
  n=$((n + 1)); echo "   저장 → $f ($n 줄)"
done
echo "끝 — 사진은 $DATA/scans/, 목록은 $f"
