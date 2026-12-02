import numpy as np

class Solution:
    def solveSudoku(self, board: list[list[str]]) -> None:
        """
        Do not return anything, modify board in-place instead.
        """
        self.board = np.array([[0 if c == '.' else int(c) for c in row] for row in board])

        
        self.size = 3
        size = self.size*self.size



        self.numbersRow = np.ones((size, size), dtype=int)
        self.numbersCol = np.ones((size, size), dtype=int)
        self.numbersChunk = np.ones((size, size), dtype=int)

        emptie_cells = []

        for i in range(size):
            for j in range(size):
                current_num = self.board[i][j]
                if (current_num != 0):
                    self.numbersRow[i][current_num-1] = 0
                    self.numbersCol[j][current_num-1] = 0
                    self.numbersChunk[(i//self.size)*self.size + j//self.size][current_num-1] = 0
                else:
                    emptie_cells.append((i,j))

        while emptie_cells:
            empty_cell_index = len(emptie_cells) - 1
            while empty_cell_index >= 0:
                i, j = emptie_cells[empty_cell_index]
                block_number = (i//self.size)*self.size + j//self.size
                union = self.numbersRow[i] + self.numbersCol[j] + self.numbersChunk[block_number]
                if np.count_nonzero(union == 3) == 1:
                    value = np.where(union == 3)[0][0]
                    self.board[i][j] = value + 1
                    self.numbersRow[i][value] = 0
                    self.numbersCol[j][value] = 0
                    self.numbersChunk[block_number][value] = 0
                    emptie_cells.pop(empty_cell_index)
                empty_cell_index -= 1

        print(self.board)


if __name__ == '__main__':
    solution = Solution()
    board = [["5","3",".",".","7",".",".",".","."],
             ["6",".",".","1","9","5",".",".","."],
             [".","9","8",".",".",".",".","6","."],
             ["8",".",".",".","6",".",".",".","3"],
             ["4",".",".","8",".","3",".",".","1"],
             ["7",".",".",".","2",".",".",".","6"],
             [".","6",".",".",".",".","2","8","."],
             [".",".",".","4","1","9",".",".","5"],
             [".",".",".",".","8",".",".","7","9"]]
    
    solution.solveSudoku(board)   


        

