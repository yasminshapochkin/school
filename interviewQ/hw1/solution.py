import numpy as np

class Solution:
    def solveSudoku(self, board: list[list[str]]) -> None:
        """
        Do not return anything, modify board in-place instead.
        """

        self.builer(board)

        

    def builer(self, board: list[list[str]]) -> None:
        self.size = 3
        size = self.size*self.size
        total_numbers = size*size
        self.board = np.array([
             [5,3,0,0,7,0,0,0,0],
             [6,0,0,1,9,5,0,0,0],
             [0,9,8,0,0,0,0,6,0],
             [8,0,0,0,6,0,0,0,3],
             [4,0,0,8,0,3,0,0,1],
             [7,0,0,0,2,0,0,0,6],
             [0,6,0,0,0,0,2,8,0],
             [0,0,0,4,1,0,0,0,5],
             [0,0,0,0,0,0,0,7,9]])
        
        self.numbersRow = np.ones((size, size), dtype=int)
        self.numbersCol = np.ones((size, size), dtype=int)
        self.numbersChunk = np.ones((size, size), dtype=int)


        for i in range(size):
            for j in range(size):
                current_num = self.board[i][j]
                if (current_num != 0):
                    self.numbersRow[i][current_num-1] = 0
                    self.numbersCol[j][current_num-1] = 0
                    self.numbersChunk[(i//self.size)*self.size + j//self.size][current_num-1] = 0
                    total_numbers -= 1

        while np.sum(total_numbers) > 0:
            for i in range(size):
                for j in range(size):
                    current_num = self.board[i][j]
                    if current_num == 0:
                        ii = self.numbersRow[i] + self.numbersCol[j] + self.numbersChunk[(i//self.size)*self.size + j//self.size]
                        counter = 0
                        location = -1
                        for k in range(size):
                            if (ii[k] == 3):
                                counter += 1
                                location = k

                        if counter == 1:
                            self.numbersRow[i][location] = 0
                            self.numbersCol[j][location] = 0
                            self.board[i][j] = location + 1
                            self.numbersChunk[(i//self.size)*self.size + j//self.size][location] = 0
                            total_numbers -= 1

    
        print(self.board)


if __name__ == '__main__':
    solution = Solution()
    board = np.array([
             [0,2,0,0],
             [0,0,0,0],
             [0,0,1,0],
             [0,0,0,0]])
    
    solution.builer(board)   


        

