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

        self.builder(board)
        length = len(self.empty_cells) -1 
        index = length

        while length >= 0:
            #take the index from the end 
            i,j = self.empty_cells[index]
            sector = self.getSectorNumber(i,j)

            temp_union = self.row_numbers[i] + self.col_numbers[j] +self.sector_numbers[sector]
            answer_value = -1 
            count = 0
            for k in range (0,self.full_len):
                if temp_union[k] == 3:
                    answer_value = k
                    count += 1

            if count == 1:
                # update board
                self.board[i][j] = answer_value + 1

                # update the matrixes
                self.row_numbers[i][answer_value] = 0
                self.col_numbers[j][answer_value] = 0   
                self.sector_numbers[sector][answer_value] = 0

                # update the empty cells
                self.empty_cells[index] = self.empty_cells[length]
                length -= 1
                
            index -=1 
            if index < 0:
                index = length    

    
        print(self.board)    

            

        return None

    """
        function that build the database for calculatinע and solving the problem
    """
    def builder(self , board:list[list[str]]) -> None:
        # reading the string and converting to the board 
        """!!!!!!!!!!!!!!!!!!"""
        self.board = np.array([[0 if c == '.' else int(c) for c in row] for row in board])
        """!!!!!!!!!!!!!!!!!!"""
        

        # building all the relevant matrixes 
        for i in range(self.full_len):
            for j in range(self.full_len):
                current_num = self.board[i][j]
                
                if current_num != 0 :
                    # cell contains a number -> update the matrixes
                    self.row_numbers[i][current_num-1] = 0
                    self.col_numbers[j][current_num -1 ] = 0 
                    sector = self.getSectorNumber(i,j)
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

    def getSectorNumber(self , i:int , j:int) -> int:
        return ((i//self.sector_len)*self.sector_len + j//self.sector_len)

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


        
