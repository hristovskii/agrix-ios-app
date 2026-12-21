#!/usr/bin/env bash
# Writes REQUIREMENTS_MAP.md (in Macedonian) from the `// [REQ-n] Category: description`
# comments in the Swift sources. Each entry points at the declaration directly below its comment.
# Fails if a requirement has no marker or a marker is not followed by a declaration.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="$root/REQUIREMENTS_MAP.md"
cd "$root"

# One line per marker: REQ number, file, declaration line, declaration text, comment text (tab-separated).
entries="$(
  find Agrix -name '*.swift' | LC_ALL=C sort | while read -r file; do
    awk -v file="$file" '
      match($0, /\/\/ \[REQ-[1-8]\] /) {                  # several markers may share one declaration
        n++; req[n] = substr($0, RSTART + 8, 1); text[n] = substr($0, RSTART + RLENGTH); next
      }
      n > 0 {
        line = $0; sub(/^[ \t]+/, "", line)
        if (line ~ /^\/\// || line ~ /^@/ || line == "") next      # comments, attributes, blank lines
        if (line !~ /^((private|fileprivate|internal|public|nonisolated|static|final|@MainActor) +)*(struct|class|enum|protocol|extension|func|var|let|init)[ (]/) {
          printf "%s:%d marker is not followed by a declaration\n", file, FNR > "/dev/stderr"; bad = 1
        }
        sub(/ *\{ *$/, "", line)
        for (i = 1; i <= n; i++) printf "%s\t%s\t%d\t%s\t%s\n", req[i], file, FNR, line, text[i]
        n = 0
      }
      END { if (n > 0) { printf "%s: marker at end of file\n", file > "/dev/stderr"; bad = 1 }; exit bad }
    ' "$file"
  done
)"

title() {
  case "$1" in
    1) echo "Мапи и локациски сервиси" ;;
    2) echo "Нотификации (mock)" ;;
    3) echo "Камера и уште еден сензор (Face ID)" ;;
    4) echo "Повик до надворешен API и приказ на резултатот" ;;
    5) echo "Сопствен приказ со изглед и анимација дефинирани во код" ;;
    6) echo "Библиотека од трета страна" ;;
    7) echo "Повеќе прикази (views)" ;;
    8) echo "Зачувување на состојба со SwiftData и UserDefaults" ;;
  esac
}

summary() {
  case "$1" in
    1) echo "Мапата (MapKit за SwiftUI) ја прикажува локацијата на корисникот и по еден пин за секое зачувано скенирање со GPS координати; портокалов пин со „!“ значи откриена болест. Преклопникот „Nearby agro stores“ бара блиски агро-продавници и градинарски центри со MKLocalSearch. Локацијата се добива со CLLocationManager и се користи и за временската прогноза." ;;
    2) echo "Локални нотификации (UserNotifications), без сервер: потсетник за повторна проверка по откриена болест, дневен потсетник за наводнување, тест-нотификација и симулирано предупредување за болест во близина. Допир на нотификацијата го отвора соодветното скенирање; истото го прави и врската \`agrix://scan/<id>\`." ;;
    3) echo "Камерата се користи за фотографирање растение (UIImagePickerController; на симулатор има примерни слики). Како втор сензор се користи Face ID преку LocalAuthentication: апликацијата се заклучува при старт и при враќање од позадина, со лозинката на уредот како резерва." ;;
    4) echo "Pl@ntNet API за препознавање растенија и болести (multipart прикачување на фотографија), Google Gemini API за објаснување на резултатот (по избор) и Open-Meteo API за моменталното време, од кое се пресметува ризикот од габични болести. Без API клуч апликацијата користи вградени демо-податоци и тоа јасно го прикажува." ;;
    5) echo "Два приказа нацртани и анимирани целосно во код: прстен за сигурноста на резултатот (ConfidenceRingView, со аголен градиент и процент што брои) и пулсирачки радар додека трае анализата (ScanPulseView). Двата ја почитуваат поставката Reduce Motion." ;;
    6) echo "Kingfisher (Swift Package Manager) ги презема, намалува и кешира далечинските слики: референтните слики од Pl@ntNet и сликите на културите во библиотеката." ;;
    7) echo "Пет таба (Home, Scan, Map, Library, Profile) и дополнителни екрани: воведување, најава, регистрација, заклучен екран, резултат, историја, статистика со графикон, детали за скенирање, детали за култура и уредување на профилот." ;;
    8) echo "SwiftData ги чува скенирањата (фотографија, резултати, координати, омилени), библиотеката на култури и локалниот профил. UserDefaults (SettingsStore) ги чува поставките и сесијата. Лозинки не се зачувуваат никаде." ;;
  esac
}

{
  echo "# Мапа на барања – Agrix (iOS)"
  echo
  echo "Генерирано автоматски со \`scripts/generate_requirements_map.sh\` од коментарите \`// [REQ-n]\` во кодот. Не уредувајте рачно: по промена во кодот, повторно извршете ја скриптата."
  echo
  echo "Секоја ставка покажува кон линијата на декларацијата (тип, функција или својство) веднаш под коментарот. Колоната „Коментар во кодот“ е цитат од изворниот код (на англиски)."
  echo
  echo "## Преглед"
  echo
  echo "| Барање | Опис | Места во кодот |"
  echo "|---|---|---|"
  for n in 1 2 3 4 5 6 7 8; do
    count="$(printf '%s\n' "$entries" | awk -F'\t' -v n="$n" '$1 == n' | wc -l | tr -d ' ')"
    if [ "$count" -eq 0 ]; then echo "Нема маркер за REQ-$n" >&2; exit 1; fi
    echo "| [REQ-$n](#req-$n) | $(title "$n") | $count |"
  done
  for n in 1 2 3 4 5 6 7 8; do
    echo
    echo "## REQ-$n"
    echo
    echo "**$(title "$n")**"
    echo
    summary "$n"
    echo
    echo "| Датотека и линија | Декларација | Коментар во кодот |"
    echo "|---|---|---|"
    printf '%s\n' "$entries" | awk -F'\t' -v n="$n" '$1 == n {
      decl = $4; gsub(/\|/, "\\|", decl); text = $5; gsub(/\|/, "\\|", text); gsub(/</, "\\&lt;", text); gsub(/>/, "\\&gt;", text)
      printf "| [%s:%d](%s#L%d) | `%s` | %s |\n", $2, $3, $2, $3, decl, text
    }'
  done
} > "$out"

echo "Wrote $out ($(printf '%s\n' "$entries" | wc -l | tr -d ' ') entries)"
