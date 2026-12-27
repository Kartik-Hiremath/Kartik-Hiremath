#!/usr/bin/env bash
# dragon-of-the-day.sh README LIST [DATE] [NAME] : puts the dragon of the day into the first lines of README.
# The dragons of LIST take turns, one a day, counted from 27 December 2026 in Indian time. DATE (2027-01-31) and NAME are for trying it out.
# Only the text between the two marks "dragon of the day" is changed. If something looks wrong, nothing is changed.
set -euo pipefail
readme=$1; list=$2; day=${3:-$(TZ=Asia/Kolkata date +%F)}; wish=${4:-}
seconds() { date -u -d "$1" +%s 2>/dev/null || date -j -u -f '%Y-%m-%d %H:%M:%S' "$1 00:00:00" +%s; }
names=(); texts=()
while IFS='|' read -r name text; do
  name=$(echo "$name" | xargs); [[ -z $name || $name == \#* ]] && continue
  [[ -s $(dirname "$list")/$name.avif && -s $(dirname "$list")/$name.webp ]] || [[ -n ${ONLY_LIST:-} ]] || { echo "left out, a file is missing: $name" >&2; continue; }
  names+=("$name"); texts+=("$(echo "$text" | sed 's/^ *//; s/ *$//; s/"/\&quot;/g')")
done < "$list"
n=${#names[@]}; [[ $n -gt 0 ]] || { echo "no dragon found" >&2; exit 1; }
days=$(( ($(seconds "$day") - $(seconds 2026-12-27)) / 86400 )); i=$(( (days % n + n) % n ))
if [[ -n $wish ]]; then i=-1; for k in "${!names[@]}"; do [[ ${names[$k]} == "$wish" || ${names[$k]} == "$wish"-v* ]] && i=$k; done; [[ $i -ge 0 ]] || { echo "no dragon called $wish" >&2; exit 1; }; fi
line="<!-- dragon of the day --><p align=\"center\"><picture><source srcset=\"assets/dragons/${names[$i]}.avif\" type=\"image/avif\"><img src=\"assets/dragons/${names[$i]}.webp\" alt=\"${texts[$i]}\" width=\"846\"></picture></p><!-- /dragon of the day -->"
[[ $(grep -c '<!-- dragon of the day -->.*<!-- /dragon of the day -->' "$readme") -eq 1 ]] || { echo "the marks are missing in $readme" >&2; exit 1; }
LINE=$line awk 'BEGIN { l = ENVIRON["LINE"] } /<!-- dragon of the day -->.*<!-- \/dragon of the day -->/ { print l; next } { print }' "$readme" > "$readme.new"
[[ $(wc -l < "$readme.new") -eq $(wc -l < "$readme") ]] || { rm "$readme.new"; echo "something went wrong, nothing was changed" >&2; exit 1; }
if cmp -s "$readme" "$readme.new"; then rm "$readme.new"; else mv "$readme.new" "$readme"; fi
echo "${names[$i]}"
