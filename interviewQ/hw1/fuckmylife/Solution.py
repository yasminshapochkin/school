class Solution:
        
    def convert(self, s: str, numRows: int) -> str:
        """ validation of the inputs : """
        if s is None:
            return ""
        if len(s) > 1000:
            return s
        if numRows <= 0 or numRows > 1000:
            return ""
        if numRows == 1 or numRows >= len(s):
            return s 

        """ actual code:  """
        # eatch rows veriable will represent a row in the zigzag
        rows = []
        for i in range(numRows):
            rows.append("")

        row = 0
        step_direction = 1 

        for char in s :
            # adding the char
            rows[row] += char
            # changing directions
            if row == 0:
                step_direction = 1
            elif row == numRows -1:
                step_direction = -1
            row += step_direction

        return  "".join(rows)

