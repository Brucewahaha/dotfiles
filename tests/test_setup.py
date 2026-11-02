"""Isolated selection/rendering and bootstrap regression tests (no installs)."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


SOURCE = Path(__file__).resolve().parents[1]
COMPONENTS = "zsh tmux vim nvim kitty zathura xfce lightdm backup".split()


class SetupTests(unittest.TestCase):
    def render(self, enabled=(), plugins=False, tools=False, profile="core"):
        temporary = tempfile.TemporaryDirectory(dir="/tmp/opencode")
        self.addCleanup(temporary.cleanup)
        root = Path(temporary.name)
        home = root / "home"
        home.mkdir()
        config = root / "chezmoi.toml"
        flags = ["chezmoi", "--source", str(SOURCE), "--destination", str(home),
                 "--config", str(config), "--cache", str(root / "cache"),
                 "--persistent-state", str(root / "state.db")]
        if enabled or plugins or tools or profile != "core":
            values = {"desktopProfile": profile, "installPlugins": plugins,
                      "installZshTools": tools}
            values.update({"enable_" + c: c in enabled for c in COMPONENTS})
            config.write_text("[data]\n" + "\n".join(
                f'{key} = ' + (str(value).lower() if isinstance(value, bool)
                              else f'"{value}"') for key, value in values.items()))
        else:
            subprocess.run(flags + ["init", "--data=false", "--promptDefaults"],
                           check=True, capture_output=True, text=True)
        result = subprocess.run(flags + ["managed", "--include=files,scripts"],
                                check=True, capture_output=True, text=True)
        # Render all targets without applying them or running any scripts.
        subprocess.run(flags + ["apply", "--dry-run"], check=True,
                       capture_output=True, text=True)
        return result.stdout

    def test_default_selects_nothing(self):
        self.assertEqual(self.render().strip(), "")

    def test_zsh_only_with_plugins(self):
        managed = self.render(["zsh"], plugins=True)
        self.assertIn(".zshenv", managed)
        self.assertIn("bootstrap_zsh.sh", managed)
        for unwanted in [".tmux.conf", ".config/nvim", ".config/sway", "bootstrap_tmux.sh"]:
            self.assertNotIn(unwanted, managed)

    def test_plugins_disabled(self):
        managed = self.render(["zsh", "tmux"])
        self.assertIn(".tmux.conf", managed)
        self.assertNotIn("bootstrap_zsh.sh", managed)
        self.assertNotIn("bootstrap_tmux.sh", managed)

    def test_vim_only_and_removed_components(self):
        managed = self.render(["vim"])
        self.assertEqual(managed.strip(), ".vimrc")
        managed = self.render(COMPONENTS, profile="all")
        self.assertNotIn(".config/fcitx5", managed)
        self.assertNotIn(".config/Code - OSS", managed)
        self.assertNotIn(".config/opencode", managed)

    def test_each_component_is_independent(self):
        for component in COMPONENTS:
            with self.subTest(component=component):
                managed = self.render([component])
                self.assertTrue(managed.strip())
                if component != "zsh":
                    self.assertNotIn(".zshenv", managed)
                if component != "tmux":
                    self.assertNotIn(".tmux.conf", managed)

    def test_desktop_profiles(self):
        for profile in ["sway", "niri", "all"]:
            with self.subTest(profile=profile):
                managed = self.render(profile=profile)
                self.assertEqual(".config/sway/config" in managed, profile != "niri")
                self.assertEqual(".config/niri/config.kdl" in managed, profile != "sway")
                self.assertNotIn(".config/lightdm", managed)

    def test_fresh_zsh_core(self):
        source = (SOURCE / "dot_config/zsh/executable_bootstrap-zsh.sh").read_text()
        library = source.rsplit('main "$@"', 1)[0]
        with tempfile.TemporaryDirectory(dir="/tmp/opencode") as home:
            result = subprocess.run(["sh"], input=library + '''
install_dependency() { return 0; }
git() {
    [ "$1" = clone ] || return 1
    [ ! -d "$3" ] || return 1
    mkdir -p "$3/.git"
}
install_core
''', env=dict(os.environ, HOME=home), capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertTrue((Path(home) / ".oh-my-zsh/.git").is_dir())

    def test_failed_tools_return_failure(self):
        source = (SOURCE / "dot_config/zsh/executable_bootstrap-zsh.sh").read_text()
        library = source.rsplit('main "$@"', 1)[0]
        result = subprocess.run(["sh"], input=library + '''
detect_system_manager() { :; }
install_dependency() { MISSING_DEPENDENCIES="$MISSING_DEPENDENCIES $1"; return 1; }
main tools
''', capture_output=True, text=True)
        self.assertEqual(result.returncode, 1)


if __name__ == "__main__":
    unittest.main()
