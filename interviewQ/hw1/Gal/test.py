import unittest
from WildcardMatching import Solution

class testCode(unittest.TestCase):
    
    def testEqual(self):
        solution=Solution()
        self.assertEqual(solution.isMatch("abc","abc"),True)
        self.assertEqual(solution.isMatch("abc","abd"),False)
        self.assertEqual(solution.isMatch("aa","a"),False)
        self.assertEqual(solution.isMatch("a","a"),True)
    
    def testQuestion(self):
        solution=Solution()
        self.assertEqual(solution.isMatch("abc","a?c"),True)
        self.assertEqual(solution.isMatch("abc","???"),True)
        self.assertEqual(solution.isMatch("abc","??"),False)
        self.assertEqual(solution.isMatch("abc","a?d"),False)

    def testStar(self):
            solution=Solution()
            self.assertEqual(solution.isMatch("abc","abc*"),True)
            self.assertEqual(solution.isMatch("abc","a*c"),True)
            self.assertEqual(solution.isMatch("abcd","a*d"),True)
            self.assertEqual(solution.isMatch("abc","*"),True)
            self.assertEqual(solution.isMatch("abc","*bc"),True)
            self.assertEqual(solution.isMatch("abc","*d"),False)
            self.assertEqual(solution.isMatch("abc","**"),True)
            
    def testComb(self):
                solution=Solution()
                self.assertEqual(solution.isMatch("abcd","a?*d"),True)
                self.assertEqual(solution.isMatch("abcde","*a*e"),True)
                self.assertEqual(solution.isMatch("abc","a*b?c"),False)
                self.assertEqual(solution.isMatch("abcd","?*?**?*"),True)
                self.assertEqual(solution.isMatch("abc","*?*??*?"),False)
   
    def testEmpty(self):
                    solution=Solution()
                    self.assertEqual(solution.isMatch("",""),True)
                    self.assertEqual(solution.isMatch("","*"),True)
                    self.assertEqual(solution.isMatch("","?"),False)
                    self.assertEqual(solution.isMatch("","****"),True)
                    self.assertEqual(solution.isMatch("","*a?"),False)
                    self.assertEqual(solution.isMatch("","???"),False)
                    self.assertEqual(solution.isMatch("abc",""),False)
    
if __name__ == '__main__':
    unittest.main()
    