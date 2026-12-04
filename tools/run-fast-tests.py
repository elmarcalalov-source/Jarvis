#!/usr/bin/env python3
"""Fast test subset for Jarvis changes: the Jarvis tests plus the upstream modules that cover
what Jarvis touches (installer, package, updater, release channel, skills, companion).

    python3 tools/run-fast-tests.py          # about a minute
    python3 scripts/run_v3_tests.py          # the full upstream suite, about ten minutes
"""
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
MODULES = (
    'v3_jarvis_test.py', 'v3_releases_test.py', 'v3_update_test.py', 'v3_update_after_steps_test.py', 'v3_public_entry_test.py',
    'v3_skills_test.py', 'v3_install_symlink_test.py', 'v3_companion_rules_test.py', 'v3_instruction_block_test.py',
    'v3_kontrol_skill_test.py', 'v3_veri_cek_skill_test.py', 'v3_skill_descriptions_test.py',
)


def run(name):
    started = time.monotonic()
    result = subprocess.run([sys.executable, '-m', 'unittest', 'discover', '-s', 'tests', '-p', name], cwd=ROOT,
                            env={**os.environ, 'PYTHONDONTWRITEBYTECODE': '1'},
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    return name, result, time.monotonic() - started


def main():
    names = [name for name in MODULES if (ROOT / 'tests' / name).is_file()]
    missing = sorted(set(MODULES) - set(names))
    started, failed = time.monotonic(), []
    with ThreadPoolExecutor(max_workers=min(8, os.cpu_count() or 1)) as pool:
        for name, result, seconds in pool.map(run, names):
            tail = result.stdout.decode('utf-8', errors='replace').strip().splitlines()[-1:] or ['']
            print(f'[{name}] {seconds:.1f}s {tail[0]}', flush=True)
            if result.returncode:
                failed.append(name)
                sys.stdout.buffer.write(result.stdout)
    if missing:
        print('Not found (renamed upstream?): ' + ', '.join(missing))
    print(f'\n{len(names)} test modules, {len(failed)} failed in {time.monotonic() - started:.1f}s')
    if failed:
        print('Failed: ' + ', '.join(sorted(failed)))
    return int(bool(failed))


if __name__ == '__main__':
    sys.exit(main())
