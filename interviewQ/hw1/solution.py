import numpy as np

class Solution:


    """
    matrixes: [index1][index2]
    iondex1 - what row/collum/sector it is
    index2 - what number it is 
    value - is it already in the row/collum/sector ?
    0 - yes
    1 - noo

    """
    

    """
        the function that folves the sudoku
    """
    def solveSudoku(self , board:list[list[str]]) -> None:

        self.full_len = 9
        self.sector_len = 3

        self.row_numbers = np.ones((self.full_len , self.full_len), dtype=int)
        self.col_numbers = np.ones((self.full_len , self.full_len), dtype=int)
        self.sector_numbers = np.ones((self.full_len , self.full_len), dtype=int)
        self.board = np.zeros((self.full_len , self.full_len), dtype=int)

        #array that holds what cells are not filed yet 
        self.empty_cells = []


        self.builder(board)
        length = len(self.empty_cells) -1 
        index = length
        progress = False

        while length >= 0:
            #take the index from the end 
            i,j = self.empty_cells[index]
            sector = self.getSectorNumber(i,j)

            #checking to see if there is a one number option for this preticiular cell
            temp_union = self.row_numbers[i] + self.col_numbers[j] + self.sector_numbers[sector]
            if i == 7 and j == 1 :
                print(temp_union)
            answer_value = -1 
            count = 0
            for k in range (0,self.full_len):
                if temp_union[k] == 3:
                    answer_value = k
                    count += 1

            if count == 1:
                self.place( i , j ,answer_value , sector , index , length)
                length -= 1
                progress = True

            index -=1 
            if index < 0:
                if progress == False : 
                    print("i guessed!!")
                   # print(self.board) 
                    self.place( i , j ,answer_value , sector , index+1 , length)
                    #print(self.board) 
                    length -= 1
                    
                index = length 
                progress = False
 
        
        print(self.board)    

            
    def place(self , i , j ,answer_value , sector , index , length):
        # update board
        self.board[i][j] = answer_value + 1

        # update the matrixes
        self.row_numbers[i][answer_value] -= 1
        self.col_numbers[j][answer_value] -= 1  
        self.sector_numbers[sector][answer_value] -= 1

        # update the empty cells
        self.empty_cells[index] = self.empty_cells[length]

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
                    self.row_numbers[i][current_num-1] -= 1
                    self.col_numbers[j][current_num -1 ] -= 1 
                    sector = self.getSectorNumber(i,j)
                    self.sector_numbers[sector][current_num -1] -= 1
                else:
                    # else -> update the empty cells array 
                    self.empty_cells.append((i,j))

            
    def validate():
        return 0 

    def getSectorNumber(self , i:int , j:int) -> int:
        return ((i//self.sector_len)*self.sector_len + j//self.sector_len)

if __name__ == '__main__':
    
    solution = Solution()
    board = [["5","3",".",".","7",".",".",".","."],
             ["6",".",".",".","9","5",".",".","."],
             [".","9","8",".",".",".",".","6","."],
             ["8",".",".",".","6",".",".",".","3"],
             ["4",".",".","8",".","3",".",".","."],
             ["7",".",".",".","2",".",".",".","6"],
             [".","6",".",".",".",".","2","8","."],
             [".",".",".","4",".",".",".",".","5"],
             [".",".",".",".","8",".",".","7","9"]]
    
    solution.solveSudoku(board)   


        
