#!/usr/bin/env bash
# Jarvis release paketlərini dist/ qovluğuna yığır (heç nə dərc etmir).
#   tools/build-release.sh              # versiya: jarvis/VERSION
#   tools/build-release.sh 3.21.1
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
version="${1:-$(tr -d ' \r\n' < jarvis/VERSION)}"
[[ "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] || { echo "Yanlış versiya: $version" >&2; exit 2; }
py="${PYTHON:-python3}"

"$py" tools/build_overlay.py --check
mkdir -p dist
zip="dist/beyin-v3-$version.zip"
rm -f "$zip" "$zip.sha256" "dist/jarvis-extras-$version.zip" "dist/jarvis-extras-$version.zip.sha256"
"$py" scripts/build_v3_release.py --output "$zip" --version "$version"

# İstəyə bağlı əlavələr (onboarding-də seçilən bacarıqlar) ayrıca, eyni qayda ilə yoxlanan arxivdə.
"$py" - "$version" <<'PY'
import hashlib, pathlib, sys, zipfile
version = sys.argv[1]
root = pathlib.Path('.').resolve()
output = root / 'dist' / f'jarvis-extras-{version}.zip'
files = sorted(p for p in (root / 'extras').rglob('*') if p.is_file() and '__pycache__' not in p.parts and p.name != '.DS_Store')
with zipfile.ZipFile(output, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
    for path in files:
        info = zipfile.ZipInfo(path.relative_to(root).as_posix(), date_time=(2026, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o644 << 16
        archive.writestr(info, path.read_bytes())
digest = hashlib.sha256(output.read_bytes()).hexdigest()
output.with_name(output.name + '.sha256').write_text(f'{digest}  {output.name}\n', encoding='utf-8')
print(f'{output.name}: {len(files)} files, sha256 {digest}')
PY
( cd dist && sha256sum -c "beyin-v3-$version.zip.sha256" "jarvis-extras-$version.zip.sha256" )
echo "Hazırdır: dist/ (v$version)"
