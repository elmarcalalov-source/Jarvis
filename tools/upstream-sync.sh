#!/usr/bin/env bash
# Jarvis "süzgəc": upstream (AvenoxBeyin) dəyişikliklərini ayrıca budağa birləşdirir, test edir, hesabat yazır.
#
#   tools/upstream-sync.sh              # yerli: fetch, budaq, merge, sürətli testlər, hesabat (heç nə push edilmir)
#   tools/upstream-sync.sh --publish    # üstəlik: budağı push edir və gh ilə PR açır
#   tools/upstream-sync.sh --full-tests # sürətli alt-dəst əvəzinə bütün testlər (~10 dəq)
#
# Heç vaxt main-ə birbaşa yazmır. İşçi ağac təmiz deyilsə, toxunmadan dayanır.
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root" || exit 1
publish=0; full=0
for arg in "$@"; do
  case "$arg" in
    --publish) publish=1 ;;
    --full-tests) full=1 ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    *) echo "Naməlum parametr: $arg" >&2; exit 2 ;;
  esac
done

py="${PYTHON:-python3}"
report="$root/dist/upstream-sync-report.md"
mkdir -p "$root/dist"
committer=(-c "user.name=${GIT_AUTHOR_NAME:-Jarvis sync}" -c "user.email=${GIT_AUTHOR_EMAIL:-jarvis-sync@users.noreply.github.com}")

notify() {
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a Jarvis "Jarvis upstream sync" "$1" 2>/dev/null || true
  fi
  echo "$1"
}
die() { notify "XƏTA: $1"; exit 1; }

git remote get-url upstream >/dev/null 2>&1 || die "'upstream' remote yoxdur (git remote add upstream https://github.com/avenoxai/avenoxbeyin)"
[ -z "$(git status --porcelain)" ] || die "İşçi ağac təmiz deyil; əvvəlcə dəyişiklikləri commit edin və ya kənara qoyun."
start_branch="$(git rev-parse --abbrev-ref HEAD)"

git fetch --quiet --tags upstream || die "upstream fetch alınmadı (şəbəkə?)"
base="$(git merge-base main upstream/main)" || die "main ilə upstream/main ortaq əcdada malik deyil"
new_commits="$(git rev-list --count "main..upstream/main")"
if [ "$new_commits" -eq 0 ]; then
  printf '# Upstream sync — %s\n\nYeni upstream dəyişikliyi yoxdur (upstream/main = %s).\n' "$(date +%F)" "$(git rev-parse --short upstream/main)" > "$report"
  notify "Yeni upstream dəyişikliyi yoxdur."
  exit 0
fi

upstream_version="$(git show upstream/main:VERSION 2>/dev/null | tr -d ' \r\n')"
current_version="$(git show main:VERSION | tr -d ' \r\n')"
latest_tag="$(git describe --tags --abbrev=0 upstream/main 2>/dev/null || true)"
if [ -n "$upstream_version" ] && [ "$upstream_version" != "$current_version" ]; then
  label="$upstream_version"
else
  label="$(date +%Y%m%d)"
fi
branch="upstream-sync/$label"
if git show-ref --verify --quiet "refs/heads/$branch"; then
  branch="$branch-$(date +%H%M)"
fi

git checkout --quiet -b "$branch" main || die "budaq yaradıla bilmədi: $branch"
git "${committer[@]}" merge --no-ff --no-edit -m "Merge upstream AvenoxBeyin ${upstream_version:-$label} into Jarvis" upstream/main >/dev/null 2>&1
merge_status=$?

# Upstream CI iş axınları Jarvis deposunda saxlanmır (bax docs/az/SAXLAMA.md): geri gələnləri yenidən çıxar.
auto_resolved=""
if [ -n "$(git ls-files -- .github/workflows)" ]; then
  git rm -r --quiet --force --ignore-unmatch -- .github/workflows >/dev/null 2>&1
  auto_resolved="- \`.github/workflows/\` yenidən çıxarıldı (upstream CI Jarvis deposunda işlədilmir)."
fi
# README.md Jarvis-də tam əvəz olunub (bax docs/az/SAXLAMA.md): upstream onu dəyişibsə, münaqişə olsa da
# olmasa da Jarvis README-si saxlanır, upstream mətni isə docs/UPSTREAM-README.md-yə yazılır ki, qarışmasın.
if ! git diff --quiet "$base" upstream/main -- README.md; then
  git checkout --quiet main -- README.md
  git show upstream/main:README.md > docs/UPSTREAM-README.md
  git add -- README.md docs/UPSTREAM-README.md
  auto_resolved="${auto_resolved:+$auto_resolved
}- \`README.md\`: Jarvis README-si saxlanıldı; upstream README \`docs/UPSTREAM-README.md\`-yə yazıldı."
fi
conflicts="$(git diff --name-only --diff-filter=U)"
if [ "$merge_status" -ne 0 ] && [ -z "$conflicts" ]; then
  # Yalnız avtomatik həll olunan münaqişələr idi (iş axınları, README): merge-i tamamla.
  git "${committer[@]}" commit --quiet --no-edit && merge_status=0
elif [ "$merge_status" -eq 0 ] && [ -n "$(git status --porcelain)" ]; then
  git "${committer[@]}" commit --quiet -m "Jarvis post-merge fixups: drop upstream CI, keep Jarvis README"
fi

test_summary="işlədilmədi (merge münaqişəsi var)"
test_status=0
if [ "$merge_status" -eq 0 ]; then
  "$py" tools/build_overlay.py --check >/dev/null 2>&1 || test_status=1
  "$py" tools/build_installer.py --check >/dev/null 2>&1 || test_status=1
  test_log="$root/dist/upstream-sync-tests.log"
  started=$(date +%s)
  if [ "$full" -eq 1 ]; then
    "$py" scripts/run_v3_tests.py > "$test_log" 2>&1 || test_status=1
    mode="tam dəst"
  else
    "$py" tools/run-fast-tests.py > "$test_log" 2>&1 || test_status=1
    mode="sürətli alt-dəst"
  fi
  elapsed=$(( $(date +%s) - started ))
  verdict="UĞURSUZ"; [ "$test_status" -eq 0 ] && verdict="KEÇDİ"
  test_summary="$mode, ${elapsed}s — $verdict; son sətirlər: \`$(tail -n 2 "$test_log" | tr '\n' ' ' | cut -c1-300)\`"
fi

merge_text="təmiz"; [ "$merge_status" -eq 0 ] || merge_text="**MÜNAQİŞƏ — əl ilə həll lazımdır**"
{
  echo "# Upstream sync — $(date +%F)"
  echo
  echo "- Budaq: \`$branch\`"
  echo "- Upstream: \`$(git rev-parse --short upstream/main)\` (VERSION ${upstream_version:-?}, son etiket ${latest_tag:-?})"
  echo "- Jarvis main: \`$(git rev-parse --short main)\` (upstream bazası VERSION $current_version)"
  echo "- Yeni upstream commit-ləri: $new_commits"
  echo "- Merge: $merge_text"
  echo "- Testlər: $test_summary"
  [ -n "$auto_resolved" ] && echo "$auto_resolved"
  echo
  if [ -n "$conflicts" ]; then
    echo "## Münaqişəli fayllar"
    echo
    while IFS= read -r file; do echo "- \`$file\`"; done <<< "$conflicts"
    echo
    echo "Həll: \`git checkout -b $branch main && git merge upstream/main\`, faylları düzəlt, \`git add\`, \`git commit\`. Jarvis qaydası: mühərrik fayllarında upstream variantı əsasdır; Jarvis dəyişiklikləri yalnız \`docs/az/SAXLAMA.md\`-də sadalanan kiçik qarmaqlardır."
    echo
  fi
  echo "## Jarvis-in toxunduğu upstream fayllarında dəyişiklik"
  echo
  touched="$(git diff --name-only "$base" upstream/main -- scripts/install_v3.py template/.claude/scripts/beyin_v3_releases.py template/.claude/scripts/beyin_v3_update.py scripts/build_v3_release.py tests/v3_releases_test.py LICENSE README.md beyin.md VERSION .gitignore)"
  if [ -n "$touched" ]; then
    while IFS= read -r file; do echo "- \`$file\`"; done <<< "$touched"
  else
    echo "Yoxdur."
  fi
  echo
  echo "## Upstream dəyişiklikləri (commit-lər)"
  echo
  git log --no-merges --pretty='- %h %s (%ad)' --date=short "$base..upstream/main" | head -n 200
  echo
  echo "## Dəyişən fayllar (statistika)"
  echo
  echo '```'
  git diff --stat "$base" upstream/main | tail -n 40
  echo '```'
  echo
  echo "## Növbəti addımlar"
  echo
  echo "1. Hesabatı və diff-i nəzərdən keçir; \`beyin.md\` dəyişibsə, eyni dəyişikliyi \`jarvis.md\`-yə uyğunlaşdır."
  echo "2. \`jarvis/VERSION\` faylını yenilə (versiya sxemi: \`docs/az/SAXLAMA.md\`)."
  echo "3. PR-ı birləşdir, \`tools/build-release.sh\` ilə paketi yığ və buraxılışı dərc et."
} > "$report"

if [ -n "$conflicts" ]; then
  git merge --abort >/dev/null 2>&1 || git reset --quiet --merge
  git checkout --quiet "$start_branch"
  git branch --quiet -D "$branch"
  notify "Upstream ${upstream_version:-$label}: merge münaqişəsi ($(echo "$conflicts" | wc -l) fayl). Hesabat: $report"
  exit 3
fi

if [ "$publish" -eq 1 ]; then
  if git remote get-url origin >/dev/null 2>&1 && command -v gh >/dev/null 2>&1; then
    if git push --quiet -u origin "$branch"; then
      gh pr create --base main --head "$branch" \
        --title "Upstream sync: AvenoxBeyin ${upstream_version:-$label}" \
        --body-file "$report" || notify "PR açıla bilmədi; budaq push edilib: $branch"
    else
      notify "Push alınmadı: $branch (token icazələri?)"
    fi
  else
    notify "--publish üçün 'origin' remote və gh lazımdır; budaq yalnız yerlidir."
  fi
fi

git checkout --quiet "$start_branch"
if [ "$test_status" -eq 0 ]; then
  notify "Upstream ${upstream_version:-$label}: $new_commits yeni commit, merge təmiz, testlər keçdi. Budaq: $branch. Hesabat: $report"
else
  notify "Upstream ${upstream_version:-$label}: merge təmiz, amma TESTLƏR UĞURSUZ. Budaq: $branch. Hesabat: $report"
  exit 4
fi
