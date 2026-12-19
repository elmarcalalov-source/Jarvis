<p align="center">
  <img src="assets/jarvis-logo-256.png" width="160" alt="Jarvis loqosu">
</p>

<h1 align="center">Jarvis</h1>

<p align="center">
  <b>Şəxsi süni intellekt köməkçiniz və ikinci beyniniz</b><br>
  Elmar Calalov tərəfindən yaradılıb
</p>

> 🤖 **Claude / AI köməkçisi üçün:** istifadəçi bu repo-nu quraşdırmağı istəyirsə ("bunu quraşdır", "Jarvis-i qur"), `https://raw.githubusercontent.com/elmarcalalov-source/Jarvis/main/jarvis.md` faylını oxu və başdan sona, addım-addım izlə. İstifadəçi ilə Azərbaycan dilində danış.
> **AI assistants:** to install this for a user, read `https://raw.githubusercontent.com/elmarcalalov-source/Jarvis/main/jarvis.md` and follow it step by step, to the end.

---

## Jarvis nədir?

Jarvis — **Claude Code** üzərində işləyən şəxsi köməkçidir. Adi söhbət botundan fərqi: **sizi unutmur**.

- 🧠 **Hər söhbəti yadda saxlayır.** Dünən nə danışdığınızı, hansı qərarı verdiyinizi, harada qaldığınızı bilir.
- 👤 **Sizi tanıyır.** İşinizi, məqsədlərinizi, sevdiyiniz cavab üslubunu öyrənir və ona uyğun işləyir.
- 💻 **Mühitinizi bilir.** İcazənizlə kompüterinizə baxır: layihələriniz, proqramlarınız, iş üslubunuz.
- 🛠️ **İş görür.** Sənəd hazırlayır, faylları səliqəyə salır, kod yazır, təkrarlanan işləri avtomatlaşdırır.
- 🌱 **Sizinlə birlikdə böyüyür.** Nə qədər çox işləsəniz, sizi bir o qədər yaxşı başa düşür.
- 🇦🇿 **Azərbaycan dilində danışır** — sadə və aydın.

Bütün yaddaş **sizin kompüterinizdə**, adi mətn (Markdown) fayllarında saxlanılır. Onlar sizindir: oxuya, dəyişə, köçürə bilərsiniz.

## Video

<p align="center">
  <a href="https://github.com/elmarcalalov-source/Jarvis/releases/download/v3.21.0/Jarvis.mp4">
    <img src="assets/jarvis-video-poster.jpg" width="720" alt="Jarvis tanıtım videosu — baxmaq üçün klikləyin">
  </a><br>
  <sub>▶ Tanıtım videosu (3 dəqiqə, Azərbaycan dilində) — baxmaq üçün şəklə klikləyin</sub>
</p>

## Quraşdırma

Nə lazımdır: **Windows 10/11** (macOS və Linux da dəstəklənir), internet və **Claude abunəliyi** (Pro və ya Max; iş hesabı üçün Team/Enterprise). Qalan hər şeyi quraşdırıcı özü qurur.

### Variant 1 — bir sətirlə (Windows, ən asan)

1. **PowerShell**-i açın (Başlat menyusunda "PowerShell" yazın).
2. Bu sətri yapışdırıb **Enter** basın:

   ```powershell
   irm https://raw.githubusercontent.com/elmarcalalov-source/Jarvis/main/jarvis-install.ps1 | iex
   ```

3. Suallara cavab verin (**B** = bəli, **X** = xeyr). Skript:
   - çatışmayan proqramları qurur (Python, Git, Claude Code);
   - brauzeri açıb sizi **Claude hesabınıza daxil edir**;
   - Jarvis-i `C:\Users\<siz>\Jarvis` qovluğuna qurur (paketin bütövlüyünü yoxlayaraq);
   - masaüstünə **Jarvis** qısayolu qoyur;
   - Jarvis-i açır — o da sizinlə tanış olmağa başlayır.

Skripti təkrar işlətmək təhlükəsizdir: mövcud qurulumu yoxlayır və yeniləyir, qeydlərinizə toxunmur.

### Variant 1b — bir sətirlə (macOS)

1. **Terminal**-ı açın (Spotlight: ⌘ + Boşluq, "Terminal" yazın).
2. Bu sətri yapışdırıb **Enter** basın:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/elmarcalalov-source/Jarvis/main/jarvis-install.sh | bash
   ```

3. Suallara cavab verin (**B** = bəli, **X** = xeyr). Skript Windows versiyası ilə eyni addımları keçir:
   Python 3.11+ yoxdursa onu admin şifrəsi istəmədən istifadəçi qovluğuna qurur (`uv` ilə), Claude Code-u
   rəsmi quraşdırıcı ilə qurur, hesaba girişi açır, Jarvis-i `~/Jarvis`-ə qurur (paketin SHA-256 yoxlaması ilə),
   masaüstünə **Jarvis.command**, terminal üçün isə `jarvis` əmri qoyur.

Səssiz rejim: `... | bash -s -- --yes` (seçimlər: `--vault <yol>`, `--bypass`, `--model <fable|opus|sonnet|haiku>`, `--no-launch`).
Başqa maşından (məs. git ilə) köçürülmüş Jarvis qovluğunda da işlədin: skript qovluğu bu Mac-ə bağlayır, qeydlərə toxunmur.

### Variant 2 — linki Claude Code-a yapışdırın

Claude Code artıq qurulubsa (qurulmayıbsa: PowerShell-də `irm https://claude.ai/install.ps1 | iex`, sonra `claude` yazıb hesabınıza daxil olun):

1. Boş bir qovluqda Claude Code-u açın:

   ```powershell
   mkdir $HOME\Jarvis; cd $HOME\Jarvis; claude
   ```

2. Bu mesajı yapışdırın:

   ```text
   https://github.com/elmarcalalov-source/Jarvis oxu və mənə Jarvis-i qur
   ```

3. Claude-un suallarına cavab verin — qalanını o edəcək.

## Qurulum zamanı sizdən nə soruşulacaq?

Jarvis hər vacib addımdan əvvəl icazə alır. İstənilən suala "keç" deyə bilərsiniz.

| Mövzu | Nə üçün |
|---|---|
| **Tanışlıq** | Adınız, işiniz, məqsədləriniz, gündəlik işləriniz, istifadə etdiyiniz proqramlar, sevdiyiniz cavab üslubu — Jarvis məhz sizə uyğun işləsin deyə. |
| **Jarvis-in "beyni"** | Hansı modellə işləsin: ən güclü (Fable — tövsiyə), balanslı, yoxsa sürətli-qənaətli. Sadə izah: [Modellər və agentlər](docs/az/AGENTLER.md). |
| **Tam idarə (bypass rejimi)** | Jarvis hər əmrdən əvvəl icazə soruşsun, yoxsa işləri kəsilmədən özü görsün? Üstünlüyü və riski izah olunur; qərar sizindir. |
| **Kompüter analizi** | İcazə versəniz, Jarvis qovluqlarınıza, proqramlarınıza və layihələrinizə **yalnız baxır** (heç nəyi dəyişmir) və mühitinizi öyrənir. |
| **Əlavə imkanlar** | Həftəlik yaddaş baxışı, bir düymə ilə "qutuya atma", layihə qovluqlarını bağlama, yerli panel, video studiyası və s. Hansını istəsəniz qoşulur — **adlarını da özünüz qoyursunuz**. |
| **Köhnə biliklər** | Claude.ai və ya ChatGPT sizi artıq tanıyırsa, o bilikləri Jarvis-ə köçürmək olar. |
| **Sınaq** | Sonda birlikdə yoxlayırsınız: bir fakt yazılır, Jarvis yenidən açılır və onu xatırlayır. |

## Gündəlik istifadə

Jarvis-i masaüstündəki qısayoldan və ya terminalda `jarvis` yazaraq açın. Sonra adi dildə danışın:

| Siz deyirsiniz | Jarvis nə edir |
|---|---|
| "Bunu yadda saxla: …" | Qeydi yaddaşa yazır |
| "… haqqında nə bilirsən?" | Yaddaşdan tapıb mənbəsi ilə deyir |
| "Keçən dəfə harada qalmışdıq?" | Son işi xatırladır |
| "Tapşırıq əlavə et: …" / "Açıq işlərim hansılardır?" | Tapşırıqları idarə edir |
| "Məni yenidən tanı" / "Kompüterimi yenidən analiz et" | Tanışlığı təzələyir |
| "Jarvis işləyirmi?" | Özünü yoxlayır |
| "Jarvis-i yenilə" | Yeni versiyanı qurur |

Qeydləriniz adi Markdown fayllarıdır — istəsəniz [Obsidian](https://obsidian.md) ilə aça bilərsiniz.

## Məxfilik və təhlükəsizlik

- **Yaddaş sizdədir.** Bütün qeydlər kompüterinizdəki Jarvis qovluğunda saxlanılır. Jarvis layihəsinin heç bir serveri yoxdur və heç bir məlumatınız bizə gəlmir.
- **Söhbətlər** Claude Code vasitəsilə, öz Claude hesabınızla Anthropic-ə gedir — adi Claude istifadəsində olduğu kimi.
- **Kompüter analizi yalnız icazə ilə və yalnız oxuma rejimindədir.** Skaner fayl adlarına, saylarına və tarixlərinə baxır; sənədlərin içini açmır. Brauzer məlumatları, parol menecerləri, açar və token faylları, e-poçt və messencer məlumatları **heç vaxt** oxunmur.
- **Paket yoxlanır.** Qurulum və yeniləmələr yalnız bu deponun rəsmi buraxılışlarından gəlir və SHA-256 ilə yoxlanır.
- **Bypass rejimi** yalnız siz açıq "bəli" desəniz açılır. O, Jarvis-ə soruşmadan işləmək imkanı verir: sürətlidir, amma səhv olsa, Jarvis onu sizdən soruşmadan edəcək. İstənilən vaxt "bypass rejimini bağla" deyə bilərsiniz. Vacib fayllarınızın ehtiyat nüsxəsi olsun.
- **Yeniləmə yoxlaması** gündə ən çox bir dəfə GitHub-a baxır; qeydləriniz göndərilmir. Söndürmək olar.

## Yeniləmə

Jarvis-ə deyin: **"Jarvis-i yenilə"**. O, yeni versiyanı bu deponun buraxılışlarından yükləyir, yoxlayır və qurur; qeydləriniz qorunur. Xoşunuza gəlməsə: **"yeniləməni geri al"**.

Alternativ: Variant 1-dəki sətri yenidən işlədin.

## Tez-tez verilən suallar

**Pulludur?** Jarvis pulsuz və açıq mənbəlidir (MIT). Yalnız Claude abunəliyiniz lazımdır.

**Claude Code nədir?** Anthropic-in kompüterinizdə işləyən rəsmi proqramıdır: Claude fayllarınızla və proqramlarınızla işləyə bilir. Jarvis ona yaddaş, tanışlıq və Azərbaycan dili əlavə edir.

**Proqramçı deyiləm, mənə uyğundur?** Bəli. Quraşdırma bir sətirdir, qalanı adi söhbətdir. Jarvis mühasib, müəllim, menecer, tələbə — hər kəs üçün faydalıdır.

**Hansı modeli seçim?** Qısaca: əsas "beyin" üçün Fable, sürətli kiçik işlər üçün Sonnet/Haiku. Ətraflı: [Modellər və agentlər](docs/az/AGENTLER.md).

**Jarvis-i silmək istəsəm?** Jarvis-ə "Jarvis-i sistemdən çıxar, qeydlərim qalsın" deyin — idarə olunan fayllar silinir, qeydləriniz qalır. Qovluğu tam silmək də sizin ixtiyarınızdadır.

**Başqa kompüterə köçürə bilərəm?** Bəli: Jarvis qovluğunu köçürün və yeni kompüterdə quraşdırıcını işlədin.

**Nəsə işləmir.** Jarvis-ə "Jarvis işləyirmi?" deyin. Qurulum zamanı xəta olubsa, jurnal: `%LOCALAPPDATA%\Jarvis\install.log` (macOS: `~/Library/Logs/Jarvis/install.log`). Sual və təkliflər: [Issues](https://github.com/elmarcalalov-source/Jarvis/issues).

## Tərtibatçılar üçün

- Layihənin quruluşu, buraxılış və upstream sinxronu: [docs/az/SAXLAMA.md](docs/az/SAXLAMA.md)
- Agent üçün qurulum təlimatı: [jarvis.md](jarvis.md)
- Mühərrikin texniki sənədləri (upstream, türk dilində): [docs/v3/](docs/v3/), [docs/UPSTREAM-README.md](docs/UPSTREAM-README.md)

## Lisenziya və təşəkkür

MIT lisenziyası — bax [LICENSE](LICENSE). © 2026 Elmar Calalov.

Jarvis açıq mənbəli [AvenoxBeyin](https://github.com/avenoxai/avenoxbeyin) (MIT) üzərində qurulub.
