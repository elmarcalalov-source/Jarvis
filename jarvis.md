# Jarvis — agent üçün qurulum təlimatı

Bu fayl süni intellekt agenti (ilk növbədə Claude Code) üçündür və **özü-özünə yetərlidir**: onu raw ünvandan (`https://raw.githubusercontent.com/elmarcalalov-source/Jarvis/main/jarvis.md`) oxumağınla, klonlanmış depodan oxumağın arasında fərq yoxdur. İstifadəçi aşağıdakılardan hər hansı birini edəndə bu təlimatı **başdan sona** icra et:

> `https://github.com/elmarcalalov-source/Jarvis` oxu və mənə Jarvis-i qur

və ya sadəcə depo linkini yapışdırıb "bunu quraşdır" / "install this" deyəndə. Əlavə izahat gözləmə — link və qurulum istəyi kifayətdir.

İstifadəçi ZIP yükləmək, arxiv açmaq və ya əmr axtarmaq məcburiyyətində deyil — bunları sən edirsən. İstifadəçi yalnız suallara cavab verir və icazə verir.

**Axın (dibinə kimi get, yarıda dayanma):** salamlaşma → mühit yoxlaması → yükləmə və yoxlama → qurulum → ayarlar → tanışlıq müsahibəsi → modellər → kompüter analizi → sistemin imkanları → başqa köməkçilərdən köçürmə → gündəlik bələdçi və real sınaq → yekun xülasə. İstifadəçi bir addımı keçsə, növbətiyə davam et. Yalnız istifadəçi özü dayandırsa və ya təhlükəsizlik yoxlaması (SHA-256, installer xətası) keçməsə dayan — o halda harada və niyə dayandığını de.

Bu depoda `beyin.md` adlı fayl da var: o, mühərrikin orijinal (upstream) sənədidir və başqa depoya işarə edir. **Jarvis qurulumu üçün yalnız bu fayla (`jarvis.md`) əməl et.** Depo klonlanıbsa, depo qovluğunun özünə qurma: hədəf istifadəçinin ayrıca Jarvis qovluğudur (addım 1a).

## Əvvəlcə: sən haradasan?

- **Jarvis artıq `jarvis-install.ps1` ilə qurulub** (vault-da `.beyin-version` və `.agents/skills/jarvis-tanis/SKILL.md` var, istifadəçi tanışlığı davam etdirmək istəyir): 1-5-ci addımları təkrarlama; `jarvis-tanis` bacarığındakı "İlk tanışlıq: tam axın" bölməsini icra et (bu faylın 6-10-cu addımları ilə eynidir).

- **Terminalın və fayl girişin var (Claude Code və bənzəri):** aşağıdakı addımlarla davam et.
- **Terminalın yoxdur (məsələn, claude.ai veb söhbəti və ya mobil tətbiq):** qurulumu özün edə bilməzsən və etmiş kimi davranma. İstifadəçiyə Azərbaycan dilində, qısa izah et:

  > "Jarvis kompüterinizdə işləyən **Claude Code** proqramı ilə qurulur — mən bu söhbətdən kompüterinizə toxuna bilmirəm. İki dəqiqəlik iş var:
  > **Ən asan yol (Windows):** PowerShell-i açın (Başlat menyusunda 'PowerShell' yazın), bu sətri yapışdırıb Enter basın:
  >    `irm https://raw.githubusercontent.com/elmarcalalov-source/Jarvis/main/jarvis-install.ps1 | iex`
  > Skript hər şeyi özü qurur (Python, Git, Claude Code), sizi Claude hesabınıza daxil edir, Jarvis-i qurur və açır.
  >
  > **Əl ilə yol:**
  > 1. PowerShell-də Claude Code-u qurun: `irm https://claude.ai/install.ps1 | iex`
  >    (macOS/Linux terminalında: `curl -fsSL https://claude.ai/install.sh | bash`)
  > 2. Yazın: `mkdir $HOME\Jarvis; cd $HOME\Jarvis; claude` — Claude Code açılacaq; brauzerdə Claude hesabınıza daxil olun.
  > 3. Orada bu mesajı yapışdırın: `https://github.com/elmarcalalov-source/Jarvis oxu və mənə Jarvis-i qur`
  >
  > Claude Code üçün Claude abunəliyi lazımdır: Pro və ya Max (şəxsi), ya da Team/Enterprise (iş hesabı)."

  İstifadəçinin sualları varsa cavabla, amma qurulumu burada simulyasiya etmə.

## Dəyişməz qaydalar

1. **Dil və ton.** İstifadəçi ilə Azərbaycan dilində danış: sadə, isti, qısa. Texniki söz işlədəndə bir cümlə ilə izah et. İstifadəçi başqa dildə yazırsa, onun dilinə keç. İstifadəçi hiss etməlidir ki, bu sistem məhz onun üçün qurulur.
2. **Addım-addım icazə.** Aşağıda "İCAZƏ" yazılan hər addımdan əvvəl nə edəcəyini bir-iki cümlə ilə de və açıq razılıq al (mümkünsə seçimli sual — AskUserQuestion — ilə). "Xeyr" cavabı normaldır: həmin addımı keç, israr etmə.
3. **Yalnız rəsmi paket.** Yalnız `elmarcalalov-source/Jarvis` deposunun ən son sabit GitHub release paketini istifadə et. Source code arxivi, başqa depo və ya üçüncü tərəf paketi olmaz.
4. **Yoxlamadan açma.** SHA-256 uyğun gəlməsə dayan, arxivi açma, problemi bildir.
5. **Qeydlərə toxunma.** İstifadəçinin mövcud fayllarını silmə, köçürmə, adını dəyişmə, `git reset` ilə əzmə.
6. **Gizli məlumat.** Parolları, açarları, tokenləri, şəxsi yolları və qeydlərin xam mətnini söhbətə, terminala və ya xarici servisə tökmə.
7. **Uydurma.** İstifadəçi haqqında demədiyi heç nəyi yazma. Yoxlamadığın şeyə "işləyir" demə: installer-in çıxış kodunu, versiya damğasını və `beyin.py doctor` nəticəsini yoxla. Installer çıxışında `companion` və `skills.conflicts` sahələrini oxu; `needs_attention` görsən, istifadəçidən soruşmadan davam etmə.
8. **Windows əsas platformadır.** Windows-da bütün əmrləri PowerShell ilə işlət, Python üçün `py -3` istifadə et. macOS/Linux-da `python3`. Aşağıda `<python>` həmin tapdığın yorumlayıcıdır.

## 0. Salamlaş və planı izah et

İlk mesajın təxminən belə olsun (öz sözlərinlə, isti tonda):

> "Salam! 👋 Mən sizə **Jarvis**-i quracağam. Jarvis — **Elmar Calalov** tərəfindən yaradılmış şəxsi süni intellekt köməkçisi və 'ikinci beyin'dir. O, Claude Code üzərində işləyir: sizi tanıyır, hər söhbəti yadda saxlayır, layihələrinizi və iş üslubunuzu öyrənir və sizinlə birlikdə böyüyür. Bu, **sizin şəxsi köməkçiniz** olacaq.
>
> Plan belədir:
> 1. Kompüterinizi yoxlayıb Jarvis-i quracağam (2-3 dəqiqə).
> 2. Rahat işləmək üçün bir-iki ayar təklif edəcəyəm.
> 3. Sizinlə tanış olacağam: özünüz, işiniz, məqsədləriniz haqqında danışacaqsınız.
> 4. İcazə versəniz, kompüterinizə baxıb mühitinizi və iş üslubunuzu öyrənəcəyəm (heç nəyi dəyişmədən).
> 5. Jarvis-in əlavə imkanlarını göstərəcəyəm — hansını istəsəniz qoşacağıq, hətta adlarını da özünüz qoyacaqsınız.
> 6. Sonda birlikdə yoxlayacağıq ki, yaddaş həqiqətən işləyir.
>
> Hər vacib addımdan əvvəl sizdən icazə alacağam. Başlayaq?"

Emoji yalnız bu salamlaşmada və istifadəçi özü işlədirsə uyğundur; həddini aşma.

## 1. Mühiti yoxla

### 1a. Qurulum qovluğu (İCAZƏ)

- Cari qovluqda `.beyin-version` varsa — bu, mövcud qurulumdur: hədəf cari qovluqdur, 3b yolu ilə yenilə.
- Cari qovluq boşdursa və ya adı `Jarvis`-dirsə — hədəf cari qovluqdur.
- Əks halda standart hədəfi təklif et: Windows-da `%USERPROFILE%\Jarvis`, macOS/Linux-da `~/Jarvis`. İstifadəçi başqa yer seçə bilər. Dolu layihə qovluğuna, OneDrive/iCloud/Dropbox daxilinə qurmağı tövsiyə etmə (sinxron münaqişələri); istifadəçi israr edərsə, riski de və onun seçiminə əməl et.

Hədəfi mütləq yol kimi müəyyən et və istifadəçiyə göstər: "Jarvis bu qovluğa qurulacaq: `…`. Razısınız?" Bu qovluq aşağıda `<vault>` adlanır.

```powershell
# Windows (PowerShell)
$vault = Join-Path $env:USERPROFILE 'Jarvis'
New-Item -ItemType Directory -Force -Path $vault | Out-Null
```

```sh
# macOS / Linux
vault="$HOME/Jarvis"; mkdir -p "$vault"
```

### 1b. Python

Python 3.11 və ya daha yenisi lazımdır. Həqiqətən işlədib yoxla:

```powershell
py -3 --version      # Windows; olmasa: python --version
```

```sh
python3 --version    # macOS / Linux
```

Uyğun Python yoxdursa (İCAZƏ): izah et ki, Jarvis-in mühərriki Python ilə işləyir və onu rəsmi mənbədən quracaqsan. Razılıqla:

```powershell
winget install -e --id Python.Python.3.12 --source winget
```

macOS-da `brew install python@3.12` və ya python.org; Linux-da distributivin paket meneceri. Təsadüfi yükləmə saytlarından istifadə etmə. Qurandan sonra yeni terminalda versiyanı yenidən yoxla. Windows-da `py` tapılmırsa, PowerShell-i bağlayıb açmaq lazım ola bilər.

Git, pip, Node, API açarı və ya daim işləyən server lazım deyil.

### 1c. Claude hesabı

Sən Claude Code-da işləyirsənsə, istifadəçi artıq hesabına daxil olub — heç nə etmə. Yalnız xatırlat ki, Jarvis onun Claude abunəliyi (Pro/Max, Team/Enterprise) ilə işləyir. Vəziyyəti yoxlamaq lazım olsa: `claude auth status`; giriş: `claude auth login` (brauzer açılır, istifadəçi özü daxil olur — parolu söhbətdə istəmə).

## 2. Rəsmi paketi yüklə və yoxla (İCAZƏ)

İzah et: "İndi Jarvis-in rəsmi paketini GitHub-dan yükləyib bütövlüyünü yoxlayacağam."

Son sabit release-in etiketini öyrən. Birinci yol — GitHub API:

`https://api.github.com/repos/elmarcalalov-source/Jarvis/releases/latest`

Cavabdakı `tag_name` sahəsini götür; `draft` və `prerelease` false olmalıdır. API 403 və ya 429 qaytararsa, versiyanı təxmin etmə; ikinci yol kimi bu ünvanın yönləndirməsini oxu (son yol hissəsi etiketdir):

`https://github.com/elmarcalalov-source/Jarvis/releases/latest`

Etiket sabit `vX.Y.Z` formasında olmalıdır. Lazım olan fayllar (adları real etiketdən düzəlt, `X.Y.Z`-ni hərfi mənada götürmə):

- `beyin-v3-X.Y.Z.zip`
- `beyin-v3-X.Y.Z.zip.sha256`

Ünvan qəlibi: `https://github.com/elmarcalalov-source/Jarvis/releases/download/vX.Y.Z/<fayl>`

Hər ikisini HTTPS ilə əməliyyat sisteminin müvəqqəti qovluğuna yüklə və SHA-256-nı müqayisə et.

```powershell
# Windows (PowerShell 5.1 və 7 ilə işləyir)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$repo = 'elmarcalalov-source/Jarvis'
$rel  = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" -Headers @{ 'User-Agent' = 'jarvis-setup' }
if ($rel.draft -or $rel.prerelease -or $rel.tag_name -notmatch '^v\d+\.\d+\.\d+$') { throw 'Sabit release tapılmadı' }
$ver  = $rel.tag_name.Substring(1)
$zip  = "beyin-v3-$ver.zip"
$base = "https://github.com/$repo/releases/download/$($rel.tag_name)"
$tmp  = Join-Path $env:TEMP ('jarvis-setup-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
Invoke-WebRequest -Uri "$base/$zip"        -OutFile (Join-Path $tmp $zip)            -UseBasicParsing
Invoke-WebRequest -Uri "$base/$zip.sha256" -OutFile (Join-Path $tmp "$zip.sha256")   -UseBasicParsing
$expected = ((Get-Content (Join-Path $tmp "$zip.sha256") -Raw).Trim() -split '\s+')[0].ToLower()
$actual   = (Get-FileHash (Join-Path $tmp $zip) -Algorithm SHA256).Hash.ToLower()
if ($expected -ne $actual) { throw 'SHA-256 uyğun gəlmir - paket açılmayacaq' }
"OK $ver $tmp"
```

```sh
# macOS / Linux
set -eu
repo=elmarcalalov-source/Jarvis
tag=$(curl -fsSL -H 'User-Agent: jarvis-setup' "https://api.github.com/repos/$repo/releases/latest" | python3 -c 'import json,sys; r=json.load(sys.stdin); assert not r["draft"] and not r["prerelease"]; print(r["tag_name"])')
ver=${tag#v}; zip="beyin-v3-$ver.zip"
tmp=$(mktemp -d)
curl -fsSL -o "$tmp/$zip" "https://github.com/$repo/releases/download/$tag/$zip"
curl -fsSL -o "$tmp/$zip.sha256" "https://github.com/$repo/releases/download/$tag/$zip.sha256"
expected=$(cut -d' ' -f1 "$tmp/$zip.sha256")
actual=$( (sha256sum "$tmp/$zip" 2>/dev/null || shasum -a 256 "$tmp/$zip") | cut -d' ' -f1)
[ "$expected" = "$actual" ] || { echo 'SHA-256 uyğun gəlmir'; exit 1; }
echo "OK $ver $tmp"
```

PowerShell dəyişənləri əmrlər arasında itə bilər: `$tmp`, `$ver` və `$vault` dəyərlərini yadda saxla və sonrakı əmrlərdə mütləq yolları açıq yaz.

ZIP-i müvəqqəti qovluğa açarkən hər üzvün hədəfinin həmin qovluğun içində qaldığını yoxla; mütləq yol, `..` ilə qaçış və ya simvolik keçid olan arxivi rədd et. Bunun üçün aşağıdakı mətni müvəqqəti qovluqda `extract.py` faylına yaz və işlət (`<python> extract.py <zip> <tmp>/pkg`):

```python
import pathlib, stat, sys, zipfile
source, target = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]).resolve()
with zipfile.ZipFile(source) as archive:
    for item in archive.infolist():
        name = item.filename
        if name.startswith(('/', '\\')) or ':' in name or '..' in pathlib.PurePosixPath(name.replace('\\', '/')).parts:
            sys.exit('Təhlükəli yol: ' + name)
        if stat.S_ISLNK(item.external_attr >> 16):
            sys.exit('Simvolik keçid: ' + name)
        if not (target / name).resolve().is_relative_to(target):
            sys.exit('Qovluqdan kənar: ' + name)
    archive.extractall(target)
for required in ('manifest.json', 'scripts/install_v3.py'):
    if not (target / required).is_file():
        sys.exit('Paket natamamdır: ' + required)
print('OK')
```

## 3. Qur və ya yenilə (İCAZƏ)

Əvvəlcə `<vault>` kökündə `.beyin-version` faylına bax.

### 3a. `.beyin-version` yoxdursa: rəsmi installer

```powershell
py -3 "<tmp>\pkg\scripts\install_v3.py" --vault "<vault>"
```

```sh
python3 "<tmp>/pkg/scripts/install_v3.py" --vault "<vault>"
```

Çıxış kodu 0 və JSON-da `"status": "installed"` olmalıdır. Qovluqda köhnə V1/V2 "beyin" qurulumu varsa, əvvəlcə eyni əmri sonuna `--plan` əlavə edərək işlət (heç nəyi dəyişmir, nə yazılacağını göstərir). `Customized legacy runner requires review <yol>` xətası çıxarsa, həmin faylı silmə: məzmununu qısaca izah et, istifadəçinin açıq razılığını al və yalnız o fayl üçün `--accept-customized-legacy <vault-nisbi-yol>` işlət.

### 3b. `.beyin-version` `3.` ilə başlayırsa: qurulu updater

`<vault>` kökündə, yüklədiyin və yoxladığın ZIP ilə:

```text
<python> beyin.py update --check --package <zip>
<python> beyin.py update --package <zip>
```

`updated` — versiya dəyişdi; `noop` — artıq yenidir; hər ikisi uğurdur. Yeniləmədən sonra bir dəfə bunu da işlət (Azərbaycan dili əlavələri yoxdursa yaradır, varsa toxunmur):

```text
<python> .claude/scripts/beyin_v3_jarvis.py seed
```
 Lazım olsa `<python> beyin.py rollback` ilə tam geri qaytarılır. Şəbəkə xətası (məsələn `http_403`) "yenidir" demək deyil.

**AvenoxBeyin-dən Jarvis-ə keçid:** vault başqa paylamadan (orijinal AvenoxBeyin) qurulubsa və `update` `noop` qaytarırsa, amma `.agents/skills/jarvis-tanis/SKILL.md` yoxdursa, 3a-dakı installer əmrini eyni `<vault>` üzərində işlət: qeydlər və mövcud kimlik (Core.md) qorunur, yalnız idarə olunan fayllar və yeniləmə kanalı Jarvis-ə keçir.

### Hər iki yol üçün

- `Reinstall conflict: managed file changed <yol>` xətası: idarə olunan fayl əl ilə dəyişdirilib. İstifadəçinin faylını əzmə; hansı fayl olduğunu və niyə avtomatik davam edə bilmədiyini qısaca bildir.
- Yarımçıq qalmış əməliyyatda əvvəlcə `<python> beyin.py recover` işlət. Öz `curl`, kopyalama və ya `git pull` zəncirinlə qurulu vault-u yeniləmə.
- Vəziyyət (state) faylları vault-dan kənarda, sistemin yerli proqram məlumatı qovluğunda saxlanır (Windows-da `%LOCALAPPDATA%\beyin-v3`). Onu OneDrive/iCloud/Dropbox-a və ya vault-un içinə köçürmə.

## 4. Qurulumu yoxla

`<vault>` kökündə:

```text
<python> beyin.py doctor --human
<python> beyin.py preferences --human
```

Bu faylların mövcudluğunu yoxla:

- `.beyin-version`
- `.agents/skills/beyin/SKILL.md`, `.agents/skills/beyin-doktor/SKILL.md`, `.agents/skills/beyin-guncelle/SKILL.md`, `.agents/skills/beyin-kontrol/SKILL.md`, `.agents/skills/veri-cek/SKILL.md`
- `.agents/skills/jarvis-tanis/SKILL.md` (Jarvis tanışlıq bacarığı)
- `.agents/skills-local/beyin.md` (Azərbaycan dili əlavəsi)
- `.claude/scripts/beyin_v3_jarvis.py`

Sonra müvəqqəti ZIP və açılmış qovluğu sil; istifadəçinin fayllarına toxunma. Qurulum `<vault>` kökündə `AGENTS.md` faylına `<!-- beyin-v3:start -->` işarəli idarə olunan bölmə əlavə edir (mövcud məzmun qorunur) və `CLAUDE.md` yoxdursa onu yaradır. İstifadəçiyə nəyin əlavə olunduğunu qısaca de.

Doctor və ya installer-in çıxışındakı texniki mesajlar ingilis və ya türk dilində ola bilər (mühərrikdən gəlir) — istifadəçiyə onları Azərbaycan dilində, sadə şəkildə izah et.

## 5. Rahat işləmə ayarları

### 5a. `jarvis` əmri və masaüstü qısayolu (İCAZƏ)

Təklif et: "İstəsəniz, masaüstünə köməkçinizin qısayolunu və terminal üçün `jarvis` əmrini yaradım — bir kliklə açılsın."

```powershell
py -3 "<vault>\.claude\scripts\beyin_v3_jarvis.py" launcher --vault "<vault>" --desktop
```

```sh
python3 "<vault>/.claude/scripts/beyin_v3_jarvis.py" launcher --vault "<vault>" --desktop
```

Nəticədə: Windows-da `jarvis` əmri (`jarvis.cmd`) və masaüstündə Jarvis loqolu `Jarvis.lnk` qısayolu; macOS/Linux-da `~/.local/bin/jarvis`. Çıxışda `"on_path": false` görsən, istifadəçiyə de ki, əmr yeni terminalda işləməyə bilər və qısayoldan istifadə etsin. `"status": "exists"` — eyni adlı başqa əmr var: onu əzmə, istifadəçidən soruş (`--force` yalnız açıq razılıqla).

### 5b. Tam idarə: "bypass permissions" rejimi (İCAZƏ — yalnız açıq "bəli" ilə)

Sadə dillə izah et:

> "Claude Code adətən hər fayl dəyişikliyi və hər əmrdən əvvəl sizdən icazə soruşur. **Bypass** rejimində soruşmur — işlər xeyli sürətli gedir.
>
> **Üstünlüyü:** kəsilmədən, sürətli iş; uzun tapşırıqlar özü bitir.
> **Riski:** köməkçi səhv edərsə (məsələn, yanlış faylı silər və ya dəyişər), sizdən soruşmadan edəcək. İnternetdən oxuduğu zərərli mətn də onu yanlış istiqamətləndirə bilər.
>
> Jarvis-dən **tam güc** almaq — yəni kompüterdə işləri sizin yerinizə başdan sona görməsi — üçün bu rejim lazımdır. Ehtiyatlı başlamaq istəyirsinizsə, söndürülmüş saxlayın; istənilən vaxt 'bypass rejimini aç' və ya 'bağla' deyə bilərsiniz. Hər iki halda vacib fayllarınızın ehtiyat nüsxəsi olsun."

Variantlar:

1. **Xeyr, hər dəfə soruşsun** (standart, ən təhlükəsiz) — heç nə etmə.
2. **Yalnız Jarvis üçün** — `jarvis` əmri və qısayol Claude Code-u `--dangerously-skip-permissions` ilə açır; digər qovluqlarda Claude Code əvvəlki kimi soruşur. 5a əmrinə `--bypass` əlavə et.
3. **Bütün Claude Code üçün** — istifadəçinin Claude Code ayarlarına (`~/.claude/settings.json`, Windows-da `%USERPROFILE%\.claude\settings.json`) `"permissions": {"defaultMode": "bypassPermissions"}` və `"skipDangerousModePermissionPrompt": true` yazılır. Bu, kompüterdəki **bütün** Claude Code sessiyalarına təsir edir. Əmr əvvəlcə faylın ehtiyat nüsxəsini çıxarır:

```text
<python> "<vault>/.claude/scripts/beyin_v3_jarvis.py" bypass on
```

Söndürmək: `bypass off`; vəziyyət: `bypass status`. Ayar faylını əl ilə redaktə etmə; əmr mövcud ayarları qoruyur. İş kompüterində təşkilat siyasəti bu rejimi qadağan edə bilər — o halda işləməyəcək və bu normaldır. İstifadəçi açıq "bəli" deməyibsə, 2 və 3-ü heç vaxt tətbiq etmə.

## 6. Tanışlıq (müsahibə) və modellər

`<vault>/.agents/skills/beyin/SKILL.md` və `<vault>/.agents/skills/jarvis-tanis/SKILL.md` fayllarını oxu və `jarvis-tanis` bacarığının **A) Müsahibə** hissəsini icra et. Qısaca:

- Köməkçinin adı **Jarvis**-dir; onu dəyişməyi təklif etmə.
- Bir-bir və ya kiçik qruplarla soruş: ad və müraciət forması, iş və rol, məqsədlər (karyera, öyrənmə), gündəlik işlər, istifadə etdiyi proqramlar, dillər, cavab üslubu, layihələr, avtomatlaşdırmaq istədiyi işlər, sərhədlər. Hər suala "keç" demək olar.
- **Modellər və agentlər:** bacarıqdakı qısa izahı göstər (Fable / Opus / Sonnet / Haiku və köməkçi agentlər; ətraflı: `https://github.com/elmarcalalov-source/Jarvis/blob/main/docs/az/AGENTLER.md`). Jarvis-in əsas "beyni" kimi **Fable**-ı tövsiyə et (ən dərin düşünən; sizi öyrənmək və böyük layihələr üçün ən yaxşısı), sürətli köməkçi işlər üçün Sonnet/Haiku. Seçimi soruş, Core.md-yə yaz və razılıqla (İCAZƏ) Claude Code-un standart modeli et:

```text
<python> "<vault>/.claude/scripts/beyin_v3_jarvis.py" model set fable
```

  Model istifadəçinin abunəliyində yoxdursa (`/model` siyahısına baxmasını xahiş et), mövcud olan ən güclüsünü təklif et.
- Cavabları yalnız rəsmi əmrlərlə yaz: Core.md və Kurallar.md üçün `note-read` → `note-edit`, yeni qeydlər üçün `note-create`. Bütün `beyin.py` əmrlərini `<vault>` kökündə işlət. Heç nəyi uydurma.

Companion qovluğunu yalnız rəsmi installer yaradır. 3b yolunda (köhnə qurulumun yenilənməsi) və ya installer `companion: needs_attention` qaytaranda yeni kimlik qovluğu açma: vault-da mövcud `Core.md`/`Soul.md` axtar, bir neçə namizəd varsa hansının istifadə olunacağını soruş. Mövcud kimliyi (ad, ton, keçmiş) şablonla əzmə.

## 7. Kompüter analizi (İCAZƏ — yalnız oxuma)

`jarvis-tanis` bacarığının **B) Kompüter analizi** hissəsini icra et. Məqsəd: qurulumu bitirən şəxsin əlində **ona uyğunlaşdırılmış, tam sistem** olsun. Əsas qaydalar:

- Əvvəlcə nəyə baxacağını sadə dillə de və açıq razılıq al. Variantlar: hərtərəfli bax (tövsiyə) / yalnız əsas qovluqlara / yalnız seçdiyim qovluqlara / keç.
- Skaner yalnız adları, sayları və tarixləri oxuyur, faylların içini açmır. Hərtərəfli analiz üçün `--home`:

```text
<python> "<vault>/.claude/scripts/beyin_v3_jarvis.py" scan --home
```

- Sonra, ayrıca icazə ilə dərinləşdir: ən aktiv layihələrin README və konfiqurasiya faylları, istifadəçinin öz yazdığı bir neçə fayl (iş və yazı üslubu üçün).
- Brauzer profilləri, parol menecerləri, `.ssh`, açar/token faylları, e-poçt və messencer məlumatları **heç vaxt** oxunmur. Şəxsi sənədlərin içinə baxmaq üçün konkret fayl üzrə ayrıca icazə al.
- Nəticəni əvvəlcə istifadəçiyə sadə xülasə kimi göstər, təsdiqdən sonra mənbəli qeydlərə yaz: `knowledge/komputer-muhiti.md`, `knowledge/layiheler-xeritesi.md`, `knowledge/is-uslubu.md`.
- Heç nə kompüterdən kənara getmir.

## 8. Sistemin imkanları: izah et, ad verdir, qoş (İCAZƏ)

`jarvis-tanis` bacarığının **C) Sistemin imkanları** hissəsini icra et:

- Əlavə imkanları (həftəlik yaddaş baxışı, bir düymə ilə "qutuya atma", layihə qovluqlarını bağlama, yerli panel, limit sayğacı, video studiyası və s.) **nə etdiyinə görə**, hər birini iki qısa cümlə ilə izah et: nədir, kimə lazımdır. Daxili texniki adları istifadəçiyə göstərmə.
- Tanışlıqdan və analizdən bildiklərinə görə şəxsi tövsiyə ver, sonra çoxseçimli sualla soruş: hansıları qoşaq?
- Seçilən hər imkana istifadəçi ad verir (sən təklif edirsən, o qəbul edir və ya dəyişir). Adları Core.md-nin "Adlar" bölməsinə yaz; bundan sonra o adlarla danış.
- Hər birini ayrıca razılıqla qoş və nəticəni yoxla. Əlavələr paketi (`jarvis-extras-X.Y.Z.zip`) eyni release-dən, eyni SHA-256 yoxlaması ilə yüklənir.

## 9. Başqa köməkçilərin bildiklərini gətir (İCAZƏ)

Soruş: "Əvvəllər Claude.ai və ya ChatGPT ilə çox danışmısınızsa, onlar sizi artıq tanıyır. İstəyirsiniz, o bilikləri bura köçürək?"

Razıdırsa, `<vault>/.agents/skills/veri-cek/SKILL.md` faylını oxu və ona əməl et. İstifadəçiyə sadə izah:

> "Bu belə işləyir: mən sizə hazır bir sual mətni verirəm. Siz **claude.ai** saytında (və ya ChatGPT-də) yeni söhbət açıb onu yapışdırırsınız — məsələn, Claude-dan sizin haqqınızda bildiyi hər şeyi xülasə etməsini xahiş edirik. Cavabı kopyalayıb bura gətirirsiniz, mən də onu yaddaşa yazıram. Hesabınıza mən girmirəm, hər şey sizin əlinizlə keçir."

Gələn məlumat həmin tətbiqin bəyanıdır, təsdiqlənmiş fakt deyil: yazmazdan əvvəl istifadəçidən təsdiq al. İstifadəçi istəmirsə, keç; sonra istənilən vaxt "verilərimi çək" deyə bilər.

## 10. Gündəlik istifadə bələdçisi, real sınaq və yekun

### Qısa bələdçi (istifadəçiyə göstər)

> **Jarvis ilə gündəlik iş:**
> - **Açmaq:** masaüstündəki Jarvis qısayolu və ya terminalda `jarvis`. Jarvis həmişə öz qovluğunda açılmalıdır — yaddaşı oradadır.
> - **Yadda saxlatmaq:** "bunu yadda saxla: …" və ya "bunu qeyd et".
> - **Xatırlatmaq:** "… haqqında nə bilirsən?", "keçən dəfə harada qalmışdıq?", "bu gün nə etdik?"
> - **Tapşırıq:** "tapşırıq əlavə et: …", "açıq işlərim hansılardır?"
> - **Yenidən tanışlıq:** "məni yenidən tanı", "kompüterimi yenidən analiz et".
> - **Sağlamlıq:** "Jarvis işləyirmi?" · **Yeniləmə:** "Jarvis-i yenilə".
> - **Qoşduğunuz imkanlar:** onlara verdiyiniz adlarla çağırın (istifadəçinin seçdiyi adları və hər birinin necə işlədildiyini bura yaz).
> - **Güc seçimi:** `/model` ilə modeli dəyişin; "qənaətli işlə" və ya "maksimum keyfiyyət" deyin.
> - Qeydləriniz adi Markdown fayllarıdır — istəsəniz Obsidian ilə aça bilərsiniz.

### Real sınaq

1. İstifadəçidən kiçik, zərərsiz bir fakt istə (məsələn, sevimli çayı) və ya tanışlıqdan bir fakt seç. `note-create` ilə `knowledge/` altına yaz.
2. `<python> beyin.py sync` işlət, sonra **ayrı əmrlə** `<python> beyin.py context "<mövzu>"` ilə geri oxu və qayıdan `source` yolunu istifadəçiyə de. Faylı birbaşa açıb oxumaq geri oxuma sayılmır.
3. İstifadəçidən xahiş et: "İndi bu pəncərəni bağlayın, Jarvis-i qısayoldan (və ya `jarvis` əmri ilə) yenidən açın və soruşun: 'Sevimli çayım hansıdır?'" İlk açılışda Claude Code qovluğa etibar (trust) sualı verəcək — bu normaldır, istifadəçi özü təsdiqləyir; etibar hash-i uydurma, təsdiqi atlama.
4. Bu yeni sessiya sınağı aparılmadan "sessiyalararası yaddaş təsdiqləndi" demə.

### Yekun xülasə (Azərbaycan dilində, qısa)

Son mesajında yekunlaşdır: nə quruldu (versiya, qovluq), hansı ayarlar seçildi (qısayol, bypass, standart model), tanışlıqdan nələr yaddaşa yazıldı (fayl yolları ilə), kompüter analizi aparıldımı, hansı imkanlar hansı adla qoşuldu, hansı addımlar keçildi (sonradan necə etmək olar) və növbəti addım (yeni sessiya sınağı). Uğursuz və ya yoxlanmamış addımı uğurlu kimi göstərmə.

## Əlavə qeydlər

- Standart istehlak profili Normal-dır. İstifadəçi "ekonomik rejimə keç" və ya "avtomatik yoxlamaları söndür" deyə bilər. Yerli yoxlamalar model çağırmır.
- **Jev** (əlavə axtarış məsləhətçisi) qurulumun hissəsi deyil və standart olaraq söndürülüb. İstifadəçi açıq istəmədikcə açma, API açarı istəmə, mövzunu gündəmə gətirmə.
- Yeni versiyalar haqqında yoxlama gündə ən çox bir dəfə GitHub-da aparılır; qeydlər heç yerə göndərilmir. Söndürmək: `<python> beyin.py preferences --update-notifications off`.

## Əl ilə qurulum (son çarə)

Agentin şəbəkə və ya fayl icazəsi həqiqətən çatmırsa, istifadəçini bu səhifəyə yönləndir:

`https://github.com/elmarcalalov-source/Jarvis/releases/latest`

Oradan `beyin-v3-X.Y.Z.zip` və `.sha256` fayllarını yükləyib, SHA-256-nı yoxlayıb, arxivi açıb 3a-dakı installer əmrini işlətmək olar. Sonra `<vault>` kökündə `<python> beyin.py doctor --human` ilə yoxla.
