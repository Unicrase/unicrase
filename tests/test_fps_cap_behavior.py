"""Execute the production FPS-cap controller against controlled setter/getter APIs."""
import unittest
from pathlib import Path

try:
    from lupa import LuaRuntime
except ImportError as exc:  # CI installs requirements; omission must not silently pass.
    raise RuntimeError("lupa is required for FPS cap behavioral tests") from exc

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "FPS_Unlocker_Mobile_v2_2.lua").read_text(encoding="utf-8")
START = "-- BEGIN FPS CAP CORE (behavior-tested by tests/test_fps_cap_behavior.py)\n"
END = "-- END FPS CAP CORE\n"
CORE = SOURCE.split(START, 1)[1].split(END, 1)[0]


class FpsCapBehavior(unittest.TestCase):
    def controller(self, setter, getter):
        lua = LuaRuntime(unpack_returned_tuples=True)
        lua.globals().pysetter = setter
        lua.globals().pygetter = getter
        lua.execute("setter = pysetter and function(value) return pysetter(value) end or nil; "
                    "getter = pygetter and function() return pygetter() end or nil")
        factory = lua.execute(CORE + "\nreturn newFpsCapController")
        return lua, factory(lua.globals().setter, lua.globals().getter, lua.table_from([30, 45, 60]))

    def test_selected_target_is_applied_and_verified_only_by_readback(self):
        box = {"cap": 60, "writes": []}
        lua, ctrl = self.controller(
            lambda value: (box["writes"].append(value), box.__setitem__("cap", value), True)[-1],
            lambda: box["cap"],
        )
        ok, requested, observed, state = ctrl.write(45)
        self.assertEqual((ok, requested, observed, state), (True, 45, 45, "verified"))
        self.assertEqual(box["writes"], [45])

    def test_no_getter_means_applied_but_unverified(self):
        writes = []
        _, ctrl = self.controller(lambda value: writes.append(value), None)
        ok, requested, observed, state = ctrl.write(30)
        self.assertEqual((ok, requested, observed, state), (True, 30, None, "unverified"))
        self.assertEqual(writes, [30])

    def test_mismatching_getter_does_not_claim_verification(self):
        _, ctrl = self.controller(lambda value: True, lambda: 60)
        self.assertEqual(tuple(ctrl.write(45)), (True, 45, 60, "mismatch"))

    def test_failed_or_rejected_setters_are_not_reported_as_applied(self):
        for setter in (lambda value: False, lambda value: (_ for _ in ()).throw(RuntimeError("setter failed"))):
            _, ctrl = self.controller(setter, lambda: 60)
            ok, requested, observed, state = ctrl.write(45)
            self.assertFalse(ok)
            self.assertIsNone(requested)
            self.assertEqual((observed, state), (60, "error"))

    def test_unavailable_and_out_of_policy_targets_do_not_call_setter(self):
        calls = []
        _, unavailable = self.controller(None, None)
        self.assertEqual(tuple(unavailable.write(45)), (False, None, None, "unavailable"))
        _, ctrl = self.controller(lambda value: calls.append(value), None)
        self.assertEqual(tuple(ctrl.write(120)), (False, None, None, "unsupported"))
        self.assertEqual(calls, [])

    def test_restore_prefers_captured_cap_then_safe_fallback_and_reports_exactness(self):
        box = {"cap": 45, "writes": []}
        _, ctrl = self.controller(
            lambda value: (box["writes"].append(value), box.__setitem__("cap", value), True)[-1],
            lambda: box["cap"],
        )
        ctrl.write(30)
        self.assertEqual(tuple(ctrl.restore()), (True, 45, 45, True, "verified"))
        self.assertEqual(box["writes"], [30, 45])

        writes = []
        _, no_readback = self.controller(lambda value: writes.append(value), None)
        self.assertEqual(tuple(no_readback.restore()), (True, 60, None, False, "unverified"))
        self.assertEqual(writes, [60])

    def test_nonfinite_getter_values_are_not_trusted(self):
        _, ctrl = self.controller(lambda value: True, lambda: float("nan"))
        self.assertIsNone(ctrl.read())


if __name__ == "__main__":
    unittest.main()
