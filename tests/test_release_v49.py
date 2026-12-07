"""Security and release integrity checks for Enkaisy v4.9.0."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
RELEASE = ROOT / "Enkaisy_v4.9.lua"
FPS = ROOT / "FPS_Unlocker_Mobile_v2_2.lua"
PINNED_COMMIT = "4d752393e568f78c2033484bc849782b50d53ad7"
PINNED_LENGTH = 191819
PINNED_DJB2 = 3939597989


class ReleaseV49(unittest.TestCase):
    def test_release_file_matches_current_source_and_version(self):
        source = MAIN.read_text(encoding="utf-8")
        release = RELEASE.read_text(encoding="utf-8")
        self.assertEqual(release, source)
        self.assertIn('GLB.BUILD = "4.9.0"', release)
        self.assertIn("-- v4.9.0:", release.splitlines()[1])

    def test_generated_build_is_synced_and_server_gated(self):
        build = ROOT / "build/Enkaisy_Combined_UI_v4_2.lua"
        self.assertEqual(build.read_text(encoding="utf-8"), MAIN.read_text(encoding="utf-8"))
        text = build.read_text(encoding="utf-8")
        self.assertIn('authRemote.OnServerInvoke = function(plr, key)', text)
        self.assertIn('return "not activated"', text)

    def test_server_enforces_auth_before_processing_any_shot(self):
        source = MAIN.read_text(encoding="utf-8")
        gate = 'if authorized[plr] ~= true or plr:GetAttribute("EnkaisyAccess") ~= true then return "not activated" end'
        handler = source.index("local function handleShot(")
        self.assertLess(source.index(gate, handler), source.index("-- 1. Типы данных", handler))
        self.assertIn('authRemote.Name = AUTH_NAME', source)
        self.assertIn('authRemote.OnServerInvoke = function(plr, key)', source)
        self.assertIn('local AUTH_MAX_TRIES, AUTH_WINDOW = 5, 60', source)
        self.assertIn('authorized[plr] = true', source)
        self.assertIn('plr:SetAttribute("EnkaisyAccess", true)', source)
        self.assertIn('Players.PlayerRemoving:Connect(function(plr)', source)
        self.assertIn('rf:InvokeServer(box.Text)', source)
        self.assertIn('if okCall and granted == true then', source)
        self.assertIn('not okCall or not rf', source)  # fail closed if auth service is unavailable

    def test_fps_utility_is_immutable_and_integrity_checked_before_compile(self):
        source = MAIN.read_text(encoding="utf-8")
        self.assertIn(PINNED_COMMIT, source)
        self.assertNotIn("/arena/28748f86-unicrase/FPS_Unlocker_Mobile_v2_2.lua", source)
        self.assertIn(f"#source ~= {PINNED_LENGTH}", source)
        self.assertIn(f"fingerprint ~= {PINNED_DJB2}", source)
        self.assertLess(source.index("if fingerprint ~= 3939597989 then"), source.index("local okCompile, chunk = pcall(compiler, source)"))
        data = FPS.read_bytes()
        self.assertEqual(len(data), PINNED_LENGTH)
        digest = 5381
        for byte in data:
            digest = (digest * 33 + byte) % (2**32)
        self.assertEqual(digest, PINNED_DJB2)

    def test_bootstrap_executes_only_sha256_pinned_release(self):
        import hashlib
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
