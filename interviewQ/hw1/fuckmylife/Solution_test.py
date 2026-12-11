
import unittest
from Solution import Solution

class test_solution(unittest.TestCase) :

    def setUp(self):
        self.sol = Solution()
         
    """ the tests leetCode runs:"""
    def test_leetecode(self):
        self.assertEqual(self.sol.convert("PAYPALISHIRING" , 3),"PAHNAPLSIIGYIR" , msg="FAILED: leetCode test 1")
        self.assertEqual(self.sol.convert("PAYPALISHIRING" , 4),"PINALSIGYAHRPI" , msg="FAILED: leetCode test 2")
        self.assertEqual(self.sol.convert("A" , 1),"A" , msg="FAILED: leetCode test 3")

    """ tests for input with spaces: """
    def test_spaces(self):
        self.assertEqual(self.sol.convert(" " , 1)," " , msg="FAILED: input with space test 1")
        self.assertEqual(self.sol.convert(" A " , 2),"  A" , msg="FAILED: input with space test 2")

    """ tests input with numRows that are incurect """
    def test_incurrectInput(self):
        self.assertEqual(self.sol.convert("HELLO" , -2),"" , msg="FAILED: incurrect input test 1" )
        self.assertEqual(self.sol.convert("YASMIN" , 0),"" , msg="FAILED: incurrect input test 2" )

    """ tests with un usual numRow value"""
    def test_moreRows(self):
        self.assertEqual(self.sol.convert("YASMIN.,.,.," , 70),"YASMIN.,.,.," , msg="FAILED: incurrect Rows test 1" )
        self.assertEqual(self.sol.convert("BIG NUMBER!!" , 50000),"" , msg="FAILED: incurrect Rows test 2" )





if __name__ == '__main__':
    unittest.main()
