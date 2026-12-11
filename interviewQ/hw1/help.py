import numpy as np 

class Solution: 


    def solveSudoku(self , board:list[list[str]] = None) -> None:


        self.build(board)




    def build(self , board:list[list[str]] = None) -> None:
        ex = []

        for i in range(9):

            c = []
            r = []
            s = []

            start_row = (i //3) *3 
            start_col = (i% 3)*3

            for j in range(9):
                c.append((j,i))
                r.append((i,j))
                s.append((start_row + j // 3 , start_col +j%3))

            self.rows_index.append(r)
            self.cols_index.append(c)
            self.sector_index.append(s)

        return 


if __name__ == '__main__':
    
    solution = Solution()
    solution.solveSudoku()