"""Structural regression guards for allocation-only Luau hot-path optimizations."""
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua"
TEXT = SOURCE.read_text(encoding="utf-8")


class SafeHotPathOptimization(unittest.TestCase):
    def test_health_lookup_keeps_order_without_per_call_container_tables(self):
        rig_block = TEXT.split("local RIG = {", 1)[1].split("GLB.RIG = RIG", 1)[0]
        health = TEXT.split("function RIG.health(m)", 1)[1].split("function RIG.hasTag(m)", 1)[0]
        self.assertIn('HEALTH_CONTAINERS = {"Stats", "Values", "Config", "Data", "Status", "Humanoid", "Body"}', rig_block)
        self.assertIn('HEALTH_KEYS = {"Health", "HP", "CurrentHealth", "HitPoints", "Life", "CurrentHP"}', rig_block)
        self.assertLess(health.index("RIG._healthInContainer(m)"), health.index("for _, cname in ipairs(RIG.HEALTH_CONTAINERS)", health.index("RIG._healthInContainer(m)")))
        self.assertNotIn("local containers = {m}", health)
        self.assertIn("function RIG._healthInContainer(container)", TEXT)

    def test_alive_and_player_resolution_reuse_constant_keys(self):
        rig_block = TEXT.split("local RIG = {", 1)[1].split("GLB.RIG = RIG", 1)[0]
        alive = TEXT.split("function RIG.alive(m)", 1)[1].split("function RIG.fromPart", 1)[0]
        player_of = TEXT.split("function RIG.playerOf(m)", 1)[1].split("function RIG.isMapLike", 1)[0]
        self.assertIn('ALIVE_VALUE_KEYS = {"Health", "HP", "CurrentHealth"}', rig_block)
        self.assertIn('PLAYER_REF_KEYS = {"Player", "Owner"}', rig_block)
        self.assertIn('EXPLICIT_ENTITY_TAGS = {"AimTarget", "Enemy", "NPC", "Bot", "Zombie", "Boss", "Hostile", "Mob", "Dummy", "Monster", "Creature", "Guard", "Soldier"}', rig_block)
        self.assertIn("ipairs(RIG.ALIVE_VALUE_KEYS)", alive)
        self.assertIn("ipairs(RIG.PLAYER_REF_KEYS)", player_of)
        self.assertNotIn('ipairs({"Health", "HP", "CurrentHealth"})', alive)
        self.assertNotIn('ipairs({"Player", "Owner"})', player_of)
        character_like = TEXT.split("function RIG.characterLike(m)", 1)[1].split("function RIG.alive(m)", 1)[0]
        self.assertIn("ipairs(RIG.EXPLICIT_ENTITY_TAGS)", character_like)

    def test_trigger_radius_uses_existing_filters_and_exact_squared_radius(self):
        detect = TEXT.split("function TB.detectTarget()", 1)[1].split("function TB.step(", 1)[0]
        fallback = detect.split("local rad = AIMCFG.TbRadius", 1)[1].split("if found then return finish(found) end", 1)[0]
        self.assertIn("ctx.eachTarget(function(mdl)", fallback)
        self.assertIn("if not TB.validModel(mdl) then return end", fallback)
        self.assertIn("local resolveTargetPart = ctx.resolveTargetPart or ctx.getTargetPart", fallback)
        self.assertIn("resolveTargetPart = function(model) return NX.resolve(model) end", TEXT)
        self.assertIn("local screenD2 = dx * dx + dy * dy", fallback)
        self.assertIn("local found, bestD2 = nil, rad * rad", fallback)
        self.assertIn("table.clear(seenParts)", fallback)
        self.assertNotIn("local seenParts = {}", fallback.split("ctx.eachTarget(function(mdl)", 1)[1])
        self.assertIn("local function checkPart(part)", fallback)
        self.assertIn("local function checkPos(worldPos)", fallback)

    def test_trigger_render_cache_avoids_repeating_full_policy_scan(self):
        detect = TEXT.split("function TB.detectTarget()", 1)[1].split("function TB.step(", 1)[0]
        cached_path = detect.split("if tick < (TB.detectNextAt or 0) then", 1)[1].split("TB.detectNextAt = tick + 1 / 25", 1)[0]
        self.assertIn("TB.validModel(cached)", cached_path)
        self.assertNotIn("TB.modelAllowed(ctx, cached)", cached_path)
        self.assertIn("function TB.modelAllowed(ctx, mdl)", TEXT)
        step = TEXT.split("function TB.step(now, lpAliveOverride)", 1)[1].split("function TB.init(", 1)[0]
        self.assertIn("pcall(UIS.GetFocusedTextBox, UIS)", step)
        self.assertNotIn("pcall(function() return UIS:GetFocusedTextBox() end)", step)
        self.assertIn("lpAliveOverride", step)

    def test_performance_changes_keep_full_target_and_render_paths(self):
        self.assertIn("function RIG.health(m)", TEXT)
        self.assertIn("function RIG.alive(m)", TEXT)
        self.assertIn("function RIG.playerOf(m)", TEXT)
        self.assertIn("function RIG.characterLike(m)", TEXT)
        self.assertIn("RS:BindToRenderStep(\"EnkaisyAimAssist\"", TEXT)
        self.assertIn("pcall(TB.step, now, localChar ~= nil and localAlive)", TEXT)
        self.assertIn("function TC.draw(o, char, vis, cam)", TEXT)


if __name__ == "__main__":
    unittest.main()
