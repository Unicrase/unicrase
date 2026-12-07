"""Comprehensive stability & functionality tests across ESP, Aim, RCS, Hitbox, Keybinds & IRTERCore (v4.7.38)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


class StabilityOverhaulV4738(unittest.TestCase):
    def test_esp_marker_height_uses_abs_and_aspect(self):
        start = TEXT.index("local function markPaint(")
        end = TEXT.index("function TC.line(", start)
        body = TEXT[start:end]
        self.assertIn("math.abs(b.Y - a.Y)", body)
        self.assertIn("math.abs(b.X - a.X)", body)

    def test_esp_leak_guards_and_friend_retry(self):
        self.assertIn("local function paintEntryColor(o)", TEXT)
        self.assertIn("GLB.friendRetry = {}", TEXT)
        self.assertIn("GLB.friendRetry[id] = os.clock() + 20", TEXT)
        # untrack sweeps all stale esp entries for leaving player
        u_start = TEXT.index("local function untrack(p)")
        u_end = TEXT.index("local function track(p)", u_start)
        self.assertIn("if o.plr == p then", TEXT[u_start:u_end])
        # track disconnects prior connections if called twice
        t_end = TEXT.index("local function addNpc(", u_end)
        self.assertIn("if pconn[p] then untrack(p) end", TEXT[u_end:t_end])
        # frame prunes stale characters and heals o.root/o.hum
        self.assertIn("if not char.Parent or not char:IsDescendantOf(Workspace) then", TEXT)
        self.assertIn("if not (o.root and o.root.Parent) then o.root = RIG.root(char) end", TEXT)

    def test_aim_piercing_wallcheck_dead_and_nan_guards(self):
        self.assertIn("rayParams.IgnoreWater = true", TEXT)
        self.assertIn("connect(LP.CharacterRemoving, function() rayParams.FilterDescendantsInstances = {} end)", TEXT)
        self.assertIn("NX.rayVisible = function(model, targetPos)", TEXT)
        self.assertIn("return NX.rayVisible(model, p.Position)", TEXT)
        self.assertIn("return NX.rayVisible(model, part.Position)", TEXT)
        self.assertIn("aimPt.X ~= aimPt.X", TEXT)
        self.assertIn("if angle ~= angle then return end", TEXT)
        self.assertIn("localAlive = localChar == nil or RIG.alive(localChar)", TEXT)
        self.assertIn("NX.camPreStep(camera, A.Enabled and not editing and localAlive, currentTarget ~= nil)", TEXT)
        # switchTarget ignores focused TextBox
        s_start = TEXT.index("switchTarget = function()")
        s_end = TEXT.index("-- ===== Hitbox", s_start)
        self.assertIn("UIS:GetFocusedTextBox() ~= nil", TEXT[s_start:s_end])

    def test_rcs_pulse_expiration_and_stale_ref_timeout(self):
        r_start = TEXT.index("local function rcsStep(")
        r_end = TEXT.index("local function unlinkCircle()", r_start)
        body = TEXT[r_start:r_end]
        self.assertIn("now - rcsPulses[i].t > RCS_PULSE_LIFE", body)
        self.assertIn("elseif #rcsPulses == 0 and rcsCorr ~= CFrame.new() then", body)
        self.assertIn("age > 2.5", body)

    def test_keybinds_circle_mode_and_clean_stop(self):
        self.assertIn('id = "CircleMode", label = "Circle Mode"', TEXT)
        self.assertIn("CircleMode = true", TEXT)
        self.assertIn("if alive then saveNow() end", TEXT)
        self.assertIn("_G.IRTERCore = nil", TEXT)

    def test_script_destroying_connection_is_released_on_manual_stop(self):
        self.assertIn("if script then on(script.Destroying, stop) end", TEXT)
        stop_start = TEXT.index("stop = function()")
        stop_end = TEXT.index("_G.TH_Stop = stop", stop_start)
        self.assertIn("for _, c in conns do pcall(function() c:Disconnect() end) end", TEXT[stop_start:stop_end])


if __name__ == "__main__":
    unittest.main()
