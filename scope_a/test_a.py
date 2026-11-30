import unittest
from scope_a import lib_a

class TestScopeA(unittest.TestCase):
    def test_ok(self):
        self.assertGreaterEqual(lib_a.VALUE_A, 1)

if __name__ == "__main__":
    unittest.main()
