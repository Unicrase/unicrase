"""Guard the standalone reference recreation as an interactive UI-only mockup."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "examples/Riftware_Silver_UI_Only.client.lua").read_text(encoding="utf-8")


class RiftwareUIOnly(unittest.TestCase):
    def test_screen_gui_and_shared_visual_components_exist(self):
        for token in (
            'make("ScreenGui"', 'make("UIStroke"', 'make("UICorner"',
            'make("UIGradient"', 'make("UIListLayout"', 'make("UIScale"',
            'make("ScrollingFrame"',
        ):
            self.assertIn(token, SOURCE)
        self.assertIn('ZIndexBehavior = Enum.ZIndexBehavior.Sibling', SOURCE)
        self.assertIn('local widthBudget = viewport.X * 0.62', SOURCE)
        self.assertIn('local heightBudget = viewport.Y * 0.64', SOURCE)
        self.assertIn('UserInputType.Touch', SOURCE)

    def test_reference_navigation_order_and_gun_page_copy(self):
        categories = SOURCE.split("local CATEGORIES = {", 1)[1].split("}\n\nlocal navButtons", 1)[0]
        labels = ["Combat", "Halloween", "Knife", "Gun", "ESP", "Fling", "Auto Farm", "Character", "Spawner", "Crosshair", "Config"]
        positions = [categories.index('title = "%s"' % label) for label in labels]
        self.assertEqual(positions, sorted(positions))
        for text in (
            "Silent Aim (Gun)", "Triggerbot", "Trigger FOV (px)",
            "Auto Shoot Murderer", "Auto Grab Dropped Gun", "120",
        ):
            self.assertIn(text, SOURCE)
        self.assertIn('selectCategory("Gun")', SOURCE)

    def test_controls_only_change_local_visual_state(self):
        self.assertIn("Visual-only state store", SOURCE)
        self.assertIn("uiState[key] = nextState", SOURCE)
        self.assertIn("uiState.TriggerFov = value", SOURCE)
        for forbidden in ("FireServer", "InvokeServer", "RemoteEvent", "workspace:Raycast", "VirtualInputManager"):
            self.assertNotIn(forbidden, SOURCE)
        self.assertIn("not connected to Roblox gameplay", SOURCE)


if __name__ == "__main__":
    unittest.main()
