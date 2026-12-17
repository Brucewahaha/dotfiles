"""Deploy into temporary homes. Never install packages or contact GitHub."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


SOURCE = Path(__file__).resolve().parents[1]


class SetupTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.home = self.root / 'home'
        self.home.mkdir()
        self.config = self.root / 'chezmoi.toml'

    def cm(self, *args):
        return subprocess.run([
            'chezmoi', '--source', SOURCE, '--destination', self.home,
            '--config', self.config, '--cache', self.root / 'cache',
            '--persistent-state', self.root / 'state.db', *args,
        ], check=True, capture_output=True, text=True).stdout

    def select(self, preset, *components, plugins=False, desktop='core'):
        flags = ['init', '--data=false', '--promptDefaults', '--promptChoice',
                 f'Profile={preset}', '--promptChoice', f'Desktop={desktop}']
        if components:
            flags.extend(['--promptMultichoice', 'Components=' + '/'.join(components)])
        if plugins:
            flags.extend(['--promptBool', 'Install selected plugins and Starship (Zsh) on chezmoi apply?=true'])
        self.cm(*flags)
        self.cm('apply', '--dry-run')
        return set(self.cm('managed').splitlines())

    def test_unconfigured_and_empty_custom_manage_nothing(self):
        self.assertEqual(self.cm('status'), '')
        self.assertFalse(self.select('custom'))
        self.assertEqual(self.cm('status'), '')

    def test_default_server(self):
        self.cm('init', '--promptDefaults')
        managed = set(self.cm('managed').splitlines())
        self.assertTrue({'.zshenv', '.tmux.conf', '.vimrc'} <= managed)
        self.assertIn('.config/starship.toml', managed)
        self.assertNotIn('.config/zsh/.zimrc', managed)
        self.assertNotIn('.p10k.zsh', managed)
        self.assertEqual(self.cm('managed', '--include=scripts,symlinks'), '')
        self.assertFalse({'.config/nvim', '.config/systemd', '.local/share'} & managed)

    def test_presets(self):
        for preset in ['desktop', 'sway', 'niri']:
            with self.subTest(preset=preset):
                managed = self.select(preset)
                self.assertTrue({'.config/nvim/init.lua', '.config/kitty/kitty.conf'} <= managed)
                self.assertEqual('.config/systemd/user/mako.service' in managed, preset == 'sway')
                self.assertEqual('.config/sway/config' in managed, preset == 'sway')
                self.assertEqual('.config/noctalia' in managed, preset == 'niri')
                self.assertEqual('.config/niri/config.kdl' in managed, preset == 'niri')
                self.assertFalse({'system', 'docs', '.config/lightdm', '.config/restic'} & managed)

    def test_plugin_selection(self):
        for component in ('tmux', 'zsh'):
            self.select('custom', component, plugins=True)
            self.assertEqual(self.cm('managed', '--include=scripts').strip(),
                             f'.chezmoiscripts/bootstrap_{component}.sh')
        self.assertEqual(self.select('custom', 'vim'), {'.vimrc'})

    def test_previous_choices_survive_init(self):
        self.config.write_text('[data]\ndesktopProfile="core"\nenable_backup=true\nenable_xfce=true\n')
        self.cm('init', '--promptDefaults')
        managed = set(self.cm('managed').splitlines())
        self.assertTrue({'.local/bin/desktop-backup', '.config/xfce4/helpers.rc'} <= managed)
        self.assertNotIn('.zshenv', managed)

    def test_multichoice_survives_init(self):
        managed = self.select('custom', 'vim', 'kitty', 'backup')
        self.assertTrue({'.vimrc', '.config/kitty/kitty.conf', '.local/bin/desktop-backup'} <= managed)
        self.assertNotIn('.tmux.conf', managed)
        self.cm('init', '--promptDefaults')
        self.assertEqual(set(self.cm('managed').splitlines()), managed)

    def test_local_changes_survive_apply(self):
        self.select('niri')
        self.assertEqual(self.cm('managed', '--include=scripts'), '')
        self.cm('apply')
        files = ['.config/zsh/local.zsh', '.config/zsh/env.local.zsh', '.tmux.local.conf',
                 '.vimrc.local', '.config/nvim/local.lua', '.config/kitty/local.conf',
                 '.config/niri/local.kdl']
        for name in files:
            (self.home / name).write_text('local settings\n')
        self.assertEqual(self.cm('status'), '')
        self.cm('apply', '--force')
        for name in files:
            self.assertEqual((self.home / name).read_text(), 'local settings\n')

    def test_zsh_bootstrap_is_repeatable(self):
        self.select('custom', 'zsh', plugins=True)
        self.assertFalse((self.home / '.local/bin/starship').exists())
        git = self.root / 'git'
        git.write_text('''#!/bin/sh
set -eu
[ "$1" = clone ] && [ "$2" = --depth ] && [ "$3" = 1 ] && [ ! -e "$5" ] || exit 1
name=${5##*/}
echo "$name" >> "$HOME/clones"
if [ "$name" = zsh-autosuggestions ] && [ -f "$HOME/offline" ]; then exit 1; fi
mkdir -p "$5/.git"
if [ "$name" = fzf-tab ]; then
    [ "$4" = https://github.com/Aloxaf/fzf-tab.git ] || exit 1
    echo '# plugin' > "$5/fzf-tab.plugin.zsh"
else
    echo '# plugin' > "$5/$name.zsh"
fi
''')
        git.chmod(0o755)
        curl = self.root / 'curl'
        curl.write_text('''#!/bin/sh
set -eu
[ "$4" = https://starship.rs/install.sh ] && [ "$5" = -o ] || exit 1
echo download >> "$HOME/downloads"
cat > "$6" <<'EOF'
set -eu
[ "$1" = --yes ] && [ "$2" = --bin-dir ] && [ "$3" = "$HOME/.local/bin" ] || exit 1
echo '#!/bin/sh' > "$3/starship"
echo 'echo starship-test' >> "$3/starship"
chmod +x "$3/starship"
EOF
''')
        curl.chmod(0o755)
        import shutil
        for tool in ['chezmoi', 'zsh', 'mkdir', 'mktemp', 'tar', 'cat', 'rm', 'chmod', 'head', 'sh']:
            (self.root / tool).symlink_to(shutil.which(tool))
        from unittest.mock import patch
        (self.root / 'sleep').symlink_to('/bin/true')
        with patch.dict(os.environ, HOME=str(self.home), XDG_DATA_HOME=str(self.home / 'data'), PATH=str(self.root)):
            (self.home / 'offline').touch()
            with self.assertRaises(subprocess.CalledProcessError):
                self.cm('apply')
            self.assertEqual((self.home / 'clones').read_text().splitlines(),
                             ['zsh-autosuggestions'] * 3 + ['zsh-syntax-highlighting', 'fzf-tab'])
            (self.home / 'offline').unlink()
            self.cm('apply')
            self.cm('apply')
            subprocess.run([self.home / '.config/zsh/bootstrap-zsh.sh'], check=True, capture_output=True)
        self.assertEqual((self.home / 'downloads').read_text().splitlines(), ['download'])
        self.assertEqual((self.home / 'clones').read_text().splitlines(),
                         ['zsh-autosuggestions'] * 3 + ['zsh-syntax-highlighting', 'fzf-tab', 'zsh-autosuggestions'])


if __name__ == '__main__':
    unittest.main()
