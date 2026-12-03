import numpy as np

class Solution:
    def solveSudoku(self, board: list[list[str]]) -> None:
        """
        Do not return anything, modify board in-place instead.
        """
        # initial string reading and conversion to numpy array
        self.board = np.array([[0 if c == '.' else int(c) for c in row] for row in board])
        # the full size (in this case 9)
        board_length = len(board) 
        # the size of the smaller chunks (in this case 3)
        size = int(board_length**0.5)

        # initialisation of the matrix 
        numbersRow = np.ones((board_length, board_length), dtype=int)
        numbersCol = np.ones((board_length, board_length), dtype=int)
        numbersChunk = np.ones((board_length, board_length), dtype=int)

        emptie_cells = []

        for i in range(board_length):
            for j in range(board_length):
                current_num = self.board[i][j]
                if (current_num != 0):
                    numbersRow[i][current_num-1] = 0
                    numbersCol[j][current_num-1] = 0
                    numbersChunk[(i//size)*size + j//size][current_num-1] = 0
                else:
                    emptie_cells.append((i,j))

        while emptie_cells:
            empty_cell_index = len(emptie_cells) - 1
            while empty_cell_index >= 0:
                i, j = emptie_cells[empty_cell_index]
                block_number = (i//size)*size + j//size
                union = numbersRow[i] + numbersCol[j] + numbersChunk[block_number]
                if np.count_nonzero(union == 3) == 1:
                    value = np.where(union == 3)[0][0]
                    self.board[i][j] = value + 1
                    numbersRow[i][value] = 0
                    numbersCol[j][value] = 0
                    numbersChunk[block_number][value] = 0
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


        

