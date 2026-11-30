import os
import unittest
from scope_b import lib_b

class TestScopeB(unittest.TestCase):
    def test_attempt(self):
        if lib_b.CANARY_FAIL_ATTEMPT1 and os.environ.get("GITHUB_RUN_ATTEMPT", "1") == "1":
            self.fail("intentional Attempt 1 failure for failed-only rerun canary")
        self.assertIsInstance(lib_b.CANARY_FAIL_ATTEMPT1, bool)

if __name__ == "__main__":
    unittest.main()
