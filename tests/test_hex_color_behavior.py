"""Behavior-test production HEX input validation without invoking the Roblox renderer."""
import unittest
from pathlib import Path

try:
    from lupa import LuaRuntime
except ImportError as exc:
    raise RuntimeError("lupa is required for HEX behavior tests") from exc

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
START = "local function parseHexColor(value)\n"
PRODUCTION_HELPER = SOURCE.split(START, 1)[1].split("\nlocal function palColor(hex, fallback)", 1)[0]


class HexColorBehavior(unittest.TestCase):
    def setUp(self):
        self.lua = LuaRuntime(unpack_returned_tuples=True)
        self.lua.execute("calls = 0; Color3 = {fromHex = function(h) calls = calls + 1; return {ClassName = 'Color3', value = h} end}; "
                         "typeof = function(v) return type(v) == 'table' and v.ClassName or type(v) end")
        self.parse = self.lua.execute(START + PRODUCTION_HELPER + "\nreturn parseHexColor")

    def test_accepts_rgb_hex_with_optional_hash_and_whitespace(self):
        for value in ("#12aBcF", "12aBcF", "  #12aBcF  "):
            with self.subTest(value=value):
                result = self.parse(value)
                self.assertEqual(result["value"], "#12aBcF")
        self.assertEqual(self.lua.globals().calls, 3)

    def test_rejects_malformed_values_without_calling_color3(self):
        for value in ("", "#123", "#1234567", "#12xx56", "##123456", "#12345 ", None, 123456):
            with self.subTest(value=value):
                self.assertIsNone(self.parse(value))
        self.assertEqual(self.lua.globals().calls, 0)


if __name__ == "__main__":
    unittest.main()
