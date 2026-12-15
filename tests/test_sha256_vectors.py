"""Known-answer tests for the exact SHA-256 routine embedded in loader.lua."""
import hashlib
import unittest
from pathlib import Path

try:
    from lupa import LuaRuntime
except ImportError as exc:
    raise RuntimeError("lupa is required for SHA-256 Lua behavior tests") from exc

ROOT = Path(__file__).resolve().parents[1]
LOADER = (ROOT / "loader.lua").read_text(encoding="utf-8")
START = "local function sha256(message)\n"
END = "\n\nlocal src\n"
SHA_SOURCE = LOADER.split(START, 1)[1].split(END, 1)[0]


class LoaderSha256Vectors(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.lua = LuaRuntime(unpack_returned_tuples=True)
        # Lua 5.5 used by lupa has native bitwise operators; expose the bit32 API used by Luau.
        cls.lua.execute(r"""
            bit32 = {}
            function bit32.band(...)
                local values = {...}; local out = 0xffffffff
                for _, value in ipairs(values) do out = out & value end
                return out
            end
            function bit32.bxor(...)
                local values = {...}; local out = 0
                for _, value in ipairs(values) do out = out ~ value end
                return out
            end
            function bit32.bnot(value) return (~value) & 0xffffffff end
            function bit32.rshift(value, amount) return (value & 0xffffffff) >> amount end
            function bit32.rrotate(value, amount)
                amount = amount % 32
                value = value & 0xffffffff
                return ((value >> amount) | (value << (32 - amount))) & 0xffffffff
            end
        """)
        cls.sha = cls.lua.execute(START + SHA_SOURCE + END + "\nreturn sha256")

    def test_standard_known_answer_vectors(self):
        vectors = {
            "": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
            "abc": "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
            "The quick brown fox jumps over the lazy dog": "d7a8fbb307d7809469ca9abcb0082e4f8d5651e46d3cdb762d02d0bf37c9e592",
        }
        for message, expected in vectors.items():
            with self.subTest(message=message):
                self.assertEqual(self.sha(message), expected)
                self.assertEqual(self.sha(message), hashlib.sha256(message.encode()).hexdigest())

    def test_multiblock_payload_vector_matches_stdlib(self):
        message = "Enkaisy release integrity test\0" * 100
        self.assertEqual(self.sha(message), hashlib.sha256(message.encode()).hexdigest())


if __name__ == "__main__":
    unittest.main()
