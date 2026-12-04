<#
    Jarvis - one-line Windows installer.   Created by Elmar Calalov.   https://github.com/elmarcalalov-source/Jarvis

    Run in PowerShell:
        irm https://raw.githubusercontent.com/elmarcalalov-source/Jarvis/main/jarvis-install.ps1 | iex

    Unattended (switches need the script-block form):
        & ([scriptblock]::Create((irm https://raw.githubusercontent.com/elmarcalalov-source/Jarvis/main/jarvis-install.ps1))) -Yes

    Switches: -Yes (accept the safe defaults, ask nothing)   -Vault <path>   -Bypass (enable bypass mode; never implied by -Yes)
              -Model <fable|opus|sonnet|haiku>   -NoLaunch (do not start Claude Code at the end)

    GENERATED FILE: edit tools/jarvis-install.src.ps1 and run `python3 tools/build_installer.py`.
    The published script is pure ASCII (Azerbaijani letters are \uXXXX escapes decoded by T) so that
    `irm | iex` and Windows PowerShell 5.1 show the text correctly whatever the system code page is.
    Written for the Windows PowerShell 5.1 subset: no ternary, no ??, no &&.
    No `exit` anywhere: under `irm | iex` it would close the user's window.
#>
param(
    [switch]$Yes,
    [string]$Vault,
    [switch]$Bypass,
    [string]$Model,
    [switch]$NoLaunch
)

function Install-Jarvis {
    param([switch]$Yes, [string]$Vault, [switch]$Bypass, [string]$Model, [switch]$NoLaunch)

    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    $Repo = 'elmarcalalov-source/Jarvis'
    $script:JarvisPy = $null
    $script:JarvisWarnings = New-Object System.Collections.ArrayList

    function T([string]$Text) {
        [regex]::Replace($Text, '\\u([0-9a-fA-F]{4})', { param($m) [string][char][Convert]::ToInt32($m.Groups[1].Value, 16) })
    }
    function Say([string]$Text, [string]$Color = 'Gray') { Write-Host (T $Text) -ForegroundColor $Color }
    function Step([string]$Text) { Write-Host ''; Write-Host (T ('== ' + $Text)) -ForegroundColor Cyan }
    function Ok([string]$Text) { Write-Host (T ('  [OK] ' + $Text)) -ForegroundColor Green }
    function Warn([string]$Text) {
        Write-Host (T ('  [!] ' + $Text)) -ForegroundColor Yellow
        [void]$script:JarvisWarnings.Add((T $Text))
    }
    function Ask([string]$Question, [bool]$Default = $true) {
        if ($Yes) { return $Default }
        $hint = '[B/x]'
        if (-not $Default) { $hint = '[b/X]' }
        while ($true) {
            $answer = Read-Host (T ($Question + ' (B = bəli, X = xeyr) ' + $hint))
            if ($null -eq $answer) { return $Default }
            $answer = $answer.Trim().ToLowerInvariant()
            if ($answer -eq '') { return $Default }
            if ($answer -in @('b', 'y', 'beli', (T 'bəli'), 'yes', 'h', (T 'hə'))) { return $true }
            if ($answer -in @('x', 'n', 'xeyr', 'no', 'yox')) { return $false }
            Say '  Zəhmət olmasa B və ya X yazın.' 'Yellow'
        }
    }
    function Update-SessionPath {
        $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
        $user = [Environment]::GetEnvironmentVariable('Path', 'User')
        $extra = Join-Path $env:USERPROFILE '.local\bin'
        $parts = @($machine, $user) | Where-Object { $_ }
        $path = ($parts -join ';')
        if ((Test-Path $extra) -and (($path -split ';') -notcontains $extra)) { $path = $path + ';' + $extra }
        $env:Path = $path
    }
    function Test-Command([string]$Name) { return [bool](Get-Command $Name -ErrorAction SilentlyContinue) }
    function Test-PythonCommand([string[]]$Command) {
        # The Microsoft Store placeholder python.exe prints nothing; only a real 3.11+ interpreter passes.
        $ErrorActionPreference = 'Continue'   # native stderr must not become a terminating error here
        try {
            $exe = $Command[0]
            $pre = @()
            if ($Command.Count -gt 1) { $pre = $Command[1..($Command.Count - 1)] }
            if (-not (Test-Command $exe)) { return $false }
            $out = & $exe @pre -c "import sys; print('%d.%d' % sys.version_info[:2])" 2>$null
            if ($LASTEXITCODE -ne 0 -or -not $out) { return $false }
            $text = ([string]($out | Select-Object -First 1)).Trim()
            if ($text -notmatch '^(\d+)\.(\d+)$') { return $false }
            return (([int]$Matches[1] -eq 3) -and ([int]$Matches[2] -ge 11))
        } catch { return $false }
    }
    function Find-Python {
        foreach ($candidate in @(@('py', '-3'), @('python'), @('python3'))) {
            if (Test-PythonCommand $candidate) { return ,$candidate }
        }
        return $null
    }
    function Invoke-Py {
        $exe = $script:JarvisPy[0]
        $pre = @()
        if ($script:JarvisPy.Count -gt 1) { $pre = $script:JarvisPy[1..($script:JarvisPy.Count - 1)] }
        & $exe @pre @args
    }
    function Install-WithWinget([string]$Id) {
        if (-not (Test-Command 'winget')) { return $false }
        & winget install -e --id $Id --source winget --accept-package-agreements --accept-source-agreements
        Update-SessionPath
        return ($LASTEXITCODE -eq 0)
    }
    function Install-PythonFromWeb([string]$TempDir) {
        $arch = 'amd64'
        if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { $arch = 'arm64' }
        $url = "https://www.python.org/ftp/python/3.12.10/python-3.12.10-$arch.exe"
        $file = Join-Path $TempDir 'python-installer.exe'
        Invoke-WebRequest -Uri $url -OutFile $file -UseBasicParsing
        $signature = Get-AuthenticodeSignature -FilePath $file
        if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'Python Software Foundation') {
            throw (T 'Python quraşdırıcısının rəqəmsal imzası təsdiqlənmədi; quraşdırma dayandırıldı.')
        }
        $process = Start-Process -FilePath $file -ArgumentList '/quiet', 'InstallAllUsers=0', 'PrependPath=1', 'Include_launcher=1' -Wait -PassThru
        Update-SessionPath
        return ($process.ExitCode -eq 0)
    }
    function Get-LatestTag {
        $tag = $null
        try {
            $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers @{ 'User-Agent' = 'jarvis-setup' }
            if (-not $release.draft -and -not $release.prerelease) { $tag = [string]$release.tag_name }
        } catch { $tag = $null }
        if (-not $tag) {
            # API rate limit or network filter: read the tag from the redirect of /releases/latest.
            $request = [Net.WebRequest]::Create("https://github.com/$Repo/releases/latest")
            $request.AllowAutoRedirect = $false
            $request.UserAgent = 'jarvis-setup'
            $response = $request.GetResponse()
            try { $location = [string]$response.Headers['Location'] } finally { $response.Close() }
            if ($location) { $tag = ($location.TrimEnd('/') -split '/')[-1] }
        }
        if (-not $tag -or $tag -notmatch '^v(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$') {
            throw (T 'Jarvis-in sabit buraxılışı (release) tapılmadı. İnternet bağlantısını yoxlayıb yenidən cəhd edin.')
        }
        return $tag
    }
    function Get-ClaudeLogin {
        # $true / $false when Claude Code can tell, $null when this version has no such check.
        $ErrorActionPreference = 'Continue'
        try {
            $raw = & claude auth status 2>$null
            if (-not $raw) { return $null }
            $status = ($raw -join "`n") | ConvertFrom-Json
            if ($null -eq $status.loggedIn) { return $null }
            return [bool]$status.loggedIn
        } catch { return $null }
    }

    $oldUtf8 = $env:PYTHONUTF8
    $logDir = Join-Path $env:LOCALAPPDATA 'Jarvis'
    $logFile = Join-Path $logDir 'install.log'
    $transcript = $false
    $temp = $null
    try {
        try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
        New-Item -ItemType Directory -Force -Path $logDir | Out-Null
        try { Start-Transcript -Path $logFile -Append | Out-Null; $transcript = $true } catch { }
        $env:PYTHONUTF8 = '1'

        Write-Host ''
        Say '  J A R V I S' 'Cyan'
        Say '  Şəxsi süni intellekt köməkçiniz və ikinci beyniniz' 'Cyan'
        Say '  Elmar Calalov tərəfindən yaradılıb' 'DarkCyan'
        Write-Host ''
        Say 'Salam! Bu quraşdırıcı Jarvis-i kompüterinizə addım-addım quracaq:'
        Say '  1) lazımi proqramlar (Python, Git, Claude Code)'
        Say '  2) Claude hesabınıza giriş'
        Say '  3) Jarvis qovluğu və yaddaş sistemi'
        Say '  4) rahatlıq ayarları, masaüstü qısayolu'
        Say '  5) Jarvis açılır və sizinlə tanış olur'
        Say 'Hər vacib addımdan əvvəl sizdən soruşulacaq. İstənilən vaxt Ctrl+C ilə dayandıra bilərsiniz.'
        Say 'Bu skripti təkrar işlətmək təhlükəsizdir: mövcud qurulumu yoxlayır və yeniləyir.'
        if (-not (Ask 'Başlayaq?' $true)) { Say 'Quraşdırma ləğv edildi. Heç nə dəyişdirilmədi.'; return }

        if (-not [Environment]::Is64BitOperatingSystem) { throw (T 'Claude Code 32-bit Windows-u dəstəkləmir. 64-bit Windows lazımdır.') }
        $temp = Join-Path $env:TEMP ('jarvis-setup-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $temp | Out-Null
        Update-SessionPath

        # ---------------------------------------------------------------- 1. prerequisites
        Step '1/5  Lazımi proqramlar'

        $script:JarvisPy = Find-Python
        if ($script:JarvisPy) {
            Ok 'Python tapıldı.'
        } else {
            Say '  Python tapılmadı. Jarvis-in mühərriki Python ilə işləyir (pulsuz, rəsmi mənbədən qurulur).'
            if (-not (Ask '  Python 3.12 quraşdırılsın?' $true)) { throw (T 'Python olmadan Jarvis qurula bilməz. Quraşdırma dayandırıldı.') }
            $done = Install-WithWinget 'Python.Python.3.12'
            $script:JarvisPy = Find-Python
            if (-not $script:JarvisPy) {
                Say '  winget ilə alınmadı; python.org-dan rəsmi quraşdırıcı yüklənir...'
                $done = Install-PythonFromWeb $temp
                $script:JarvisPy = Find-Python
            }
            if (-not $script:JarvisPy) {
                throw (T 'Python quraşdırıldı, amma bu pəncərədə görünmür. PowerShell-i bağlayıb yenidən açın və eyni əmri təkrar işlədin.')
            }
            Ok 'Python quraşdırıldı.'
        }

        if (Test-Command 'git') {
            Ok 'Git tapıldı.'
        } else {
            Say '  Git tapılmadı. Claude Code Windows-da Git (Git Bash) ilə daha etibarlı işləyir.'
            if (Ask '  Git quraşdırılsın? (tövsiyə olunur)' $true) {
                $done = Install-WithWinget 'Git.Git'
                if (Test-Command 'git') { Ok 'Git quraşdırıldı.' }
                else { Warn 'Git avtomatik qurulmadı. Sonra https://git-scm.com/download/win ünvanından qura bilərsiniz.' }
            } else {
                Warn 'Git qurulmadı. Claude Code xəta versə, https://git-scm.com/download/win ünvanından qurun.'
            }
        }

        if (Test-Command 'claude') {
            Ok 'Claude Code tapıldı.'
        } else {
            Say '  Claude Code tapılmadı. Jarvis onun üzərində işləyir (Anthropic-in rəsmi proqramı).'
            if (-not (Ask '  Claude Code rəsmi quraşdırıcı ilə qurulsun?' $true)) { throw (T 'Claude Code olmadan Jarvis işləmir. Quraşdırma dayandırıldı.') }
            # Official native installer, as documented by Anthropic: irm https://claude.ai/install.ps1 | iex
            $bootstrap = Join-Path $temp 'claude-install.ps1'
            Invoke-WebRequest -Uri 'https://claude.ai/install.ps1' -OutFile $bootstrap -UseBasicParsing
            & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $bootstrap
            Update-SessionPath
            $localBin = Join-Path $env:USERPROFILE '.local\bin'
            if ((Test-Path (Join-Path $localBin 'claude.exe')) -and (($env:Path -split ';') -notcontains $localBin)) { $env:Path = $env:Path + ';' + $localBin }
            if (-not (Test-Command 'claude')) {
                throw (T 'Claude Code quruldu, amma bu pəncərədə görünmür. PowerShell-i bağlayıb yenidən açın və eyni əmri təkrar işlədin.')
            }
            $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
            if ((Test-Path (Join-Path $localBin 'claude.exe')) -and ((([string]$userPath) -split ';') -notcontains $localBin)) {
                [Environment]::SetEnvironmentVariable('Path', (([string]$userPath).TrimEnd(';') + ';' + $localBin).TrimStart(';'), 'User')
                Say ('  claude əmri PATH-a əlavə edildi: ' + $localBin)
            }
            Ok 'Claude Code quraşdırıldı.'
        }

        # ---------------------------------------------------------------- 2. sign in
        Step '2/5  Claude hesabına giriş'
        $logged = Get-ClaudeLogin
        if ($logged -eq $true) {
            Ok 'Claude hesabınıza artıq daxil olmusunuz.'
        } else {
            Say '  Jarvis sizin Claude hesabınızla işləyir. Bunun üçün Claude abunəliyi lazımdır:'
            Say '  Pro və ya Max (şəxsi), ya da Team/Enterprise (iş hesabı). Hesabınız yoxdursa: https://claude.ai'
            Say '  İndi brauzer açılacaq - hesabınıza daxil olub icazə verin, sonra bu pəncərəyə qayıdın.'
            if ($Yes) {
                Warn 'Avtomatik rejimdə giriş addımı keçildi. Jarvis-i ilk dəfə açanda Claude Code özü giriş istəyəcək.'
            } elseif (Ask '  Giriş başlasın?' $true) {
                $attempt = 0
                while ($true) {
                    $attempt = $attempt + 1
                    try { & claude auth login } catch { Say ('  ' + $_.Exception.Message) 'Yellow' }
                    $logged = Get-ClaudeLogin
                    if ($logged -eq $true) { Ok 'Giriş uğurla tamamlandı.'; break }
                    if ($null -eq $logged) {
                        # This Claude Code version cannot report the state: the user confirms.
                        if (Ask '  Brauzerdə giriş uğurla bitdi?' $true) { Ok 'Giriş təsdiqləndi (sizin sözünüzlə).'; break }
                    }
                    if ($attempt -ge 3 -or -not (Ask '  Giriş hələ tamamlanmayıb. Yenidən cəhd edək?' $true)) {
                        Warn 'Giriş tamamlanmadı. Jarvis-i ilk dəfə açanda Claude Code özü giriş istəyəcək.'
                        break
                    }
                }
            } else {
                Warn 'Giriş keçildi. Jarvis-i ilk dəfə açanda Claude Code özü giriş istəyəcək.'
            }
        }

        # ---------------------------------------------------------------- 3. vault
        Step '3/5  Jarvis qovluğu və yaddaş sistemi'
        if (-not $Vault) {
            $Vault = Join-Path $env:USERPROFILE 'Jarvis'
            Say ('  Jarvis bu qovluğa qurulacaq: ' + $Vault)
            if (-not (Ask '  Bu qovluq uyğundur?' $true)) {
                $custom = Read-Host (T '  Qovluğun tam yolunu yazın')
                if ($custom -and $custom.Trim()) { $Vault = $custom.Trim().Trim('"') }
            }
        }
        if (-not [IO.Path]::IsPathRooted($Vault)) { throw (T 'Qovluğun tam yolu lazımdır, məsələn C:\Users\Ad\Jarvis') }
        New-Item -ItemType Directory -Force -Path $Vault | Out-Null
        $Vault = (Resolve-Path -LiteralPath $Vault).Path
        if ($Vault -match '(?i)\\(OneDrive|Dropbox|iCloudDrive|Google Drive)(\\|$)') {
            Warn 'Bu qovluq bulud sinxronu daxilindədir; sinxron münaqişələri yarana bilər. Adi yerli qovluq tövsiyə olunur.'
        }

        Say '  Rəsmi paket GitHub-dan yüklənir və yoxlanır...'
        $tag = Get-LatestTag
        $version = $tag.Substring(1)
        $zipName = "beyin-v3-$version.zip"
        $base = "https://github.com/$Repo/releases/download/$tag"
        $zip = Join-Path $temp $zipName
        Invoke-WebRequest -Uri "$base/$zipName" -OutFile $zip -UseBasicParsing
        Invoke-WebRequest -Uri "$base/$zipName.sha256" -OutFile "$zip.sha256" -UseBasicParsing
        $expected = (((Get-Content -LiteralPath "$zip.sha256" -Raw).Trim()) -split '\s+')[0].ToLowerInvariant()
        $actual = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($expected -notmatch '^[a-f0-9]{64}$' -or $expected -ne $actual) {
            throw (T 'Paketin SHA-256 yoxlaması uyğun gəlmədi. Təhlükəsizlik üçün quraşdırma dayandırıldı; bir az sonra yenidən cəhd edin.')
        }
        Ok ('Paket yoxlandı: v' + $version)

        $extractScript = Join-Path $temp 'extract.py'
        $extractCode = @'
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
'@
        [IO.File]::WriteAllText($extractScript, $extractCode, (New-Object Text.UTF8Encoding($false)))
        $package = Join-Path $temp 'pkg'
        $result = Invoke-Py $extractScript $zip $package
        if ($LASTEXITCODE -ne 0) { throw (T 'Paket arxivi təhlükəsiz açıla bilmədi. Quraşdırma dayandırıldı.') }

        $installer = Join-Path $package 'scripts\install_v3.py'
        $skill = Join-Path $Vault '.agents\skills\jarvis-tanis\SKILL.md'
        $freshInstall = $true
        Push-Location -LiteralPath $Vault
        try {
            if (Test-Path -LiteralPath (Join-Path $Vault '.beyin-version')) {
                # "Fresh" means the user has not been introduced yet: no identity note, or still the starter text.
                $freshInstall = $true
                foreach ($folder in @(Get-ChildItem -LiteralPath $Vault -Directory -ErrorAction SilentlyContinue)) {
                    $core = Join-Path $folder.FullName 'Core.md'
                    if (Test-Path -LiteralPath $core) {
                        $coreText = [IO.File]::ReadAllText($core, [Text.Encoding]::UTF8)
                        if (-not $coreText.Contains((T 'Hələ tanış olmamışıq'))) { $freshInstall = $false }
                    }
                }
                Say '  Mövcud qurulum tapıldı: qeydləriniz qorunaraq yenilənir...'
                Invoke-Py 'beyin.py' 'update' '--package' $zip | Out-Null
                $updateCode = $LASTEXITCODE
                if ($updateCode -ne 0 -and (Test-Path -LiteralPath $skill)) {
                    throw (T 'Mövcud Jarvis qurulumu yenilənə bilmədi. Yuxarıdakı xəta mesajına baxın; qeydlərinizə toxunulmayıb.')
                }
                if (-not (Test-Path -LiteralPath $skill)) {
                    # An older or non-Jarvis installation: the official installer reconciles it and keeps the notes.
                    Invoke-Py $installer '--vault' $Vault | Out-Null
                    if ($LASTEXITCODE -ne 0) { throw (T 'Mövcud qurulum yenilənə bilmədi. Yuxarıdakı xəta mesajına baxın; qeydlərinizə toxunulmayıb.') }
                }
                Invoke-Py (Join-Path $Vault '.claude\scripts\beyin_v3_jarvis.py') 'seed' '--vault' $Vault | Out-Null
                Ok 'Qurulum yeniləndi.'
            } else {
                Invoke-Py $installer '--vault' $Vault | Out-Null
                if ($LASTEXITCODE -ne 0) { throw (T 'Jarvis qurula bilmədi. Yuxarıdakı xəta mesajına baxın.') }
                Ok 'Jarvis quruldu.'
            }
            Invoke-Py 'beyin.py' 'doctor' | Out-Null
            if ($LASTEXITCODE -eq 0) { Ok 'Sağlamlıq yoxlaması keçdi.' }
            else { Warn 'Sağlamlıq yoxlaması xəbərdarlıq verdi. Jarvis açılanda "Jarvis işləyirmi?" deyə soruşun.' }
        } finally { Pop-Location }
        $helper = Join-Path $Vault '.claude\scripts\beyin_v3_jarvis.py'
        if (-not (Test-Path -LiteralPath $skill) -or -not (Test-Path -LiteralPath $helper)) {
            throw (T 'Qurulum natamamdır: Jarvis faylları tapılmadı.')
        }

        # ---------------------------------------------------------------- 4. comfort settings
        Step '4/5  Rahatlıq ayarları'

        Say '  TAM İDARƏ (bypass rejimi):'
        Say '  Claude Code adətən hər fayl dəyişikliyi və hər əmrdən əvvəl icazə soruşur.'
        Say '  Bypass rejimində soruşmur: Jarvis işləri sizin yerinizə başdan sona, kəsilmədən görür.'
        Say '  Riski: Jarvis səhv etsə (məsələn, yanlış faylı dəyişsə), sizdən soruşmadan edəcək.'
        Say '  Bu ayar kompüterdəki bütün Claude Code sessiyalarına aiddir; ayar faylının ehtiyat nüsxəsi çıxarılır.'
        Say '  İstənilən vaxt Jarvis-ə "bypass rejimini bağla" deyə bilərsiniz.'
        $enableBypass = [bool]$Bypass
        if (-not $Yes -and -not $Bypass) { $enableBypass = Ask '  Tam idarə (bypass) rejimi açılsın?' $false }
        if ($enableBypass) {
            Invoke-Py $helper 'bypass' 'on' | Out-Null
            if ($LASTEXITCODE -eq 0) { Ok 'Bypass rejimi açıldı.' } else { Warn 'Bypass rejimi açıla bilmədi; ayarlar dəyişdirilmədi.' }
        } else {
            Ok 'Bypass rejimi bağlı qaldı (Jarvis hər dəfə icazə soruşacaq).'
        }

        Write-Host ''
        Say '  JARVİS-İN "BEYNİ" (model):'
        Say '  1) Fable  - ən güclüsü: ən dərin düşünən; sizi öyrənmək və böyük işlər üçün (tövsiyə)'
        Say '  2) Opus   - güclü: ağır gündəlik işlər'
        Say '  3) Sonnet - sürətli və balanslı: adi gündəlik işlər'
        Say '  4) Haiku  - ən cəld və ən qənaətli: kiçik işlər'
        Say '  5) Dəyişmə - Claude Code-un öz seçimi qalsın'
        Say '  Güclü model daha yaxşı düşünür, amma daha yavaşdır və limitinizi daha tez xərcləyir.'
        Say '  Hansı modellərin açıq olduğu abunəliyinizdən asılıdır; sonra /model ilə dəyişə bilərsiniz.'
        $chosen = $null
        if ($Model) {
            $chosen = $Model.Trim().ToLowerInvariant()
        } elseif (-not $Yes) {
            $pick = Read-Host (T '  Seçiminiz [1-5, standart: 1]')
            switch (([string]$pick).Trim()) {
                '' { $chosen = 'fable' }
                '1' { $chosen = 'fable' }
                '2' { $chosen = 'opus' }
                '3' { $chosen = 'sonnet' }
                '4' { $chosen = 'haiku' }
                default { $chosen = $null }
            }
        }
        if ($chosen) {
            Invoke-Py $helper 'model' 'set' $chosen | Out-Null
            if ($LASTEXITCODE -eq 0) { Ok ('Standart model: ' + $chosen) } else { Warn 'Model ayarı yazıla bilmədi; Claude Code-da /model ilə seçin.' }
        } else {
            Ok 'Model ayarı dəyişdirilmədi.'
        }

        Write-Host ''
        if (Ask '  Masaüstü və Başlat menyusu üçün Jarvis qısayolu, terminal üçün "jarvis" əmri yaradılsın?' $true) {
            $launcherJson = Invoke-Py $helper 'launcher' '--vault' $Vault '--desktop'
            if ($LASTEXITCODE -eq 0) {
                Ok 'Qısayol və "jarvis" əmri yaradıldı.'
                try {
                    $launcher = ($launcherJson -join "`n") | ConvertFrom-Json
                    if ($launcher.status -eq 'exists') { Warn 'Eyni adlı başqa "jarvis" əmri var; ona toxunulmadı.' }
                    if ($launcher.desktop_error) { Warn 'Qısayol yaradıla bilmədi; "jarvis" əmrindən istifadə edin.' }
                } catch { }
            } else {
                Warn 'Qısayol yaradıla bilmədi. Jarvis-i açmaq üçün: Jarvis qovluğunda "claude" yazın.'
            }
        }

        # ---------------------------------------------------------------- 5. launch
        Step '5/5  Hazırdır!'
        Ok ('Jarvis quruldu: ' + $Vault + ' (v' + $version + ')')
        foreach ($warning in $script:JarvisWarnings) { Write-Host ('  [!] ' + $warning) -ForegroundColor Yellow }
        Say ('  Jurnal: ' + $logFile)
        Write-Host ''
        Say '  İndi Jarvis açılacaq və sizinlə tanış olacaq: bir neçə sual, icazənizlə kompüterin analizi,'
        Say '  əlavə imkanların seçimi və sonda yaddaş sınağı. İlk açılışda Claude Code qovluğa etibar'
        Say '  edib-etmədiyinizi soruşacaq - təsdiqləyin.'
        Say '  Sonralar Jarvis-i açmaq üçün: masaüstündəki Jarvis qısayolu və ya terminalda "jarvis".'
        if ($NoLaunch) { return }
        if (-not (Ask '  Jarvis indi açılsın?' $true)) { return }

        $prompt = 'Jarvis indicə jarvis-install.ps1 ilə quruldu.'
        if ($freshInstall) {
            $prompt = $prompt + ' Bu ilk açılışdır: .agents/skills/jarvis-tanis/SKILL.md faylını oxu və oradakı İlk tanışlıq - tam axın bölməsini başdan sona icra et (salamlaşma, müsahibə, modellər, icazə ilə kompüter analizi, imkanların seçimi və adlandırılması, başqa köməkçilərdən köçürmə təklifi, gündəlik bələdçi, real yaddaş sınağı, yekun xülasə). Azərbaycan dilində danış, hər vacib addımdan əvvəl icazə al, yarıda dayanma.'
        } else {
            $prompt = $prompt + ' Mövcud qurulum yeniləndi. Azərbaycan dilində qısa salamlaş, beyin.py doctor --human ilə vəziyyəti yoxla və soruş: tanışlığı (jarvis-tanis) yenidən keçək, yoxsa adi işə davam edək?'
        }
        if ($transcript) { try { Stop-Transcript | Out-Null } catch { }; $transcript = $false }
        Set-Location -LiteralPath $Vault
        & claude (T $prompt)
    } catch {
        Write-Host ''
        Write-Host (T ('XƏTA: ' + $_.Exception.Message)) -ForegroundColor Red
        Write-Host (T ('Quraşdırma tamamlanmadı. Jurnal: ' + $logFile)) -ForegroundColor Yellow
        Write-Host (T 'Problemi düzəldib eyni əmri yenidən işlədə bilərsiniz - skript qaldığı yerdən davam edir.') -ForegroundColor Yellow
        Write-Host (T 'Kömək: https://github.com/elmarcalalov-source/Jarvis/issues') -ForegroundColor Yellow
    } finally {
        $env:PYTHONUTF8 = $oldUtf8
        if ($temp -and (Test-Path -LiteralPath $temp)) {
            try { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue } catch { }
        }
        if ($transcript) { try { Stop-Transcript | Out-Null } catch { } }
    }
}

Install-Jarvis -Yes:$Yes -Vault $Vault -Bypass:$Bypass -Model $Model -NoLaunch:$NoLaunch
