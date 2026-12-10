class Solution:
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
                    
