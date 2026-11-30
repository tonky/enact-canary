import unittest
from scope_c import lib_c

class TestScopeC(unittest.TestCase):
    def test_ok(self):
        self.assertGreaterEqual(lib_c.VALUE_C, 1)

if __name__ == "__main__":
    unittest.main()
