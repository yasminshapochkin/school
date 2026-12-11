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
            answer_value = -1 
            count = 0
            candidets = [] 
            for k in range (0,self.full_len):
                if temp_union[k] == 3:
                    candidets.append(k)
                    answer_value = k
                    count += 1

            
            if count > 1:
                
                for tt in candidets:
                    c = 0
                    for y in range(9):
                        #check the row
                        temp_sector = self.getSectorNumber(i,y)
                        if self.row_numbers[i][tt] + self.col_numbers[y][tt] + self.sector_numbers[temp_sector][tt]== 3 and self.board[i][y] == 0:
                            # the num can be here 
                            c+=1
                            o_i ,o_j = i,y
                    if c == 1 :
                        position = self.empty_cells.index((o_i,o_j),0,length+1)
                        self.place( o_i, o_j , tt , self.getSectorNumber(o_i,o_j) , position , length)
                        progress = True
                        length-=1
                        

                for ttt in candidets:
                    cc = 0
                    
                    for yy in range(9):
                        
                    #check the col
                        temp_sector = self.getSectorNumber(yy,j)
                        if self.row_numbers[yy][ttt] + self.col_numbers[j][ttt] + self.sector_numbers[temp_sector][ttt]== 3 and self.board[yy][j] == 0:
                        # the num can be here 
                            cc+=1
                            o_ii ,o_jj = yy,j
                    if cc == 1 :
                        position = self.empty_cells.index(( o_ii ,o_jj),0,length+1)
                        self.place( o_ii ,o_jj , ttt , self.getSectorNumber( o_ii ,o_jj) , position , length)
                        progress = True
                        length-=1



                r,c = (i//3)*3 , (j//3)*3
                for t in range(9):
                    options = 0
                    op_i, op_j = 0,0
                    for nn in range(r,r+3):
                        for hh in range(c,c+3):
                            if self.row_numbers[nn][t]+ self.col_numbers[hh][t] + self.sector_numbers[sector][t]==3 and self.board[nn][hh] ==0:
                                options += 1
                                op_i, op_j = nn,hh
                    if options == 1 :
                        position = self.empty_cells.index((op_i,op_j),0,length+1)
                        self.place( op_i, op_j , t , sector , position , length)
                        progress = True
                        length-=1

            if count == 1:
                self.place( i , j ,answer_value , sector , index , length)
                length -= 1
                progress = True

            index -=1 
            if index > length:
                index = length + 1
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
        self.row_numbers[i][answer_value]=0
        self.col_numbers[j][answer_value]=0  
        self.sector_numbers[sector][answer_value] =0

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
                    self.row_numbers[i][current_num-1]  =0
                    self.col_numbers[j][current_num -1 ]  =0
                    sector = self.getSectorNumber(i,j)
                    self.sector_numbers[sector][current_num -1] =0
                else:
                    # else -> update the empty cells array 
                    self.empty_cells.append((i,j))

            
    def validate():
        return 0 

    def getSectorNumber(self , i:int , j:int) -> int:
        return ((i//self.sector_len)*self.sector_len + j//self.sector_len)

if __name__ == '__main__':
    
    solution = Solution()
    board =         [[".",".","9","8",".",".",".",".","."],
                     ["4",".","2",".",".","5",".",".","."],
                     [".","8",".",".","7",".",".",".","2"],
                     [".","2",".","5",".",".",".",".","6"],
                     [".",".",".",".",".","9","3","1","."],
                     [".",".",".",".","4",".","5",".","."],
                     ["9",".",".","4","2",".",".","6","."],
                     [".","7",".",".",".",".","2",".","."],
                     [".",".","3",".",".",".",".",".","7"]]

    """
    board =     [["6",".",".","8","1",".",".",".","4"],
                 [".",".","7",".",".",".","2",".","."],
                 ["1",".","2",".","3",".",".","8","9"],
                 [".",".",".","6","7","8",".",".","2"],
                 [".",".",".",".",".",".",".",".","."],
                 ["7",".",".","2","4","3",".",".","."],
                 [".","1",".",".","2",".","4",".","6"],
                 [".",".","4",".",".",".","9",".","."],
                 ["2",".",".",".","8","9",".",".","5"]]"""
    """
    board = [["5","3",".",".","7",".",".",".","."],
             ["6",".",".",".","9","5",".",".","."],
             [".","9",".",".",".",".",".","6","."],
             ["8",".",".",".","6",".",".",".","3"],
             ["4",".",".","8",".","3",".",".","."],
             ["7",".",".",".","2",".",".",".","6"],
             [".","6",".",".",".",".","2","8","."],
             [".",".",".","4",".","9",".",".","5"],
             [".",".",".",".","8",".",".","7","9"]]"""
    
    solution.solveSudoku(board)   


        
