"""Integration checks; only temporary homes are modified."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[1]


class Installation(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="dotfiles test-")
        self.addCleanup(self.temp.cleanup)
        self.home = Path(self.temp.name)
        self.config = self.home / ".config/sway/config"
        self.config.parent.mkdir(parents=True)
        self.config.write_text("# previous config\n")
        (self.home / "unrelated").write_text("keep me\n")

    def run_install(self, *args, success=True):
        result = subprocess.run(
            [sys.executable, str(ROOT / "install.py"), "--target", str(self.home), *args],
            capture_output=True, text=True,
        )
        self.assertEqual(result.returncode == 0, success, result.stdout + result.stderr)
        return result.stdout + result.stderr

    def latest_backup(self):
        return sorted((self.home / ".local/state/dotfiles/backups").iterdir())[-1]

    def test_dry_run(self):
        self.run_install("--profile", "thinkpad", "--dry-run")
        self.assertEqual(self.config.read_text(), "# previous config\n")
        self.assertFalse((self.home / ".local").exists())

    def test_repeat_restore_and_user_changes(self):
        self.run_install("--profile", "thinkpad")
        self.assertTrue(self.config.is_symlink())
        self.assertIn("Already installed", self.run_install("--profile", "thinkpad"))
        backup = self.latest_backup()
        self.assertEqual(backup.stat().st_mode & 0o777, 0o700)
        profile = self.home / ".config/sway/host.d/10-profile.conf"
        original = profile.read_text()
        profile.write_text(original + "# local user edit\n")
        self.assertIn("Changed since installation", self.run_install("--restore", str(backup), success=False))
        profile.write_text(original)
        self.run_install("--restore", str(backup), "--dry-run")
        self.assertTrue(self.config.is_symlink())
        self.run_install("--restore", str(backup))
        self.assertFalse(self.config.is_symlink())
        self.assertEqual(self.config.read_text(), "# previous config\n")
        self.assertEqual((self.home / "unrelated").read_text(), "keep me\n")

    def test_existing_symlink_is_restored(self):
        source = self.home / "previous-source"
        source.write_text("# linked config\n")
        self.config.unlink()
        self.config.symlink_to(source)
        self.run_install()
        self.run_install("--restore", str(self.latest_backup()))
        self.assertEqual(os.readlink(self.config), str(source))
        self.assertEqual(source.read_text(), "# linked config\n")

    def test_directories_and_existing_preferences(self):
        prefs = self.home / ".config/opencode/opencode.json"
        prefs.parent.mkdir()
        prefs.write_text('{"model": "local/example"}\n')
        self.run_install()
        self.assertEqual(prefs.read_text(), '{"model": "local/example"}\n')
        self.assertTrue((self.home / "Games/ROMs").is_dir())
        mime = self.home / ".config/mimeapps.list"
        self.assertTrue(mime.is_file())
        self.assertFalse(mime.is_symlink())
        self.assertIn("Already installed", self.run_install())

    def test_symlink_parent_refused(self):
        shutil.rmtree(self.home / ".config")
        (self.home / ".config").symlink_to(tempfile.gettempdir())
        self.assertIn("Unsafe parent", self.run_install(success=False))
        self.assertFalse((self.home / ".local").exists())

    @unittest.skipUnless(shutil.which("sway"), "sway is unavailable")
    def test_sway_profiles_and_profile_switch(self):
        for profile in ("thinkpad", "desktop"):
            self.run_install("--profile", profile)
            env = dict(os.environ, HOME=str(self.home), XDG_CONFIG_HOME=str(self.home / ".config"))
            result = subprocess.run(["sway", "-C", "-c", str(self.config)],
                                    env=env, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
        self.assertNotIn("exec swayidle", (self.home / ".config/sway/host.d/10-profile.conf").read_text())
        self.assertIn("swaybar_command waybar\n",
                      (self.home / ".config/sway/host.d/10-profile.conf").read_text())

    @unittest.skipUnless(shutil.which("sway"), "sway is unavailable")
    def test_thinkpad_bar_starts(self):
        self.run_install("--profile", "thinkpad")
        profile = (self.home / ".config/sway/host.d/10-profile.conf").read_text()
        # Run the installed bar block without desktop startup commands.
        config = self.home / "headless.conf"
        config.write_text("xwayland disable\n" + profile[profile.index("\nbar main {"):])
        runtime = self.home / "runtime"
        runtime.mkdir(mode=0o700)
        waybar = self.home / "waybar"
        waybar.write_text('#!/bin/sh\nprintf "%s\\n" "$@" > "$HOME/bar.args.tmp"\n'
                          'mv "$HOME/bar.args.tmp" "$HOME/bar.args"\n')
        waybar.chmod(0o755)
        env = dict(os.environ, HOME=str(self.home), XDG_RUNTIME_DIR=str(runtime),
                   WLR_BACKENDS="headless", WLR_RENDERER_ALLOW_SOFTWARE="1",
                   PATH=f"{self.home}:{os.environ['PATH']}")
        for variable in ("WAYLAND_DISPLAY", "WAYLAND_SOCKET", "DISPLAY", "SWAYSOCK"):
            env.pop(variable, None)
        log_path = self.home / "sway.log"
        args_path = self.home / "bar.args"
        with log_path.open("w") as log:
            sway = subprocess.Popen(["sway", "-c", str(config)], env=env,
                                    stdout=log, stderr=log)
            try:
                deadline = time.monotonic() + 5
                while not args_path.exists() and sway.poll() is None and time.monotonic() < deadline:
                    time.sleep(0.05)
                self.assertTrue(args_path.exists(), log_path.read_text())
                self.assertEqual(args_path.read_text().splitlines(),
                                 ["-c", str(self.home / ".config/waybar/thinkpad.json"), "-b", "main"])
            finally:
                if sway.poll() is None:
                    sway.terminate()
                sway.wait(timeout=5)


if __name__ == "__main__":
    unittest.main()
