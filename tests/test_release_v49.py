"""Release parity, fail-closed SHA-256 integrity and removed-access-control regressions."""
import hashlib
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
RELEASE = ROOT / "Enkaisy_v4.9.1.lua"
FPS = ROOT / "FPS_Unlocker_Mobile_v2_2.lua"


class ReleaseV491(unittest.TestCase):
    def test_release_file_matches_current_source_and_version(self):
        source = MAIN.read_text(encoding="utf-8")
        release = RELEASE.read_text(encoding="utf-8")
        self.assertEqual(release, source)
        self.assertIn('GLB.BUILD = "4.9.1"', release)
        self.assertIn("-- v4.9.1:", release.splitlines()[1])

    def test_generated_build_and_loadstring_are_synced_without_auth_overlay(self):
        source = MAIN.read_bytes()
        self.assertEqual((ROOT / "build/Enkaisy_Combined_UI_v4_2.lua").read_bytes(), source)
        self.assertEqual((ROOT / "loadstring.lua").read_bytes(), source)
        text = source.decode("utf-8")
        self.assertNotIn("showAuthorization", text)
        self.assertIn("local ok, e = pcall(startMain)", text)

    def test_no_unrequested_server_authorization_was_added(self):
        source = MAIN.read_text(encoding="utf-8")
        for token in ("EnkaisyAuth", "OnServerInvoke", "AUTH_HASH", "EnkaisyAccessKey", "authRemote", "showAuthorization"):
            self.assertNotIn(token, source)

    def test_fps_utility_payload_has_sha256_and_size_pin_before_compile(self):
        source = MAIN.read_text(encoding="utf-8")
        digest = hashlib.sha256(FPS.read_bytes()).hexdigest()
        self.assertIn(f'local FPS_UTILITY_SHA256 = "{digest}"', source)
        self.assertIn(f"local FPS_UTILITY_LENGTH = {FPS.stat().st_size}", source)
        verify = source.index("fingerprint ~= FPS_UTILITY_SHA256")
        compile_at = source.index("local okCompile, chunk = pcall(compiler, source)")
        self.assertLess(verify, compile_at)
        self.assertNotIn("3939597989", source)

    def test_bootstrap_executes_only_sha256_pinned_release(self):
        loader = (ROOT / "loader.lua").read_text(encoding="utf-8")
        payload = RELEASE.read_bytes()
        expected = hashlib.sha256(payload).hexdigest()
        self.assertIn(f'EXPECTED_SHA256 = "{expected}"', loader)
        self.assertIn(f"EXPECTED_LENGTH = {len(payload)}", loader)
        self.assertIn("digest ~= EXPECTED_SHA256", loader)
        self.assertLess(loader.index("digest ~= EXPECTED_SHA256"), loader.index("loadstring(src"))
        self.assertIn("SHA-256 verification failed", loader)

    def test_removed_automation_and_synthetic_input_stay_absent(self):
        source = MAIN.read_text(encoding="utf-8")
        code = re.sub(r"Brand\.pixels = \[=\[.*?\]=\]", "", source, flags=re.S)
        code = "\n".join(line.split("--", 1)[0] for line in code.splitlines())
        for token in ("VirtualInputManager", "SendTouchEvent", "SendMouseButtonEvent", "firesignal", "getconnections"):
            self.assertNotIn(token, code)
        self.assertNotRegex(code, r"\bTriggerbot\b|\bRCS\b|A\.Rcs|A\.Tb")
        self.assertIn("connect(inst.Activated", code)


if __name__ == "__main__":
    unittest.main()
