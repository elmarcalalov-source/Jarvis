#!/bin/bash
# =====================================================================================
#  Jarvis - one-line macOS installer.   Created by Elmar Calalov.
#  https://github.com/elmarcalalov-source/Jarvis
#
#  Run in Terminal:
#      curl -fsSL https://raw.githubusercontent.com/elmarcalalov-source/Jarvis/main/jarvis-install.sh | bash
#
#  Unattended:
#      curl -fsSL https://raw.githubusercontent.com/elmarcalalov-source/Jarvis/main/jarvis-install.sh | bash -s -- --yes
#
#  Options: --yes (accept the safe defaults, ask nothing)   --vault <path>
#           --bypass (enable bypass mode; never implied by --yes)
#           --model <fable|opus|sonnet|haiku>   --no-launch (do not start Claude Code at the end)
#
#  The macOS twin of jarvis-install.ps1: same five steps, same safety gates
#  (SHA-256 of the release package, safe extraction, notes are never overwritten, rerunnable).
#  Questions are read from /dev/tty, so they work under `curl | bash`.
# =====================================================================================

REPO='elmarcalalov-source/Jarvis'
YES=0; VAULT=''; BYPASS=0; MODEL=''; NO_LAUNCH=0

while [ $# -gt 0 ]; do
    case "$1" in
        --yes|-y) YES=1 ;;
        --vault) shift; VAULT="${1:-}" ;;
        --vault=*) VAULT="${1#--vault=}" ;;
        --bypass) BYPASS=1 ;;
        --model) shift; MODEL="${1:-}" ;;
        --model=*) MODEL="${1#--model=}" ;;
        --no-launch) NO_LAUNCH=1 ;;
        -h|--help) sed -n 2,18p "$0" 2>/dev/null; exit 0 ;;
        *) echo "Naməlum seçim: $1" >&2; exit 2 ;;
    esac
    shift
done

if [ "$(uname -s)" != "Darwin" ]; then
    echo "Bu quraşdırıcı macOS üçündür. Windows: jarvis-install.ps1; Linux: jarvis.md bələdçisi." >&2
    exit 1
fi

# No terminal to ask on (e.g. CI): behave like --yes.
if ! { : </dev/tty; } 2>/dev/null; then YES=1; NO_LAUNCH=1; fi

LOG_DIR="$HOME/Library/Logs/Jarvis"
LOG_FILE="$LOG_DIR/install.log"
mkdir -p "$LOG_DIR"
{ echo; echo "===== Jarvis install $(date '+%Y-%m-%d %H:%M:%S') ====="; } >>"$LOG_FILE"

TEMP="$(mktemp -d "${TMPDIR:-/tmp}/jarvis-install.XXXXXX")"
trap 'rm -rf "$TEMP"' EXIT
WARNINGS=()

c_cyan=$'\033[36m'; c_green=$'\033[32m'; c_yellow=$'\033[33m'; c_red=$'\033[31m'; c_off=$'\033[0m'
log()  { printf '%s\n' "$*" >>"$LOG_FILE"; }
say()  { printf '%s\n' "$*"; log "$*"; }
step() { printf '\n%s== %s ==%s\n' "$c_cyan" "$*" "$c_off"; log "== $* =="; }
ok()   { printf '%s  [OK] %s%s\n' "$c_green" "$*" "$c_off"; log "[OK] $*"; }
warn() { printf '%s  [!] %s%s\n' "$c_yellow" "$*" "$c_off"; log "[!] $*"; WARNINGS+=("$*"); }
fail() {
    printf '\n%sXƏTA: %s%s\n' "$c_red" "$*" "$c_off"; log "ERROR: $*"
    printf '%sQuraşdırma tamamlanmadı. Jurnal: %s%s\n' "$c_yellow" "$LOG_FILE" "$c_off"
    printf '%sProblemi düzəldib eyni əmri yenidən işlədə bilərsiniz - skript qaldığı yerdən davam edir.%s\n' "$c_yellow" "$c_off"
    printf '%sKömək: https://github.com/%s/issues%s\n' "$c_yellow" "$REPO" "$c_off"
    exit 1
}
# ask "question" default(1=yes,0=no) -> exit status 0 for yes
ask() {
    local question="$1" default="$2" hint answer
    if [ "$YES" = 1 ]; then [ "$default" = 1 ]; return; fi
    if [ "$default" = 1 ]; then hint='[B/x]'; else hint='[b/X]'; fi
    printf '%s %s ' "$question" "$hint" >/dev/tty
    IFS= read -r answer </dev/tty || answer=''
    log "$question -> ${answer:-<default>}"
    case "$(printf '%s' "$answer" | tr '[:upper:]' '[:lower:]')" in
        '') [ "$default" = 1 ] ;;
        b|bəli|beli|h|hə|he|y|yes) return 0 ;;
        *) return 1 ;;
    esac
}
read_tty() { local answer; printf '%s ' "$1" >/dev/tty; IFS= read -r answer </dev/tty || answer=''; printf '%s' "$answer"; }
has() { command -v "$1" >/dev/null 2>&1; }
clt_ready() { xcode-select -p >/dev/null 2>&1; }

export PATH="$HOME/.local/bin:$PATH"
export PYTHONUTF8=1

printf '%s\n' "${c_cyan}"
cat <<'BANNER'
      ██╗ █████╗ ██████╗ ██╗   ██╗██╗███████╗
      ██║██╔══██╗██╔══██╗██║   ██║██║██╔════╝
      ██║███████║██████╔╝██║   ██║██║███████╗
 ██   ██║██╔══██║██╔══██╗╚██╗ ██╔╝██║╚════██║
 ╚█████╔╝██║  ██║██║  ██║ ╚████╔╝ ██║███████║
  ╚════╝ ╚═╝  ╚═╝╚═╝  ╚═╝  ╚═══╝  ╚═╝╚══════╝
BANNER
printf '%s' "${c_off}"
say '  Şəxsi süni intellekt köməkçiniz - sizi tanıyan və hər gün öyrənən. (macOS)'

# ------------------------------------------------------------------------- 1. tools
step '1/5  Lazımi proqramlar'

PY=''
python_ok() { "$1" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)' >/dev/null 2>&1; }
for candidate in python3.13 python3.12 python3.11 python3; do
    path="$(command -v "$candidate" 2>/dev/null)" || continue
    # Without the Command Line Tools /usr/bin/python3 is a stub that opens an install dialog.
    if [ "$path" = /usr/bin/python3 ] && ! clt_ready; then continue; fi
    if python_ok "$path"; then PY="$path"; break; fi
done
if [ -n "$PY" ]; then
    ok "Python tapıldı: $("$PY" -c 'import platform; print(platform.python_version())')"
else
    say '  Python 3.11+ tapılmadı. uv (Astral) ilə istifadəçi qovluğuna Python 3.12 qurulacaq (admin şifrəsi lazım deyil).'
    ask '  Python qurulsun?' 1 || fail 'Python olmadan Jarvis işləmir. Quraşdırma dayandırıldı.'
    if ! has uv; then
        curl -LsSf https://astral.sh/uv/install.sh -o "$TEMP/uv-install.sh" || fail 'uv quraşdırıcısı yüklənmədi. İnternet bağlantısını yoxlayın.'
        sh "$TEMP/uv-install.sh" >>"$LOG_FILE" 2>&1 || fail 'uv qurulmadı. Jurnala baxın.'
    fi
    UV="$(command -v uv || echo "$HOME/.local/bin/uv")"
    "$UV" python install 3.12 >>"$LOG_FILE" 2>&1 || fail 'Python 3.12 qurulmadı. Jurnala baxın.'
    PY="$("$UV" python find 3.12 2>/dev/null)"
    python_ok "$PY" || fail 'Python qurulsa da işə düşmədi. Jurnala baxın.'
    ok "Python quruldu: $PY"
fi

if clt_ready && has git; then
    ok 'Git tapıldı.'
else
    warn 'Git (Xcode Command Line Tools) yoxdur. Jarvis onsuz işləyir; lazım olsa: xcode-select --install'
fi

if has claude; then
    ok 'Claude Code tapıldı.'
else
    say '  Claude Code tapılmadı. Jarvis onun üzərində işləyir (Anthropic-in rəsmi proqramı).'
    ask '  Claude Code rəsmi quraşdırıcı ilə qurulsun?' 1 || fail 'Claude Code olmadan Jarvis işləmir. Quraşdırma dayandırıldı.'
    # Official native installer, as documented by Anthropic: curl -fsSL https://claude.ai/install.sh | bash
    curl -fsSL https://claude.ai/install.sh -o "$TEMP/claude-install.sh" || fail 'Claude Code quraşdırıcısı yüklənmədi.'
    bash "$TEMP/claude-install.sh" 2>&1 | tee -a "$LOG_FILE"
    hash -r
    has claude || fail 'Claude Code quruldu, amma tapılmadı. Terminalı bağlayıb yenidən açın və eyni əmri təkrar işlədin.'
    ok 'Claude Code quraşdırıldı.'
fi
# New Terminal windows must find claude, jarvis and beyin in ~/.local/bin.
for rc in "$HOME/.zshrc" "$HOME/.bash_profile"; do
    if [ "$rc" = "$HOME/.zshrc" ] || [ -f "$rc" ]; then
        grep -qs '.local/bin' "$rc" || { printf '\n# Jarvis\nexport PATH="$HOME/.local/bin:$PATH"\n' >>"$rc"; say "  ~/.local/bin PATH-a əlavə edildi: $rc"; }
    fi
done

# ------------------------------------------------------------------------- 2. sign in
step '2/5  Claude hesabına giriş'
claude_login() {  # prints true / false / unknown
    "$PY" - <<'PYEOF' 2>/dev/null || echo unknown
import json, subprocess
try:
    out = subprocess.run(['claude', 'auth', 'status'], capture_output=True, text=True, timeout=30).stdout
    value = json.loads(out).get('loggedIn')
    print('unknown' if value is None else ('true' if value else 'false'))
except Exception:
    print('unknown')
PYEOF
}
logged="$(claude_login)"
if [ "$logged" = true ]; then
    ok 'Claude hesabınıza artıq daxil olmusunuz.'
elif [ "$YES" = 1 ]; then
    warn 'Avtomatik rejimdə giriş addımı keçildi. Jarvis-i ilk dəfə açanda Claude Code özü giriş istəyəcək.'
else
    say '  Jarvis sizin Claude hesabınızla işləyir. Bunun üçün Claude abunəliyi lazımdır:'
    say '  Pro və ya Max (şəxsi), ya da Team/Enterprise (iş hesabı). Hesabınız yoxdursa: https://claude.ai'
    say '  İndi brauzer açılacaq - hesabınıza daxil olub icazə verin, sonra bu pəncərəyə qayıdın.'
    if ask '  Giriş başlasın?' 1; then
        attempt=0
        while :; do
            attempt=$((attempt + 1))
            claude auth login </dev/tty >/dev/tty 2>&1 || true
            logged="$(claude_login)"
            if [ "$logged" = true ]; then ok 'Giriş uğurla tamamlandı.'; break; fi
            if [ "$logged" = unknown ] && ask '  Brauzerdə giriş uğurla bitdi?' 1; then ok 'Giriş təsdiqləndi (sizin sözünüzlə).'; break; fi
            if [ "$attempt" -ge 3 ] || ! ask '  Giriş hələ tamamlanmayıb. Yenidən cəhd edək?' 1; then
                warn 'Giriş tamamlanmadı. Jarvis-i ilk dəfə açanda Claude Code özü giriş istəyəcək.'
                break
            fi
        done
    else
        warn 'Giriş keçildi. Jarvis-i ilk dəfə açanda Claude Code özü giriş istəyəcək.'
    fi
fi

# ------------------------------------------------------------------------- 3. vault
step '3/5  Jarvis qovluğu və yaddaş sistemi'
if [ -z "$VAULT" ]; then
    VAULT="$HOME/Jarvis"
    say "  Jarvis bu qovluğa qurulacaq: $VAULT"
    if ! ask '  Bu qovluq uyğundur?' 1; then
        custom="$(read_tty '  Qovluğun tam yolunu yazın:')"
        [ -n "$custom" ] && VAULT="${custom/#\~/$HOME}"
    fi
fi
case "$VAULT" in /*) ;; *) fail 'Qovluğun tam yolu lazımdır, məsələn /Users/Ad/Jarvis' ;; esac
mkdir -p "$VAULT" || fail "Qovluq yaradıla bilmədi: $VAULT"
VAULT="$(cd "$VAULT" && pwd -P)"
case "$VAULT" in
    *"/Library/Mobile Documents/"*|*"/Library/CloudStorage/"*|*/Dropbox/*|*"/Google Drive/"*)
        warn 'Bu qovluq bulud sinxronu daxilindədir; sinxron münaqişələri yarana bilər. Adi yerli qovluq tövsiyə olunur.' ;;
esac

say '  Rəsmi paket GitHub-dan yüklənir və yoxlanır...'
TAG="$(curl -fsS -H 'User-Agent: jarvis-setup' "https://api.github.com/repos/$REPO/releases/latest" 2>/dev/null \
      | "$PY" -c 'import json,sys
r = json.load(sys.stdin)
print("" if r.get("draft") or r.get("prerelease") else r.get("tag_name", ""))' 2>/dev/null)"
if [ -z "$TAG" ]; then
    # API rate limit or network filter: read the tag from the redirect of /releases/latest.
    TAG="$(curl -fsSI -H 'User-Agent: jarvis-setup' "https://github.com/$REPO/releases/latest" 2>/dev/null \
          | tr -d '\r' | awk 'tolower($1)=="location:"{print $2}' | sed 's#/*$##; s#.*/##')"
fi
printf '%s' "$TAG" | grep -Eq '^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$' \
    || fail 'Jarvis-in sabit buraxılışı (release) tapılmadı. İnternet bağlantısını yoxlayıb yenidən cəhd edin.'
VERSION="${TAG#v}"
ZIP_NAME="beyin-v3-$VERSION.zip"
BASE="https://github.com/$REPO/releases/download/$TAG"
ZIP="$TEMP/$ZIP_NAME"
curl -fsSL "$BASE/$ZIP_NAME" -o "$ZIP" && curl -fsSL "$BASE/$ZIP_NAME.sha256" -o "$ZIP.sha256" \
    || fail 'Paket yüklənə bilmədi. İnternet bağlantısını yoxlayıb yenidən cəhd edin.'
expected="$(awk '{print tolower($1); exit}' "$ZIP.sha256")"
actual="$(shasum -a 256 "$ZIP" | awk '{print $1}')"
if ! printf '%s' "$expected" | grep -Eq '^[a-f0-9]{64}$' || [ "$expected" != "$actual" ]; then
    fail 'Paketin SHA-256 yoxlaması uyğun gəlmədi. Təhlükəsizlik üçün quraşdırma dayandırıldı; bir az sonra yenidən cəhd edin.'
fi
ok "Paket yoxlandı: v$VERSION"

PKG="$TEMP/pkg"
"$PY" -I - "$ZIP" "$PKG" >>"$LOG_FILE" 2>&1 <<'PYEOF' || fail 'Paket arxivi təhlükəsiz açıla bilmədi. Quraşdırma dayandırıldı.'
import pathlib, stat, sys, zipfile
source, target = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]).resolve()
with zipfile.ZipFile(source) as archive:
    for item in archive.infolist():
        name = item.filename
        if name.startswith(('/', '\\')) or ':' in name or '..' in pathlib.PurePosixPath(name.replace('\\', '/')).parts:
            sys.exit('unsafe path: ' + name)
        if stat.S_ISLNK(item.external_attr >> 16):
            sys.exit('symbolic link: ' + name)
        if not (target / name).resolve().is_relative_to(target):
            sys.exit('outside target: ' + name)
    archive.extractall(target)
for required in ('manifest.json', 'scripts/install_v3.py'):
    if not (target / required).is_file():
        sys.exit('incomplete package: ' + required)
print('OK')
PYEOF

INSTALLER="$PKG/scripts/install_v3.py"
SKILL="$VAULT/.agents/skills/jarvis-tanis/SKILL.md"
HELPER="$VAULT/.claude/scripts/beyin_v3_jarvis.py"
FRESH=1
cd "$VAULT" || fail "Qovluğa keçmək olmur: $VAULT"
if [ -f "$VAULT/.beyin-version" ]; then
    # "Fresh" means the user has not been introduced yet: no identity note, or still the starter text.
    for core in "$VAULT"/*/Core.md; do
        [ -f "$core" ] || continue
        grep -q 'Hələ tanış olmamışıq' "$core" || FRESH=0
    done
    say '  Mövcud qurulum tapıldı: qeydləriniz qorunaraq yenilənir...'
    updated=0
    # A vault copied from another machine (git/backup) has no runtime pin here: install binds it to this Mac.
    if [ -f "$VAULT/.beyin-runtime.json" ] && [ -f "$SKILL" ]; then
        "$PY" beyin.py update --package "$ZIP" >>"$LOG_FILE" 2>&1 && updated=1
        [ "$updated" = 1 ] || fail 'Mövcud Jarvis qurulumu yenilənə bilmədi. Jurnala baxın; qeydlərinizə toxunulmayıb.'
    fi
    if [ "$updated" = 0 ]; then
        "$PY" -I "$INSTALLER" --vault "$VAULT" >>"$LOG_FILE" 2>&1 \
            || fail 'Mövcud qurulum yenilənə bilmədi. Jurnala baxın; qeydlərinizə toxunulmayıb.'
    fi
    "$PY" -I "$HELPER" seed --vault "$VAULT" >>"$LOG_FILE" 2>&1 || warn 'Azərbaycan dili əlavələri səpilə bilmədi.'
    ok 'Qurulum yeniləndi.'
else
    "$PY" -I "$INSTALLER" --vault "$VAULT" >>"$LOG_FILE" 2>&1 || fail 'Jarvis qurula bilmədi. Jurnala baxın.'
    ok 'Jarvis quruldu.'
fi
if "$PY" beyin.py doctor >>"$LOG_FILE" 2>&1; then ok 'Sağlamlıq yoxlaması keçdi.'
else warn 'Sağlamlıq yoxlaması xəbərdarlıq verdi. Jarvis açılanda "Jarvis işləyirmi?" deyə soruşun.'; fi
[ -f "$SKILL" ] && [ -f "$HELPER" ] || fail 'Qurulum natamamdır: Jarvis faylları tapılmadı.'

# ------------------------------------------------------------------------- 4. comfort settings
step '4/5  Rahatlıq ayarları'
say '  TAM İDARƏ (bypass rejimi):'
say '  Claude Code adətən hər fayl dəyişikliyi və hər əmrdən əvvəl icazə soruşur.'
say '  Bypass rejimində soruşmur: Jarvis işləri sizin yerinizə başdan sona, kəsilmədən görür.'
say '  Riski: Jarvis səhv etsə (məsələn, yanlış faylı dəyişsə), sizdən soruşmadan edəcək.'
say '  Bu ayar kompüterdəki bütün Claude Code sessiyalarına aiddir; ayar faylının ehtiyat nüsxəsi çıxarılır.'
say '  İstənilən vaxt Jarvis-ə "bypass rejimini bağla" deyə bilərsiniz.'
enable_bypass="$BYPASS"
if [ "$YES" = 0 ] && [ "$BYPASS" = 0 ] && ask '  Tam idarə (bypass) rejimi açılsın?' 0; then enable_bypass=1; fi
if [ "$enable_bypass" = 1 ]; then
    if "$PY" -I "$HELPER" bypass on >>"$LOG_FILE" 2>&1; then ok 'Bypass rejimi açıldı.'
    else warn 'Bypass rejimi açıla bilmədi; ayarlar dəyişdirilmədi.'; fi
else
    ok 'Bypass rejimi bağlı qaldı (Jarvis hər dəfə icazə soruşacaq).'
fi

echo
say '  JARVİS-İN "BEYNİ" (model):'
say '  1) Fable  - ən güclüsü: ən dərin düşünən; sizi öyrənmək və böyük işlər üçün (tövsiyə)'
say '  2) Opus   - güclü: ağır gündəlik işlər'
say '  3) Sonnet - sürətli və balanslı: adi gündəlik işlər'
say '  4) Haiku  - ən cəld və ən qənaətli: kiçik işlər'
say '  5) Dəyişmə - Claude Code-un öz seçimi qalsın'
say '  Güclü model daha yaxşı düşünür, amma daha yavaşdır və limitinizi daha tez xərcləyir.'
say '  Hansı modellərin açıq olduğu abunəliyinizdən asılıdır; sonra /model ilə dəyişə bilərsiniz.'
chosen=''
if [ -n "$MODEL" ]; then
    chosen="$(printf '%s' "$MODEL" | tr '[:upper:]' '[:lower:]' | tr -d ' ')"
elif [ "$YES" = 0 ]; then
    case "$(read_tty '  Seçiminiz [1-5, standart: 1]:' | tr -d ' ')" in
        ''|1) chosen=fable ;; 2) chosen=opus ;; 3) chosen=sonnet ;; 4) chosen=haiku ;; *) chosen='' ;;
    esac
fi
if [ -n "$chosen" ]; then
    if "$PY" -I "$HELPER" model set "$chosen" >>"$LOG_FILE" 2>&1; then ok "Standart model: $chosen"
    else warn 'Model ayarı yazıla bilmədi; Claude Code-da /model ilə seçin.'; fi
else
    ok 'Model ayarı dəyişdirilmədi.'
fi

echo
if ask '  Masaüstü üçün Jarvis qısayolu (Jarvis.command) və terminal üçün "jarvis" əmri yaradılsın?' 1; then
    launcher_json="$("$PY" -I "$HELPER" launcher --vault "$VAULT" --desktop 2>>"$LOG_FILE")"
    if [ $? -eq 0 ]; then
        log "$launcher_json"
        ok 'Qısayol və "jarvis" əmri yaradıldı.'
        case "$launcher_json" in *'"status": "exists"'*) warn 'Eyni adlı başqa "jarvis" əmri var; ona toxunulmadı.' ;; esac
    else
        warn 'Qısayol yaradıla bilmədi. Jarvis-i açmaq üçün: Jarvis qovluğunda "claude" yazın.'
    fi
fi

# ------------------------------------------------------------------------- 5. launch
step '5/5  Hazırdır!'
ok "Jarvis quruldu: $VAULT (v$VERSION)"
for w in "${WARNINGS[@]}"; do printf '%s  [!] %s%s\n' "$c_yellow" "$w" "$c_off"; done
say "  Jurnal: $LOG_FILE"
echo
say '  İndi Jarvis açılacaq və sizinlə tanış olacaq: bir neçə sual, icazənizlə kompüterin analizi,'
say '  əlavə imkanların seçimi və sonda yaddaş sınağı. İlk açılışda Claude Code qovluğa etibar'
say '  edib-etmədiyinizi soruşacaq - təsdiqləyin.'
say '  Sonralar Jarvis-i açmaq üçün: masaüstündəki Jarvis qısayolu və ya yeni Terminal-da "jarvis".'
[ "$NO_LAUNCH" = 1 ] && exit 0
ask '  Jarvis indi açılsın?' 1 || exit 0

PROMPT='Jarvis indicə jarvis-install.sh ilə quruldu (macOS).'
if [ "$FRESH" = 1 ]; then
    PROMPT="$PROMPT Bu ilk açılışdır: .agents/skills/jarvis-tanis/SKILL.md faylını oxu və oradakı İlk tanışlıq - tam axın bölməsini başdan sona icra et (salamlaşma, müsahibə, modellər, icazə ilə kompüter analizi, imkanların seçimi və adlandırılması, başqa köməkçilərdən köçürmə təklifi, gündəlik bələdçi, real yaddaş sınağı, yekun xülasə). Azərbaycan dilində danış, hər vacib addımdan əvvəl icazə al, yarıda dayanma."
else
    PROMPT="$PROMPT Mövcud qurulum yeniləndi. Azərbaycan dilində qısa salamlaş, beyin.py doctor --human ilə vəziyyəti yoxla və soruş: tanışlığı (jarvis-tanis) yenidən keçək, yoxsa adi işə davam edək?"
fi
cd "$VAULT" && exec claude "$PROMPT" </dev/tty >/dev/tty 2>&1
