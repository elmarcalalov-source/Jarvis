#!/usr/bin/env python3
"""Generate the published, pure-ASCII jarvis-install.ps1 from tools/jarvis-install.src.ps1.

Every non-ASCII character becomes a \\uXXXX escape that the script's T function decodes at
run time, so `irm | iex` and Windows PowerShell 5.1 never depend on the system code page.

    python3 tools/build_installer.py           # rewrite jarvis-install.ps1
    python3 tools/build_installer.py --check   # exit 1 when it is out of date
"""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'tools/jarvis-install.src.ps1'
TARGET = ROOT / 'jarvis-install.ps1'


def render():
    text = SOURCE.read_text(encoding='utf-8').replace('\r\n', '\n')
    out = []
    for char in text:
        if ord(char) < 128:
            out.append(char)
        elif ord(char) <= 0xFFFF:
            out.append('\\u%04x' % ord(char))
        else:
            raise ValueError('Character outside the BMP in installer source: %r' % char)
    return ''.join(out)


def main():
    text = render()
    if '--check' in sys.argv[1:]:
        if not TARGET.is_file() or TARGET.read_text(encoding='ascii') != text:
            print('jarvis-install.ps1 is out of date; run: python3 tools/build_installer.py', file=sys.stderr)
            return 1
        return 0
    TARGET.write_text(text, encoding='ascii', newline='\n')
    print('wrote ' + TARGET.name)
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
