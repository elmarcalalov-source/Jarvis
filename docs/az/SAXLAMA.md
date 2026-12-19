# Jarvis layihəsini saxlamaq (tərtibatçı bələdçisi)

Jarvis açıq mənbəli [AvenoxBeyin](https://github.com/avenoxai/avenoxbeyin) mühərrikinin (MIT) Azərbaycan dilli, Windows-yönümlü paylamasıdır. Əsas prinsip: **mühərrikə toxunma, Jarvis-i üstünə qoy** — beləcə həftəlik upstream birləşdirməsi münaqişəsiz keçir.

## Quruluş

| Yol | Nədir |
|---|---|
| `README.md`, `jarvis.md`, `AGENTS.md`, `CLAUDE.md` | İstifadəçi və agent üçün giriş nöqtələri |
| `jarvis-install.ps1` | Windows bir-sətirlik quraşdırıcı (**generasiya olunur**, ASCII) |
| `jarvis-install.sh` | macOS bir-sətirlik quraşdırıcı (əl ilə yazılır, UTF-8 bash 3.2; `.ps1` ilə eyni 5 addım) |
| `tools/jarvis-install.src.ps1` | Quraşdırıcının oxunaqlı mənbəyi (Azərbaycan hərfləri ilə) |
| `jarvis/skills/jarvis-tanis/SKILL.md` | Tanışlıq bacarığı (müsahibə, kompüter analizi, imkanlar) |
| `jarvis/companion/*.md` | Yeni qurulum üçün Azərbaycan dilli başlanğıc qeydlər (Core, Kurallar, Last-Session, Journal) |
| `jarvis/skills-local/*.md` | Rəsmi bacarıqlara Azərbaycan dili əlavələri (`.agents/skills-local/`-a bir dəfə səpilir) |
| `jarvis/VERSION` | Jarvis buraxılış versiyası |
| `template/.claude/scripts/beyin_v3_jarvis.py` | Overlay kodu: installer qarmaqları + `scan` / `launcher` / `bypass` / `model` əmrləri |
| `template/.claude/scripts/beyin_v3_jarvis_data.py` | `jarvis/` qovluğundan **generasiya olunan** məlumat modulu |
| `tools/` | `build_overlay.py`, `build_installer.py`, `build-release.sh`, `run-fast-tests.py`, `upstream-sync.sh`, `systemd/` |
| `tests/v3_jarvis_test.py` | Jarvis qatının testləri |
| `docs/az/` | Azərbaycan dilli sənədlər |
| `assets/` | Loqo və video posteri |
| qalan hər şey | Upstream mühərrik — dəyişmə |

Niyə məlumat `.py` faylına yığılır? Release paketi və köhnə updater-lər yalnız `template/.claude/scripts/beyin_v3*.py` kimi icazəli yolları qəbul edir. Ona görə bacarıq mətni, başlanğıc qeydlər və ikon bir runtime modulunun içində daşınır.

### Upstream fayllarında Jarvis dəyişiklikləri (tam siyahı)

| Fayl | Dəyişiklik |
|---|---|
| `scripts/install_v3.py` | `_jarvis_overlay()` qarmağı (`EMBEDDED_SKILLS` sətrindən sonra) və companion bootstrap-dan əvvəl bir sətir `JARVIS.prepare(...)` |
| `template/.claude/scripts/beyin_v3_releases.py` | `CHANNEL` sabiti; `OFFICIAL`, `WEB`, `OFFICIAL_WEBS` ondan qurulur. Yeniləmə kanalı tamamilə buradadır — `beyin_v3_update.py` 3.28.1-dən bunu `import` edir, öz sabiti yoxdur (əvvəlki `OFFICIAL` qarmağı artıq lazımsızdır). |
| `tests/v3_hook_previous_release_test.py` | Plan müqayisəsində iki overlay skripti (`beyin_v3_jarvis*.py`) gözlənilən fərq sayılır |
| `LICENSE` | Əlavə müəllif sətri (orijinal Avenox sətri qalır — MIT tələbi) |
| `README.md` | Tam əvəz olunub; orijinal `docs/UPSTREAM-README.md`-dədir (`upstream-sync.sh` hər birləşmədə Jarvis README-sini saxlayır və upstream README-ni ora yazır) |
| `.gitignore` | `/dist/` |
| `.github/workflows/` | Çıxarılıb (upstream CI burada işlədilmir; `upstream-sync.sh` hər birləşdirmədən sonra yenidən çıxarır) |

Overlay release paketinin işlədiyi hər yerdə aktivdir (açılmış paket və ya updater-in müvəqqəti qovluğu). Mənbə qovluğunda (`jarvis/VERSION` faylı ilə tanınır) isə söndürülüb və qurulum sadə upstream kimi davranır — buna görə upstream test dəsti dəyişmədən keçir; orada `BEYIN_JARVIS_OVERLAY=1` onu açır.

`update` yalnız idarə olunan faylları dəyişir və installer qarmaqlarını işlətmir: upstream vault-u `update` ilə Jarvis-ə keçəndə bacarıq və skriptlər gəlir, `skills-local` əlavələri isə `beyin_v3_jarvis.py seed` ilə bir dəfə səpilir (jarvis.md və quraşdırıcı bunu özü edir).

Yeniləmə kanalı: yeni buraxılışlar yalnız `CHANNEL` deposundan soruşulur. Upstream adları `OFFICIAL_WEBS`-də yalnız köhnə keşin doğrulanması üçün qalır; Jarvis-ə keçid zamanı `prepare()` yad keşi unudur.

## Gündəlik iş

```sh
python3 tools/build_overlay.py      # jarvis/ dəyişəndən sonra
python3 tools/build_installer.py    # tools/jarvis-install.src.ps1 dəyişəndən sonra
python3 tools/run-fast-tests.py     # ~2 dəq: Jarvis testləri + toxunulan sahələrin upstream testləri
python3 scripts/run_v3_tests.py     # tam dəst, ~10 dəq (buraxılışdan əvvəl)
```

Quraşdırıcı mənbəyində qayda: istifadəçiyə görünən hər mətn `Say` / `Ok` / `Warn` / `Ask` / `T` funksiyalarından keçməlidir (onlar `\uXXXX` kodlarını açır); `exit` yazma (`irm | iex` altında istifadəçinin pəncərəsini bağlayar); yalnız Windows PowerShell 5.1 sintaksisi.

## Versiya sxemi

Updater yalnız `X.Y.Z` formasını qəbul edir və böyük rəqəm `3` qalmalıdır (mühərrik `.beyin-version`-un `3.` ilə başlamasına baxır).

- Jarvis versiyası upstream versiyasını izləyir: upstream `3.21.0` → Jarvis `3.21.0`.
- Eyni upstream bazası üzərində yalnız-Jarvis düzəlişi: patch +1 (`3.21.1`, `3.21.2` …).
- Upstream özü patch buraxsa (`3.21.N`) və həmin nömrə Jarvis-də artıq istifadə olunubsa: Jarvis-in son versiyasından böyük növbəti patch götürülür. Yeganə sərt qayda: **hər Jarvis buraxılışı əvvəlkindən böyük olmalıdır**.
- Versiya `jarvis/VERSION`-da yazılır; upstream `VERSION` faylına toxunulmur (münaqişə olmasın). Upstream bazası buraxılış qeydlərində göstərilir.
- Etiket: `vX.Y.Z`. Fayl adları mühərrikin gözlədiyi kimi qalır: `beyin-v3-X.Y.Z.zip` (+ `.sha256`); əlavələr: `jarvis-extras-X.Y.Z.zip` (+ `.sha256`).

## Buraxılış

```sh
python3 scripts/run_v3_tests.py
tools/build-release.sh                                   # dist/ altına yığır
python3 scripts/verify_v3_release.py --package dist/beyin-v3-X.Y.Z.zip --baseline <əvvəlki-buraxılış>.zip
git push origin main
gh release create vX.Y.Z --repo elmarcalalov-source/Jarvis --target main --latest \
   dist/beyin-v3-X.Y.Z.zip dist/beyin-v3-X.Y.Z.zip.sha256 \
   dist/jarvis-extras-X.Y.Z.zip dist/jarvis-extras-X.Y.Z.zip.sha256 --title "Jarvis X.Y.Z" --notes-file <qeydlər>
```

Etiketi `gh release create --target main` özü GitHub-da yaradır. Yerli `vX.Y.Z` etiketləri upstream-dən gəlir və upstream commit-lərinə baxır — onları **push etmə** (`git push --tags` işlətmə), yoxsa Jarvis buraxılışı upstream koduna bağlanar.

Buraxılış **draft və ya prerelease olmamalıdır** — updater yalnız sabit `releases/latest`-i görür. Tanıtım videosu (`Jarvis.mp4`) git-də saxlanmır; README-dəki keçid `v3.21.0` buraxılışının faylına baxır.

## Həftəlik upstream sinxronu ("süzgəc")

```sh
tools/upstream-sync.sh             # yerli: budaq + merge + testlər + dist/upstream-sync-report.md
tools/upstream-sync.sh --publish   # üstəlik budağı push edir və PR açır
```

Skript `upstream/main`-i `upstream-sync/<versiya-və-ya-tarix>` budağına birləşdirir, sürətli testləri işlədir, hesabat yazır və masaüstü bildirişi göndərir. `main`-ə heç vaxt özü yazmır; münaqişə olsa budağı geri götürür və hesabatda faylları sadalayır. PR-ı nəzərdən keçirəndə: `beyin.md` dəyişibsə, uyğun dəyişikliyi `jarvis.md`-yə köçür; `install_v3.py`-da qarmaqların yerində olduğunu yoxla.

Avtomatik həftəlik işə salma (systemd user timer; GitHub Actions istifadə olunmur):

```sh
mkdir -p ~/.config/systemd/user
cp tools/systemd/jarvis-upstream-sync.{service,timer} ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now jarvis-upstream-sync.timer
systemctl --user list-timers jarvis-upstream-sync.timer
```

Depo `~/Projects/jarvis`-dən başqa yerdədirsə, `.service` faylındakı iki yolu düzəlt.

## Məlum məhdudiyyətlər

- Mühərrikin öz mesajları (`doctor`, installer xətaları) və rəsmi bacarıqların mətni türk/ingilis dilindədir; Jarvis onları istifadəçiyə Azərbaycan dilində izah edir (`skills-local` əlavələri).
- Mühərrikin bəzi xəbərdarlıqları upstream sənədlərinə (`avenoxai/avenoxbeyin/.../docs/v3/...`) keçid verir; eyni sənədlər bu depoda `docs/v3/` altındadır.
- Vault kökündəki yeniləmə qısayolunun adı upstream-dən gəlir (`Beyni Guncelle.cmd`).
- Çox-kompüterli Git sinxronu istifadə olunursa, `docs/v3/MULTI-MACHINE.md`-dəki `.gitignore` tövsiyəsinə `jarvis-tanis` bacarıq qovluqlarını da əlavə edin (`.agents/`, `.claude/`, `.kiro/` altında `skills/jarvis-tanis/`).
