import unittest
class Solution(unittest.TestCase):
    def isMatch(self, s: str, p: str) -> bool:
        dic ={}
        dic[(-1,-1)]=True #base- empty string and pattern
        for j in range(len(p)): #check every char in the pattern
            if p[j]=="*":
                dic[(-1,j)]=dic[(-1,j-1)] #if the char is star, act like prev  char.
            else:
                dic[(-1,j)]=False #if the char is not star, don't accept

        for i in range(len(s)):
            dic[(i,-1)]=False
            for j in range(len(p)):
                if p[j]=='?' or p[j]==s[i]:
                    dic[(i,j)]=dic[(i-1,j-1)]
                
                elif p[j]=='*':
                    if dic[(i,j-1)]: #check matching without the char
                        dic[(i,j)]=True #skip the star
                    elif dic[(i-1,j)]:#check prev matching star with the prev char in the string
                        dic[(i,j)]=True #use the star for this char again
                    else:
                        dic[(i,j)]= False
                else:
                    dic[(i,j)]=False
        
        return dic[(len(s)-1,len(p)-1)]
                    

    def testEqual(self):
            self.assertEqual(self.isMatch("abc","abc"),True)
            self.assertEqual(self.isMatch("abc","abd"),False)
            self.assertEqual(self.isMatch("aa","a"),False)
            self.assertEqual(self.isMatch("a","a"),True)
        
    def testQuestion(self):
            solution=Solution()
            self.assertEqual(self.isMatch("abc","a?c"),True)
            self.assertEqual(self.isMatch("abc","???"),True)
            self.assertEqual(self.isMatch("abc","??"),False)
            self.assertEqual(self.isMatch("abc","a?d"),False)
    
    def testStar(self):
                solution=Solution()
                self.assertEqual(self.isMatch("abc","abc*"),True)
                self.assertEqual(self.isMatch("abc","a*c"),True)
                self.assertEqual(self.isMatch("abcd","a*d"),True)
                self.assertEqual(self.isMatch("abc","*"),True)
                self.assertEqual(self.isMatch("abc","*bc"),True)
                self.assertEqual(self.isMatch("abc","*d"),False)
                self.assertEqual(self.isMatch("abc","**"),True)
                
    def testComb(self):
                    solution=Solution()
                    self.assertEqual(self.isMatch("abcd","a?*d"),True)
                    self.assertEqual(self.isMatch("abcde","*a*e"),True)
                    self.assertEqual(self.isMatch("abc","a*b?c"),False)
                    self.assertEqual(self.isMatch("abcd","?*?**?*"),True)
                    self.assertEqual(self.isMatch("abc","*?*??*?"),False)
       
    def testEmpty(self):
                        solution=Solution()
                        self.assertEqual(self.isMatch("",""),True)
                        self.assertEqual(self.isMatch("","*"),True)
                        self.assertEqual(self.isMatch("","?"),False)
                        self.assertEqual(self.isMatch("","****"),True)
                        self.assertEqual(self.isMatch("","*a?"),False)
                        self.assertEqual(self.isMatch("","???"),False)
                        self.assertEqual(self.isMatch("abc",""),False)
        
if __name__ == '__main__':
        unittest.main()
        