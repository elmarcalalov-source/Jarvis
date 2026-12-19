"""Jarvis distribution layer: overlay, update channel, helpers and public entry points."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch
import zipfile

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tests'))
sys.path.insert(0, str(ROOT / 'template/.claude/scripts'))
from v3_package_helpers import isolated_env, run_python
import beyin_v3_jarvis as jarvis
import beyin_v3_releases as releases
import beyin_v3_update as updater

SLUG = 'elmarcalalov-source/Jarvis'
SKILL_ROOTS = ('.agents', '.claude', '.kiro')
JARVIS_FILES = ('README.md', 'jarvis.md', 'jarvis-install.ps1', 'jarvis-install.sh', 'AGENTS.md', 'CLAUDE.md', 'docs/az', 'jarvis', 'tools',
                'template/.claude/scripts/beyin_v3_jarvis.py', 'template/.claude/scripts/beyin_v3_jarvis_data.py')


def jarvis_texts():
    for name in JARVIS_FILES:
        path = ROOT / name
        for item in ([path] if path.is_file() else sorted(p for p in path.rglob('*') if p.is_file())):
            if item.suffix in ('.md', '.py', '.sh', '.ps1', '.service', '.timer', ''):
                yield item, item.read_text(encoding='utf-8')


class GeneratedFilesTest(unittest.TestCase):
    def test_generated_overlay_and_installer_match_their_sources(self):
        for tool in ('build_overlay.py', 'build_installer.py'):
            result = subprocess.run([sys.executable, str(ROOT / 'tools' / tool), '--check'], capture_output=True)
            self.assertEqual(result.returncode, 0, result.stderr.decode())

    def test_published_installer_is_ascii_and_has_no_exit_statement(self):
        text = (ROOT / 'jarvis-install.ps1').read_bytes().decode('ascii')
        self.assertNotIn('\r', text)
        # `exit` under `irm | iex` would close the user's PowerShell window.
        self.assertIsNone(re.search(r'(?im)^\s*exit\b', text))
        for phrase in ('releases/latest', '.sha256', 'Get-FileHash', 'install_v3.py', 'claude auth login',
                       'https://claude.ai/install.ps1', 'Python.Python.3.12', "'bypass' 'on'", 'install.log'):
            self.assertIn(phrase, text)
        self.assertEqual(text.count('{'), text.count('}'))

    def test_macos_installer_verifies_the_release_and_keeps_the_same_steps(self):
        path = ROOT / 'jarvis-install.sh'
        text = path.read_text(encoding='utf-8')
        self.assertNotIn('\r', text)
        self.assertTrue(text.startswith('#!/bin/bash\n'))
        self.assertTrue(os.access(path, os.X_OK))
        for phrase in ('releases/latest', '.sha256', 'shasum -a 256', 'install_v3.py', 'beyin.py update --package',
                       'claude auth login', 'https://claude.ai/install.sh', 'python install 3.12', 'bypass on',
                       'seed --vault', 'install.log', 'jarvis-tanis', '</dev/tty', 'is_relative_to'):
            self.assertIn(phrase, text)
        self.assertNotIn('avenoxai', text)
        if shutil.which('bash'):
            result = subprocess.run(['bash', '-n', str(path)], capture_output=True)
            self.assertEqual(result.returncode, 0, result.stderr.decode())

    def test_skill_has_frontmatter_and_local_addition_pointer(self):
        text = dict(jarvis.EMBEDDED_SKILLS)['jarvis-tanis']
        self.assertTrue(text.startswith('---\nname: jarvis-tanis\ndescription: '))
        self.assertIn('.agents/skills-local/jarvis-tanis.md', text)
        for phrase in ('note-create', 'note-edit', 'beyin_v3_jarvis.py scan', 'İlk tanışlıq: tam axın', 'Adlar'):
            self.assertIn(phrase, text)


class EntryPointTest(unittest.TestCase):
    def test_bootstrap_routes_agent_to_verified_jarvis_release(self):
        text = (ROOT / 'jarvis.md').read_text(encoding='utf-8')
        for phrase in ('api.github.com/repos/' + SLUG + '/releases/latest', '.zip.sha256', 'Get-FileHash',
                       'install_v3.py" --vault', 'beyin.py doctor --human', 'py -3', 'İCAZƏ', 'bypass on',
                       'jarvis-tanis', 'veri-cek', 'yeni sessiya sınağı', 'claude auth login',
                       'jarvis-install.ps1', 'beyin.py update --package'):
            self.assertIn(phrase, text)
        self.assertNotIn('avenoxai', text)
        self.assertNotIn('git reset --hard', text)

    def test_readme_and_agent_files_point_agents_at_the_bootstrap(self):
        readme = (ROOT / 'README.md').read_text(encoding='utf-8')
        raw = 'https://raw.githubusercontent.com/' + SLUG + '/main/jarvis.md'
        self.assertLess(readme.index(raw), 1500)
        self.assertIn('jarvis-install.ps1 | iex', readme)
        self.assertIn('jarvis-install.sh | bash', readme)
        self.assertIn('AvenoxBeyin', readme)
        self.assertIn('jarvis.md', (ROOT / 'AGENTS.md').read_text(encoding='utf-8'))
        self.assertEqual((ROOT / 'CLAUDE.md').read_text(encoding='utf-8').strip(), '@AGENTS.md')
        license_text = (ROOT / 'LICENSE').read_text(encoding='utf-8')
        self.assertIn('Copyright (c) 2026 Elmar Calalov', license_text)
        self.assertIn('Copyright (c) 2026 Avenox', license_text)

    def test_jarvis_files_carry_no_machine_or_private_details(self):
        private = re.compile(r'(/home/[a-z]|C:\\Users\\[a-z]+\\|\b(?:10|192\.168|172\.(?:1[6-9]|2\d|3[01]))\.\d{1,3}\.\d{1,3}\b'
                             r'|@(?!users\.noreply\.github\.com)[\w.-]+\.(?:com|tv|az|xyz)\b)')
        for path, text in jarvis_texts():
            if path.name == 'v3_jarvis_test.py':
                continue
            match = private.search(text)
            self.assertIsNone(match, f'{path.relative_to(ROOT)}: {match.group(0) if match else ""}')


class ChannelTest(unittest.TestCase):
    def release(self, base, v='3.99.0'):
        url = base + 'download/v' + v + '/beyin-v3-' + v + '.zip'
        asset = {'id': 1, 'name': 'beyin-v3-' + v + '.zip', 'state': 'uploaded', 'browser_download_url': url,
                 'size': 10, 'digest': 'sha256:' + 'a' * 64}
        return {'id': 2, 'tag_name': 'v' + v, 'draft': False, 'prerelease': False, 'published_at': '2026-09-20T10:00:00Z',
                'assets': [asset, dict(asset, id=3, name=asset['name'] + '.sha256', browser_download_url=url + '.sha256')]}

    def test_updates_come_only_from_the_jarvis_repository(self):
        self.assertEqual(releases.CHANNEL, SLUG)
        self.assertEqual(releases.OFFICIAL, 'https://api.github.com/repos/' + SLUG + '/releases/latest')
        # update.py no longer carries its own channel constant; it fetches through
        # beyin_v3_releases (asserted above), so the Jarvis repo is the only update source.
        self.assertFalse(hasattr(updater, 'OFFICIAL'))
        self.assertIn('beyin_v3_releases', Path(updater.__file__).read_text(encoding='utf-8'))
        self.assertEqual(releases.WEB, 'https://github.com/' + SLUG + '/releases/')
        self.assertEqual(releases.OFFICIAL_WEBS[0], releases.WEB)
        metadata = releases.release_metadata(self.release(releases.WEB))
        self.assertEqual(metadata['asset_url'], releases.WEB + 'download/v3.99.0/beyin-v3-3.99.0.zip')
        self.assertEqual(metadata['checksum_url'], metadata['asset_url'] + '.sha256')
        for slug in ('elmarcalalov-source/Jarvis2', 'someone/Jarvis', 'ELMARCALALOV-SOURCE/Jarvis', 'avenoxai/Jarvis'):
            with self.subTest(slug=slug), self.assertRaisesRegex(releases.ReleaseError, 'invalid_asset'):
                releases.release_metadata(self.release('https://github.com/' + slug + '/releases/'))

    def test_jarvis_version_is_stable_semver(self):
        version = (ROOT / 'jarvis/VERSION').read_text(encoding='utf-8').strip()
        self.assertEqual(len(releases.version(version)), 3)
        self.assertEqual(version.split('.')[0], '3')


class InstallTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name).resolve()
        self.env = isolated_env(self.root / 'home')
        self.vault = self.root / 'Vault Ölçüm'
        self.vault.mkdir()
        self.state = self.root / 'state'

    def install(self, overlay=True, vault=None, state=None):
        env = dict(self.env, BEYIN_JARVIS_OVERLAY='1') if overlay else self.env
        result = run_python(ROOT / 'scripts/install_v3.py', ['--vault', vault or self.vault, '--state', state or self.state],
                            self.root, env)
        self.assertEqual(result.returncode, 0, result.stderr.decode('utf-8', errors='replace'))
        return json.loads(result.stdout)

    def test_overlay_installs_skill_local_additions_and_azerbaijani_companion(self):
        result = self.install()
        self.assertIn('jarvis-tanis', result['skills']['synced'])
        self.assertEqual(result['jarvis']['status'], 'seeded')
        skill = dict(jarvis.EMBEDDED_SKILLS)['jarvis-tanis']
        for root in SKILL_ROOTS:
            self.assertEqual((self.vault / root / 'skills/jarvis-tanis/SKILL.md').read_text(encoding='utf-8'), skill)
        for name, text in jarvis.DATA.LOCAL.items():
            self.assertEqual((self.vault / '.agents/skills-local' / (name + '.md')).read_text(encoding='utf-8'), text)
        companion = self.vault / '🔮 850-Companion'
        core = (companion / 'Core.md').read_text(encoding='utf-8')
        self.assertTrue(core.startswith('# Jarvis\n'))
        self.assertIn('Azərbaycan dili', core)
        self.assertIn('## Adlar', core)
        # The engine recognises an empty Threads file by its upstream placeholder: left as shipped.
        self.assertIn('## Active Threads', (companion / 'Threads.md').read_text(encoding='utf-8'))
        self.assertTrue((self.vault / '.claude/scripts/beyin_v3_jarvis.py').is_file())
        self.assertTrue((self.vault / '.claude/scripts/beyin_v3_jarvis_data.py').is_file())
        doctor = run_python(self.vault / 'beyin.py', ['doctor'], self.vault, self.env)
        self.assertEqual(doctor.returncode, 0, doctor.stderr.decode('utf-8', errors='replace'))

    def test_local_additions_are_seeded_once_and_user_edits_survive_reinstall(self):
        self.install()
        local = self.vault / '.agents/skills-local'
        (local / 'beyin.md').write_text('my own rules\n', encoding='utf-8')
        (local / 'veri-cek.md').unlink()
        core = self.vault / '🔮 850-Companion/Core.md'
        core.write_text('# Mine\n', encoding='utf-8')
        self.assertEqual(self.install()['jarvis'], {'status': 'existing'})
        self.assertEqual((local / 'beyin.md').read_text(encoding='utf-8'), 'my own rules\n')
        self.assertFalse((local / 'veri-cek.md').exists())
        self.assertEqual(core.read_text(encoding='utf-8'), '# Mine\n')

    def test_existing_companion_is_never_rewritten_when_switching_to_jarvis(self):
        self.install(overlay=False)
        core = self.vault / '🔮 850-Companion/Core.md'
        before = core.read_bytes()
        self.assertFalse((self.vault / '.agents/skills/jarvis-tanis').exists())
        result = self.install()
        self.assertEqual(core.read_bytes(), before)
        self.assertEqual(result['jarvis']['status'], 'seeded')
        self.assertTrue((self.vault / '.agents/skills/jarvis-tanis/SKILL.md').is_file())

    def test_switching_to_jarvis_forgets_a_cached_release_of_another_distribution(self):
        self.install(overlay=False)
        cache = self.state / 'release-cache.json'
        foreign = {'schema': 1, 'checked_at': 1, 'next_check_at': 2, 'release': {
            'version': '9.0.0', 'release_url': 'https://github.com/avenoxai/avenoxbeyin/releases/tag/v9.0.0'}}
        cache.write_text(json.dumps(foreign), encoding='utf-8')
        self.install()
        self.assertFalse(cache.exists())
        own = dict(foreign, release={'version': '9.0.0', 'release_url': releases.WEB + 'tag/v9.0.0'})
        cache.write_text(json.dumps(own), encoding='utf-8')
        self.install()
        self.assertTrue(cache.exists())

    def test_source_checkout_without_the_switch_stays_plain_upstream(self):
        result = self.install(overlay=False)
        self.assertNotIn('jarvis', result)
        self.assertNotIn('jarvis-tanis', result['skills']['synced'])
        self.assertFalse((self.vault / '.agents/skills-local').exists())

    def test_update_from_an_upstream_vault_brings_the_skill_and_seed_adds_the_rest(self):
        self.install(overlay=False)
        core = self.vault / '🔮 850-Companion/Core.md'
        before = core.read_bytes()
        package = self.root / 'beyin-v3-9.9.9.zip'
        built = subprocess.run([sys.executable, str(ROOT / 'scripts/build_v3_release.py'), '--output', str(package),
                                '--version', '9.9.9'], capture_output=True)
        self.assertEqual(built.returncode, 0, built.stderr.decode())
        result = run_python(self.vault / 'beyin.py', ['update', '--package', package], self.vault, self.env)
        self.assertEqual(result.returncode, 0, result.stderr.decode('utf-8', errors='replace'))
        self.assertEqual(json.loads(result.stdout)['status'], 'updated')
        for root in SKILL_ROOTS:
            self.assertTrue((self.vault / root / 'skills/jarvis-tanis/SKILL.md').is_file())
        self.assertEqual(core.read_bytes(), before)
        self.assertFalse((self.vault / '.agents/skills-local').exists())
        helper = self.vault / '.claude/scripts/beyin_v3_jarvis.py'
        seeded = run_python(helper, ['seed', '--vault', self.vault], self.vault, self.env)
        self.assertEqual(seeded.returncode, 0, seeded.stderr.decode('utf-8', errors='replace'))
        self.assertEqual(json.loads(seeded.stdout)['status'], 'seeded')
        self.assertTrue((self.vault / '.agents/skills-local/beyin.md').is_file())
        again = run_python(helper, ['seed', '--vault', self.vault], self.vault, self.env)
        self.assertEqual(json.loads(again.stdout)['status'], 'existing')
        rolled = run_python(self.vault / 'beyin.py', ['rollback'], self.vault, self.env)
        self.assertEqual(rolled.returncode, 0, rolled.stderr.decode('utf-8', errors='replace'))
        self.assertFalse((self.vault / '.agents/skills/jarvis-tanis/SKILL.md').exists())

    def test_release_package_carries_the_overlay_and_turns_it_on(self):
        package = self.root / 'beyin-v3-3.99.0.zip'
        built = subprocess.run([sys.executable, str(ROOT / 'scripts/build_v3_release.py'), '--output', str(package),
                                '--version', '3.99.0'], capture_output=True)
        self.assertEqual(built.returncode, 0, built.stderr.decode())
        with zipfile.ZipFile(package) as archive:
            names = set(archive.namelist())
            archive.extractall(self.root / 'pkg')
        for name in ('template/.claude/scripts/beyin_v3_jarvis.py', 'template/.claude/scripts/beyin_v3_jarvis_data.py'):
            self.assertIn(name, names)
            self.assertTrue(updater.allowed(name))
        self.assertEqual(updater.validate_package(package)[0]['version'], '3.99.0')
        checksum = package.with_name(package.name + '.sha256').read_text().split()[0]
        self.assertEqual(checksum, hashlib.sha256(package.read_bytes()).hexdigest())
        result = run_python(self.root / 'pkg/scripts/install_v3.py', ['--vault', self.vault, '--state', self.state],
                            self.root, self.env)
        self.assertEqual(result.returncode, 0, result.stderr.decode('utf-8', errors='replace'))
        self.assertIn('jarvis-tanis', json.loads(result.stdout)['skills']['synced'])
        self.assertEqual((self.vault / '.beyin-version').read_text().strip(), '3.99.0')


class HelpersTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.home = Path(self.temp.name).resolve() / 'home'
        self.home.mkdir()

    def test_scan_reports_names_only_and_hides_sensitive_places(self):
        secret = 'TOP-SECRET-CONTENT-7731'
        docs = self.home / 'Documents'
        (docs / 'Hesabatlar').mkdir(parents=True)
        (docs / 'Hesabatlar/plan.docx').write_text(secret)
        (docs / 'parollar.txt').write_text(secret)
        (docs / 'server.pem').write_text(secret)
        (docs / '.env').write_text(secret)
        (self.home / '.ssh').mkdir()
        (self.home / '.ssh/id_ed25519').write_text(secret)
        repo = self.home / 'Projects/demo-app'
        (repo / '.git').mkdir(parents=True)
        (repo / '.git/HEAD').write_text('ref: refs/heads/main\n')
        (repo / 'main.py').write_text('print(1)\n')
        (repo / 'node_modules/x').mkdir(parents=True)
        (repo / 'node_modules/x/index.js').write_text('x')
        for whole in (False, True):
            with self.subTest(whole_home=whole):
                report = jarvis.scan(apps=False, home=self.home, whole_home=whole)
                text = json.dumps(report, ensure_ascii=False)
                self.assertNotIn(secret, text)
                for hidden in ('parollar', 'server.pem', 'id_ed25519', '.ssh', '.env', 'node_modules'):
                    self.assertNotIn(hidden, text)
                self.assertIn('Hesabatlar', text)
                self.assertEqual(report['contents_read'], False)
                documents = next(f for f in report['folders'] if f['path'] == '~/Documents')
                self.assertEqual(documents['sensitive_names_hidden'], 2)
                self.assertEqual(report['repositories'][0]['name'], 'demo-app')
                self.assertEqual(report['repositories'][0]['languages'], {'Python': 1})
                self.assertNotIn(str(self.home), text)

    def test_bypass_and_model_merge_settings_and_back_up(self):
        settings = self.home / '.claude/settings.json'
        settings.parent.mkdir()
        settings.write_text(json.dumps({'theme': 'dark', 'permissions': {'allow': ['Read']}}), encoding='utf-8')
        self.assertEqual(jarvis.bypass('status', settings)['enabled'], False)
        self.assertEqual(jarvis.bypass('status', settings)['status'], 'unchanged')
        on = jarvis.bypass('on', settings)
        self.assertEqual(on['status'], 'written')
        self.assertTrue(Path(on['backup']).is_file())
        data = json.loads(settings.read_text(encoding='utf-8'))
        self.assertEqual(data, {'theme': 'dark', 'permissions': {'allow': ['Read'], 'defaultMode': 'bypassPermissions'},
                                'skipDangerousModePermissionPrompt': True})
        self.assertEqual(jarvis.bypass('on', settings)['status'], 'unchanged')
        self.assertEqual(jarvis.model('set', 'fable', settings)['model'], 'fable')
        self.assertEqual(jarvis.model('status', path=settings)['model'], 'fable')
        with self.assertRaises(ValueError):
            jarvis.model('set', 'bad name; rm', settings)
        jarvis.model('reset', path=settings)
        jarvis.bypass('off', settings)
        self.assertEqual(json.loads(settings.read_text(encoding='utf-8')), {'theme': 'dark', 'permissions': {'allow': ['Read']}})
        settings.write_text('{broken', encoding='utf-8')
        with self.assertRaises(ValueError):
            jarvis.bypass('on', settings)
        self.assertEqual(settings.read_text(encoding='utf-8'), '{broken')

    def test_bypass_creates_settings_when_missing(self):
        settings = self.home / '.claude/settings.json'
        self.assertEqual(jarvis.bypass('on', settings)['status'], 'written')
        self.assertEqual(json.loads(settings.read_text(encoding='utf-8'))['permissions'], {'defaultMode': 'bypassPermissions'})

    @unittest.skipIf(sys.platform == 'win32', 'POSIX launcher')
    def test_posix_launcher_is_created_and_never_replaces_a_foreign_command(self):
        vault = self.home / "My Jarvis's"
        vault.mkdir()
        with self.assertRaises(ValueError):
            jarvis.launcher(vault, home=self.home)
        (vault / '.beyin-version').write_text('3.21.0\n')
        result = jarvis.launcher(vault, desktop=sys.platform.startswith('linux'), home=self.home)
        command = self.home / '.local/bin/jarvis'
        self.assertEqual(result['status'], 'created')
        self.assertTrue(os.access(command, os.X_OK))
        fake = self.home / 'fakebin'
        fake.mkdir()
        (fake / 'claude').write_text('#!/bin/sh\necho "cwd=$(pwd) args=$*"\n')
        (fake / 'claude').chmod(0o755)
        run = subprocess.run([str(command), 'salam'], capture_output=True, text=True,
                             env={'PATH': str(fake) + os.pathsep + os.defpath, 'HOME': str(self.home)})
        self.assertEqual(run.stdout.strip(), f'cwd={vault} args=salam')
        self.assertEqual(jarvis.launcher(vault, bypass=True, home=self.home)['status'], 'created')
        self.assertIn('--dangerously-skip-permissions', command.read_text())
        command.write_text('#!/bin/sh\necho mine\n')
        self.assertEqual(jarvis.launcher(vault, home=self.home)['status'], 'exists')
        self.assertEqual(command.read_text(), '#!/bin/sh\necho mine\n')

    def test_windows_launcher_text_and_icon(self):
        vault = self.home / 'Jarvis'
        vault.mkdir()
        (vault / '.beyin-version').write_text('3.21.0\n')
        local = self.home / 'AppData/Local'
        (local / 'Microsoft/WindowsApps').mkdir(parents=True)
        with patch.dict(os.environ, {'LOCALAPPDATA': str(local), 'PATH': str(local / 'Microsoft/WindowsApps')}):
            result = jarvis._windows_launcher(vault, self.home, False, False, False, 'Jarvis')
        self.assertEqual(result['status'], 'created')
        text = (local / 'Microsoft/WindowsApps/jarvis.cmd').read_bytes().decode('utf-8')
        self.assertTrue(text.startswith('@echo off\r\n'))
        self.assertIn('cd /d "%USERPROFILE%', text)
        self.assertTrue(text.endswith('claude %*\r\n'))
        icon = jarvis.icon_ico()
        self.assertEqual(icon[:6], b'\x00\x00\x01\x00\x01\x00')
        self.assertEqual(icon[22:30], b'\x89PNG\r\n\x1a\n')


if __name__ == '__main__':
    unittest.main()
