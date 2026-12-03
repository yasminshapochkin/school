import numpy as np

class Solution:

    #dry variables
    full_len = 9
    sector_len = 3

    """
    matrixes: [index1][index2]
    iondex1 - what row/collum/sector it is
    index2 - what number it is 
    value - is it already in the row/collum/sector ?
    0 - yes
    1 - noo

    """
    
    row_numbers = np.ones((full_len , full_len), dtype=int)
    col_numbers = np.ones((full_len , full_len), dtype=int)
    sector_numbers = np.ones((full_len , full_len), dtype=int)
    board = np.zeros((full_len , full_len), dtype=int)

    #array that holds what cells are not filed yet 
    empty_cells = []


    """
        the function that folves the sudoku
    """
    def solveSudoku(self , board:list[list[str]]) -> None:
        return None

    """
        function that build the database for calculatin and solving the problem
    """
    def builder(self , board:list[list[str]]) -> None:
        # reading the string and converting to the board 
        self.board = np.array([[0 if c == '.' else int(c) for c in row] for row in board])

        # building all the relevant matrixes 
        for i in range(self.full_len):
            for j in range(self.full_len):
                current_num = self.board[i][j]
                
                if current_num != 0 :
                    # cell contains a number -> update the matrixes
                    self.row_numbers[i][current_num-1] = 0
                    self.col_numbers[j][current_num -1 ] = 0 
                    sector = ((i//self.sector_len)*self.sector_len + j//self.sector_len)
                    self.sector_numbers[sector][current_num -1] =0
                else:
                    # else -> update the empty cells array 
                    self.empty_cells.append((i,j))

        
                


    
    """
        function the makes sure the board is valid 
        1 - every thing is valid
        0 - something is invalid
    """
    def checker(self)-> int:
        return 1

