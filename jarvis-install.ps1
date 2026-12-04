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
            $answer = Read-Host (T ($Question + ' (B = b\u0259li, X = xeyr) ' + $hint))
            if ($null -eq $answer) { return $Default }
            $answer = $answer.Trim().ToLowerInvariant()
            if ($answer -eq '') { return $Default }
            if ($answer -in @('b', 'y', 'beli', (T 'b\u0259li'), 'yes', 'h', (T 'h\u0259'))) { return $true }
            if ($answer -in @('x', 'n', 'xeyr', 'no', 'yox')) { return $false }
            Say '  Z\u0259hm\u0259t olmasa B v\u0259 ya X yaz\u0131n.' 'Yellow'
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
            throw (T 'Python qura\u015fd\u0131r\u0131c\u0131s\u0131n\u0131n r\u0259q\u0259msal imzas\u0131 t\u0259sdiql\u0259nm\u0259di; qura\u015fd\u0131rma dayand\u0131r\u0131ld\u0131.')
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
            throw (T 'Jarvis-in sabit burax\u0131l\u0131\u015f\u0131 (release) tap\u0131lmad\u0131. \u0130nternet ba\u011flant\u0131s\u0131n\u0131 yoxlay\u0131b yenid\u0259n c\u0259hd edin.')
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
        Say '  \u015e\u0259xsi s\u00fcni intellekt k\u00f6m\u0259k\u00e7iniz v\u0259 ikinci beyniniz' 'Cyan'
        Say '  Elmar Calalov t\u0259r\u0259find\u0259n yarad\u0131l\u0131b' 'DarkCyan'
        Write-Host ''
        Say 'Salam! Bu qura\u015fd\u0131r\u0131c\u0131 Jarvis-i komp\u00fcteriniz\u0259 add\u0131m-add\u0131m quracaq:'
        Say '  1) laz\u0131mi proqramlar (Python, Git, Claude Code)'
        Say '  2) Claude hesab\u0131n\u0131za giri\u015f'
        Say '  3) Jarvis qovlu\u011fu v\u0259 yadda\u015f sistemi'
        Say '  4) rahatl\u0131q ayarlar\u0131, masa\u00fcst\u00fc q\u0131sayolu'
        Say '  5) Jarvis a\u00e7\u0131l\u0131r v\u0259 sizinl\u0259 tan\u0131\u015f olur'
        Say 'H\u0259r vacib add\u0131mdan \u0259vv\u0259l sizd\u0259n soru\u015fulacaq. \u0130st\u0259nil\u0259n vaxt Ctrl+C il\u0259 dayand\u0131ra bil\u0259rsiniz.'
        Say 'Bu skripti t\u0259krar i\u015fl\u0259tm\u0259k t\u0259hl\u00fck\u0259sizdir: m\u00f6vcud qurulumu yoxlay\u0131r v\u0259 yenil\u0259yir.'
        if (-not (Ask 'Ba\u015flayaq?' $true)) { Say 'Qura\u015fd\u0131rma l\u0259\u011fv edildi. He\u00e7 n\u0259 d\u0259yi\u015fdirilm\u0259di.'; return }

        if (-not [Environment]::Is64BitOperatingSystem) { throw (T 'Claude Code 32-bit Windows-u d\u0259st\u0259kl\u0259mir. 64-bit Windows laz\u0131md\u0131r.') }
        $temp = Join-Path $env:TEMP ('jarvis-setup-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $temp | Out-Null
        Update-SessionPath

        # ---------------------------------------------------------------- 1. prerequisites
        Step '1/5  Laz\u0131mi proqramlar'

        $script:JarvisPy = Find-Python
        if ($script:JarvisPy) {
            Ok 'Python tap\u0131ld\u0131.'
        } else {
            Say '  Python tap\u0131lmad\u0131. Jarvis-in m\u00fch\u0259rriki Python il\u0259 i\u015fl\u0259yir (pulsuz, r\u0259smi m\u0259nb\u0259d\u0259n qurulur).'
            if (-not (Ask '  Python 3.12 qura\u015fd\u0131r\u0131ls\u0131n?' $true)) { throw (T 'Python olmadan Jarvis qurula bilm\u0259z. Qura\u015fd\u0131rma dayand\u0131r\u0131ld\u0131.') }
            $done = Install-WithWinget 'Python.Python.3.12'
            $script:JarvisPy = Find-Python
            if (-not $script:JarvisPy) {
                Say '  winget il\u0259 al\u0131nmad\u0131; python.org-dan r\u0259smi qura\u015fd\u0131r\u0131c\u0131 y\u00fckl\u0259nir...'
                $done = Install-PythonFromWeb $temp
                $script:JarvisPy = Find-Python
            }
            if (-not $script:JarvisPy) {
                throw (T 'Python qura\u015fd\u0131r\u0131ld\u0131, amma bu p\u0259nc\u0259r\u0259d\u0259 g\u00f6r\u00fcnm\u00fcr. PowerShell-i ba\u011flay\u0131b yenid\u0259n a\u00e7\u0131n v\u0259 eyni \u0259mri t\u0259krar i\u015fl\u0259din.')
            }
            Ok 'Python qura\u015fd\u0131r\u0131ld\u0131.'
        }

        if (Test-Command 'git') {
            Ok 'Git tap\u0131ld\u0131.'
        } else {
            Say '  Git tap\u0131lmad\u0131. Claude Code Windows-da Git (Git Bash) il\u0259 daha etibarl\u0131 i\u015fl\u0259yir.'
            if (Ask '  Git qura\u015fd\u0131r\u0131ls\u0131n? (t\u00f6vsiy\u0259 olunur)' $true) {
                $done = Install-WithWinget 'Git.Git'
                if (Test-Command 'git') { Ok 'Git qura\u015fd\u0131r\u0131ld\u0131.' }
                else { Warn 'Git avtomatik qurulmad\u0131. Sonra https://git-scm.com/download/win \u00fcnvan\u0131ndan qura bil\u0259rsiniz.' }
            } else {
                Warn 'Git qurulmad\u0131. Claude Code x\u0259ta vers\u0259, https://git-scm.com/download/win \u00fcnvan\u0131ndan qurun.'
            }
        }

        if (Test-Command 'claude') {
            Ok 'Claude Code tap\u0131ld\u0131.'
        } else {
            Say '  Claude Code tap\u0131lmad\u0131. Jarvis onun \u00fcz\u0259rind\u0259 i\u015fl\u0259yir (Anthropic-in r\u0259smi proqram\u0131).'
            if (-not (Ask '  Claude Code r\u0259smi qura\u015fd\u0131r\u0131c\u0131 il\u0259 qurulsun?' $true)) { throw (T 'Claude Code olmadan Jarvis i\u015fl\u0259mir. Qura\u015fd\u0131rma dayand\u0131r\u0131ld\u0131.') }
            # Official native installer, as documented by Anthropic: irm https://claude.ai/install.ps1 | iex
            $bootstrap = Join-Path $temp 'claude-install.ps1'
            Invoke-WebRequest -Uri 'https://claude.ai/install.ps1' -OutFile $bootstrap -UseBasicParsing
            & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $bootstrap
            Update-SessionPath
            $localBin = Join-Path $env:USERPROFILE '.local\bin'
            if ((Test-Path (Join-Path $localBin 'claude.exe')) -and (($env:Path -split ';') -notcontains $localBin)) { $env:Path = $env:Path + ';' + $localBin }
            if (-not (Test-Command 'claude')) {
                throw (T 'Claude Code quruldu, amma bu p\u0259nc\u0259r\u0259d\u0259 g\u00f6r\u00fcnm\u00fcr. PowerShell-i ba\u011flay\u0131b yenid\u0259n a\u00e7\u0131n v\u0259 eyni \u0259mri t\u0259krar i\u015fl\u0259din.')
            }
            $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
            if ((Test-Path (Join-Path $localBin 'claude.exe')) -and ((([string]$userPath) -split ';') -notcontains $localBin)) {
                [Environment]::SetEnvironmentVariable('Path', (([string]$userPath).TrimEnd(';') + ';' + $localBin).TrimStart(';'), 'User')
                Say ('  claude \u0259mri PATH-a \u0259lav\u0259 edildi: ' + $localBin)
            }
            Ok 'Claude Code qura\u015fd\u0131r\u0131ld\u0131.'
        }

        # ---------------------------------------------------------------- 2. sign in
        Step '2/5  Claude hesab\u0131na giri\u015f'
        $logged = Get-ClaudeLogin
        if ($logged -eq $true) {
            Ok 'Claude hesab\u0131n\u0131za art\u0131q daxil olmusunuz.'
        } else {
            Say '  Jarvis sizin Claude hesab\u0131n\u0131zla i\u015fl\u0259yir. Bunun \u00fc\u00e7\u00fcn Claude abun\u0259liyi laz\u0131md\u0131r:'
            Say '  Pro v\u0259 ya Max (\u015f\u0259xsi), ya da Team/Enterprise (i\u015f hesab\u0131). Hesab\u0131n\u0131z yoxdursa: https://claude.ai'
            Say '  \u0130ndi brauzer a\u00e7\u0131lacaq - hesab\u0131n\u0131za daxil olub icaz\u0259 verin, sonra bu p\u0259nc\u0259r\u0259y\u0259 qay\u0131d\u0131n.'
            if ($Yes) {
                Warn 'Avtomatik rejimd\u0259 giri\u015f add\u0131m\u0131 ke\u00e7ildi. Jarvis-i ilk d\u0259f\u0259 a\u00e7anda Claude Code \u00f6z\u00fc giri\u015f ist\u0259y\u0259c\u0259k.'
            } elseif (Ask '  Giri\u015f ba\u015flas\u0131n?' $true) {
                $attempt = 0
                while ($true) {
                    $attempt = $attempt + 1
                    try { & claude auth login } catch { Say ('  ' + $_.Exception.Message) 'Yellow' }
                    $logged = Get-ClaudeLogin
                    if ($logged -eq $true) { Ok 'Giri\u015f u\u011furla tamamland\u0131.'; break }
                    if ($null -eq $logged) {
                        # This Claude Code version cannot report the state: the user confirms.
                        if (Ask '  Brauzerd\u0259 giri\u015f u\u011furla bitdi?' $true) { Ok 'Giri\u015f t\u0259sdiql\u0259ndi (sizin s\u00f6z\u00fcn\u00fczl\u0259).'; break }
                    }
                    if ($attempt -ge 3 -or -not (Ask '  Giri\u015f h\u0259l\u0259 tamamlanmay\u0131b. Yenid\u0259n c\u0259hd ed\u0259k?' $true)) {
                        Warn 'Giri\u015f tamamlanmad\u0131. Jarvis-i ilk d\u0259f\u0259 a\u00e7anda Claude Code \u00f6z\u00fc giri\u015f ist\u0259y\u0259c\u0259k.'
                        break
                    }
                }
            } else {
                Warn 'Giri\u015f ke\u00e7ildi. Jarvis-i ilk d\u0259f\u0259 a\u00e7anda Claude Code \u00f6z\u00fc giri\u015f ist\u0259y\u0259c\u0259k.'
            }
        }

        # ---------------------------------------------------------------- 3. vault
        Step '3/5  Jarvis qovlu\u011fu v\u0259 yadda\u015f sistemi'
        if (-not $Vault) {
            $Vault = Join-Path $env:USERPROFILE 'Jarvis'
            Say ('  Jarvis bu qovlu\u011fa qurulacaq: ' + $Vault)
            if (-not (Ask '  Bu qovluq uy\u011fundur?' $true)) {
                $custom = Read-Host (T '  Qovlu\u011fun tam yolunu yaz\u0131n')
                if ($custom -and $custom.Trim()) { $Vault = $custom.Trim().Trim('"') }
            }
        }
        if (-not [IO.Path]::IsPathRooted($Vault)) { throw (T 'Qovlu\u011fun tam yolu laz\u0131md\u0131r, m\u0259s\u0259l\u0259n C:\Users\Ad\Jarvis') }
        New-Item -ItemType Directory -Force -Path $Vault | Out-Null
        $Vault = (Resolve-Path -LiteralPath $Vault).Path
        if ($Vault -match '(?i)\\(OneDrive|Dropbox|iCloudDrive|Google Drive)(\\|$)') {
            Warn 'Bu qovluq bulud sinxronu daxilind\u0259dir; sinxron m\u00fcnaqi\u015f\u0259l\u0259ri yarana bil\u0259r. Adi yerli qovluq t\u00f6vsiy\u0259 olunur.'
        }

        Say '  R\u0259smi paket GitHub-dan y\u00fckl\u0259nir v\u0259 yoxlan\u0131r...'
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
            throw (T 'Paketin SHA-256 yoxlamas\u0131 uy\u011fun g\u0259lm\u0259di. T\u0259hl\u00fck\u0259sizlik \u00fc\u00e7\u00fcn qura\u015fd\u0131rma dayand\u0131r\u0131ld\u0131; bir az sonra yenid\u0259n c\u0259hd edin.')
        }
        Ok ('Paket yoxland\u0131: v' + $version)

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
        if ($LASTEXITCODE -ne 0) { throw (T 'Paket arxivi t\u0259hl\u00fck\u0259siz a\u00e7\u0131la bilm\u0259di. Qura\u015fd\u0131rma dayand\u0131r\u0131ld\u0131.') }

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
                        if (-not $coreText.Contains((T 'H\u0259l\u0259 tan\u0131\u015f olmam\u0131\u015f\u0131q'))) { $freshInstall = $false }
                    }
                }
                Say '  M\u00f6vcud qurulum tap\u0131ld\u0131: qeydl\u0259riniz qorunaraq yenil\u0259nir...'
                Invoke-Py 'beyin.py' 'update' '--package' $zip | Out-Null
                $updateCode = $LASTEXITCODE
                if ($updateCode -ne 0 -and (Test-Path -LiteralPath $skill)) {
                    throw (T 'M\u00f6vcud Jarvis qurulumu yenil\u0259n\u0259 bilm\u0259di. Yuxar\u0131dak\u0131 x\u0259ta mesaj\u0131na bax\u0131n; qeydl\u0259riniz\u0259 toxunulmay\u0131b.')
                }
                if (-not (Test-Path -LiteralPath $skill)) {
                    # An older or non-Jarvis installation: the official installer reconciles it and keeps the notes.
                    Invoke-Py $installer '--vault' $Vault | Out-Null
                    if ($LASTEXITCODE -ne 0) { throw (T 'M\u00f6vcud qurulum yenil\u0259n\u0259 bilm\u0259di. Yuxar\u0131dak\u0131 x\u0259ta mesaj\u0131na bax\u0131n; qeydl\u0259riniz\u0259 toxunulmay\u0131b.') }
                }
                Invoke-Py (Join-Path $Vault '.claude\scripts\beyin_v3_jarvis.py') 'seed' '--vault' $Vault | Out-Null
                Ok 'Qurulum yenil\u0259ndi.'
            } else {
                Invoke-Py $installer '--vault' $Vault | Out-Null
                if ($LASTEXITCODE -ne 0) { throw (T 'Jarvis qurula bilm\u0259di. Yuxar\u0131dak\u0131 x\u0259ta mesaj\u0131na bax\u0131n.') }
                Ok 'Jarvis quruldu.'
            }
            Invoke-Py 'beyin.py' 'doctor' | Out-Null
            if ($LASTEXITCODE -eq 0) { Ok 'Sa\u011flaml\u0131q yoxlamas\u0131 ke\u00e7di.' }
            else { Warn 'Sa\u011flaml\u0131q yoxlamas\u0131 x\u0259b\u0259rdarl\u0131q verdi. Jarvis a\u00e7\u0131landa "Jarvis i\u015fl\u0259yirmi?" dey\u0259 soru\u015fun.' }
        } finally { Pop-Location }
        $helper = Join-Path $Vault '.claude\scripts\beyin_v3_jarvis.py'
        if (-not (Test-Path -LiteralPath $skill) -or -not (Test-Path -LiteralPath $helper)) {
            throw (T 'Qurulum natamamd\u0131r: Jarvis fayllar\u0131 tap\u0131lmad\u0131.')
        }

        # ---------------------------------------------------------------- 4. comfort settings
        Step '4/5  Rahatl\u0131q ayarlar\u0131'

        Say '  TAM \u0130DAR\u018f (bypass rejimi):'
        Say '  Claude Code ad\u0259t\u0259n h\u0259r fayl d\u0259yi\u015fikliyi v\u0259 h\u0259r \u0259mrd\u0259n \u0259vv\u0259l icaz\u0259 soru\u015fur.'
        Say '  Bypass rejimind\u0259 soru\u015fmur: Jarvis i\u015fl\u0259ri sizin yeriniz\u0259 ba\u015fdan sona, k\u0259silm\u0259d\u0259n g\u00f6r\u00fcr.'
        Say '  Riski: Jarvis s\u0259hv ets\u0259 (m\u0259s\u0259l\u0259n, yanl\u0131\u015f fayl\u0131 d\u0259yi\u015fs\u0259), sizd\u0259n soru\u015fmadan ed\u0259c\u0259k.'
        Say '  Bu ayar komp\u00fcterd\u0259ki b\u00fct\u00fcn Claude Code sessiyalar\u0131na aiddir; ayar fayl\u0131n\u0131n ehtiyat n\u00fcsx\u0259si \u00e7\u0131xar\u0131l\u0131r.'
        Say '  \u0130st\u0259nil\u0259n vaxt Jarvis-\u0259 "bypass rejimini ba\u011fla" dey\u0259 bil\u0259rsiniz.'
        $enableBypass = [bool]$Bypass
        if (-not $Yes -and -not $Bypass) { $enableBypass = Ask '  Tam idar\u0259 (bypass) rejimi a\u00e7\u0131ls\u0131n?' $false }
        if ($enableBypass) {
            Invoke-Py $helper 'bypass' 'on' | Out-Null
            if ($LASTEXITCODE -eq 0) { Ok 'Bypass rejimi a\u00e7\u0131ld\u0131.' } else { Warn 'Bypass rejimi a\u00e7\u0131la bilm\u0259di; ayarlar d\u0259yi\u015fdirilm\u0259di.' }
        } else {
            Ok 'Bypass rejimi ba\u011fl\u0131 qald\u0131 (Jarvis h\u0259r d\u0259f\u0259 icaz\u0259 soru\u015facaq).'
        }

        Write-Host ''
        Say '  JARV\u0130S-\u0130N "BEYN\u0130" (model):'
        Say '  1) Fable  - \u0259n g\u00fccl\u00fcs\u00fc: \u0259n d\u0259rin d\u00fc\u015f\u00fcn\u0259n; sizi \u00f6yr\u0259nm\u0259k v\u0259 b\u00f6y\u00fck i\u015fl\u0259r \u00fc\u00e7\u00fcn (t\u00f6vsiy\u0259)'
        Say '  2) Opus   - g\u00fccl\u00fc: a\u011f\u0131r g\u00fcnd\u0259lik i\u015fl\u0259r'
        Say '  3) Sonnet - s\u00fcr\u0259tli v\u0259 balansl\u0131: adi g\u00fcnd\u0259lik i\u015fl\u0259r'
        Say '  4) Haiku  - \u0259n c\u0259ld v\u0259 \u0259n q\u0259na\u0259tli: ki\u00e7ik i\u015fl\u0259r'
        Say '  5) D\u0259yi\u015fm\u0259 - Claude Code-un \u00f6z se\u00e7imi qals\u0131n'
        Say '  G\u00fccl\u00fc model daha yax\u015f\u0131 d\u00fc\u015f\u00fcn\u00fcr, amma daha yava\u015fd\u0131r v\u0259 limitinizi daha tez x\u0259rcl\u0259yir.'
        Say '  Hans\u0131 modell\u0259rin a\u00e7\u0131q oldu\u011fu abun\u0259liyinizd\u0259n as\u0131l\u0131d\u0131r; sonra /model il\u0259 d\u0259yi\u015f\u0259 bil\u0259rsiniz.'
        $chosen = $null
        if ($Model) {
            $chosen = $Model.Trim().ToLowerInvariant()
        } elseif (-not $Yes) {
            $pick = Read-Host (T '  Se\u00e7iminiz [1-5, standart: 1]')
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
            if ($LASTEXITCODE -eq 0) { Ok ('Standart model: ' + $chosen) } else { Warn 'Model ayar\u0131 yaz\u0131la bilm\u0259di; Claude Code-da /model il\u0259 se\u00e7in.' }
        } else {
            Ok 'Model ayar\u0131 d\u0259yi\u015fdirilm\u0259di.'
        }

        Write-Host ''
        if (Ask '  Masa\u00fcst\u00fc v\u0259 Ba\u015flat menyusu \u00fc\u00e7\u00fcn Jarvis q\u0131sayolu, terminal \u00fc\u00e7\u00fcn "jarvis" \u0259mri yarad\u0131ls\u0131n?' $true) {
            $launcherJson = Invoke-Py $helper 'launcher' '--vault' $Vault '--desktop'
            if ($LASTEXITCODE -eq 0) {
                Ok 'Q\u0131sayol v\u0259 "jarvis" \u0259mri yarad\u0131ld\u0131.'
                try {
                    $launcher = ($launcherJson -join "`n") | ConvertFrom-Json
                    if ($launcher.status -eq 'exists') { Warn 'Eyni adl\u0131 ba\u015fqa "jarvis" \u0259mri var; ona toxunulmad\u0131.' }
                    if ($launcher.desktop_error) { Warn 'Q\u0131sayol yarad\u0131la bilm\u0259di; "jarvis" \u0259mrind\u0259n istifad\u0259 edin.' }
                } catch { }
            } else {
                Warn 'Q\u0131sayol yarad\u0131la bilm\u0259di. Jarvis-i a\u00e7maq \u00fc\u00e7\u00fcn: Jarvis qovlu\u011funda "claude" yaz\u0131n.'
            }
        }

        # ---------------------------------------------------------------- 5. launch
        Step '5/5  Haz\u0131rd\u0131r!'
        Ok ('Jarvis quruldu: ' + $Vault + ' (v' + $version + ')')
        foreach ($warning in $script:JarvisWarnings) { Write-Host ('  [!] ' + $warning) -ForegroundColor Yellow }
        Say ('  Jurnal: ' + $logFile)
        Write-Host ''
        Say '  \u0130ndi Jarvis a\u00e7\u0131lacaq v\u0259 sizinl\u0259 tan\u0131\u015f olacaq: bir ne\u00e7\u0259 sual, icaz\u0259nizl\u0259 komp\u00fcterin analizi,'
        Say '  \u0259lav\u0259 imkanlar\u0131n se\u00e7imi v\u0259 sonda yadda\u015f s\u0131na\u011f\u0131. \u0130lk a\u00e7\u0131l\u0131\u015fda Claude Code qovlu\u011fa etibar'
        Say '  edib-etm\u0259diyinizi soru\u015facaq - t\u0259sdiql\u0259yin.'
        Say '  Sonralar Jarvis-i a\u00e7maq \u00fc\u00e7\u00fcn: masa\u00fcst\u00fcnd\u0259ki Jarvis q\u0131sayolu v\u0259 ya terminalda "jarvis".'
        if ($NoLaunch) { return }
        if (-not (Ask '  Jarvis indi a\u00e7\u0131ls\u0131n?' $true)) { return }

        $prompt = 'Jarvis indic\u0259 jarvis-install.ps1 il\u0259 quruldu.'
        if ($freshInstall) {
            $prompt = $prompt + ' Bu ilk a\u00e7\u0131l\u0131\u015fd\u0131r: .agents/skills/jarvis-tanis/SKILL.md fayl\u0131n\u0131 oxu v\u0259 oradak\u0131 \u0130lk tan\u0131\u015fl\u0131q - tam ax\u0131n b\u00f6lm\u0259sini ba\u015fdan sona icra et (salamla\u015fma, m\u00fcsahib\u0259, modell\u0259r, icaz\u0259 il\u0259 komp\u00fcter analizi, imkanlar\u0131n se\u00e7imi v\u0259 adland\u0131r\u0131lmas\u0131, ba\u015fqa k\u00f6m\u0259k\u00e7il\u0259rd\u0259n k\u00f6\u00e7\u00fcrm\u0259 t\u0259klifi, g\u00fcnd\u0259lik b\u0259l\u0259d\u00e7i, real yadda\u015f s\u0131na\u011f\u0131, yekun x\u00fclas\u0259). Az\u0259rbaycan dilind\u0259 dan\u0131\u015f, h\u0259r vacib add\u0131mdan \u0259vv\u0259l icaz\u0259 al, yar\u0131da dayanma.'
        } else {
            $prompt = $prompt + ' M\u00f6vcud qurulum yenil\u0259ndi. Az\u0259rbaycan dilind\u0259 q\u0131sa salamla\u015f, beyin.py doctor --human il\u0259 v\u0259ziyy\u0259ti yoxla v\u0259 soru\u015f: tan\u0131\u015fl\u0131\u011f\u0131 (jarvis-tanis) yenid\u0259n ke\u00e7\u0259k, yoxsa adi i\u015f\u0259 davam ed\u0259k?'
        }
        if ($transcript) { try { Stop-Transcript | Out-Null } catch { }; $transcript = $false }
        Set-Location -LiteralPath $Vault
        & claude (T $prompt)
    } catch {
        Write-Host ''
        Write-Host (T ('X\u018fTA: ' + $_.Exception.Message)) -ForegroundColor Red
        Write-Host (T ('Qura\u015fd\u0131rma tamamlanmad\u0131. Jurnal: ' + $logFile)) -ForegroundColor Yellow
        Write-Host (T 'Problemi d\u00fcz\u0259ldib eyni \u0259mri yenid\u0259n i\u015fl\u0259d\u0259 bil\u0259rsiniz - skript qald\u0131\u011f\u0131 yerd\u0259n davam edir.') -ForegroundColor Yellow
        Write-Host (T 'K\u00f6m\u0259k: https://github.com/elmarcalalov-source/Jarvis/issues') -ForegroundColor Yellow
    } finally {
        $env:PYTHONUTF8 = $oldUtf8
        if ($temp -and (Test-Path -LiteralPath $temp)) {
            try { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue } catch { }
        }
        if ($transcript) { try { Stop-Transcript | Out-Null } catch { } }
    }
}

Install-Jarvis -Yes:$Yes -Vault $Vault -Bypass:$Bypass -Model $Model -NoLaunch:$NoLaunch
