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

    def test_trigger_scan_code_is_removed(self):
        for marker in ("TB.detectTarget", "TB.step(", "TbRadius", "detectNextAt"):
            self.assertNotIn(marker.lower(), TEXT.lower())

    def test_performance_changes_keep_full_target_and_render_paths(self):
        self.assertIn("function RIG.health(m)", TEXT)
        self.assertIn("function RIG.alive(m)", TEXT)
        self.assertIn("function RIG.playerOf(m)", TEXT)
        self.assertIn("function RIG.characterLike(m)", TEXT)
        self.assertIn("RS:BindToRenderStep(\"EnkaisyAimAssist\"", TEXT)
        self.assertNotIn("TB.step", TEXT)
        self.assertIn("function TC.draw(o, char, vis, cam)", TEXT)


if __name__ == "__main__":
    unittest.main()
