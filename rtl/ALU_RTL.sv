
module alu_8bit (
    input  [7:0]  A,
    input  [7:0]  B,
    input  [3:0]  opcode,        // 4-bit (v1.2 update)
    input  [2:0]  shift_amt,     // 3-bit: 0-7 only
    output reg [7:0] result,
    output reg       zero,
    output reg       carry,
    output reg       overflow,
    output reg       negative
);

    // Opcodes (in-scope: 0-7)
    localparam ADD = 4'b0000;
    localparam SUB = 4'b0001;
    localparam AND = 4'b0010;
    localparam OR  = 4'b0011;
    localparam XOR = 4'b0100;
    localparam NOT = 4'b0101;
    localparam SHL = 4'b0110;
    localparam SHR = 4'b0111;

    always @(*) begin
        // Default (safe output for X-state opcode - TC018)
        result   = 8'h00;
        carry    = 1'b0;
        overflow = 1'b0;
        zero     = 1'b0;
        negative = 1'b0;

        case (opcode)
            ADD: begin
                {carry, result} = A + B;
                overflow = (A[7] == B[7]) && (result[7] != A[7]);
                zero     = (result == 8'h00);
                negative = result[7];
            end
            
            SUB: begin
                {carry, result} = A - B;  // carry=1 means borrow happened
                overflow = (A[7] != B[7]) && (result[7] != A[7]);
                zero     = (result == 8'h00);
                negative = result[7];
            end
            
            AND: begin
                result   = A & B;
                zero     = (result == 8'h00);
                negative = result[7];
            end
            
            OR: begin
                result   = A | B;
                zero     = (result == 8'h00);
                negative = result[7];
            end
            
            XOR: begin
                result   = A ^ B;
                zero     = (result == 8'h00);
                negative = result[7];
            end
            
            NOT: begin
                result   = ~A;           // B is ignored (TC019)
                zero     = (result == 8'h00);
                negative = result[7];
            end
            
            SHL: begin
                result   = A << shift_amt;
                carry    = (shift_amt > 0) ? A[8 - shift_amt] : 1'b0;
                zero     = (result == 8'h00);
                negative = result[7];
            end
            
            SHR: begin
                result   = A >> shift_amt;
                carry    = (shift_amt > 0) ? A[shift_amt - 1] : 1'b0;
                zero     = (result == 8'h00);
                negative = result[7];
            end
            
            default: begin
                // TC018: X-state opcode → all zeros, no X/Z
                result   = 8'h00;
                carry    = 1'b0;
                overflow = 1'b0;
                zero     = 1'b0;
                negative = 1'b0;
            end
        endcase
    end
endmodule
