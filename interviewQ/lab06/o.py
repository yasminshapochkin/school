class Solution:
	# @param A : list of integers
	# @return a list of list of integers
	def subsets(self, A):
        ans = []
        start = 0
        i=0
        length = len(A)+1
        while(i < length):
            ans.append(A[start:i])
            if i == len(A):
                start += 1
                i = start
            if start == length:
                break    
            i+=1
        return ans        

               