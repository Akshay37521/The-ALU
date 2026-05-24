class alu_transaction;

    rand logic [7:0] A;
    rand logic [7:0] B;
    rand logic [3:0] opcode;
    rand logic [2:0] shift_amt;

    
    logic [7:0] expected_result;
    logic       expected_zero;
    logic       expected_carry;
    logic       expected_overflow;
    logic       expected_negative;

    
    logic [7:0] result;
    logic       zero;
    logic       carry;
    logic       overflow;
    logic       negative;

    // DVP constraint: opcode 0-7 only
    constraint c_opcode { opcode    inside {[4'b0000 : 4'b0111]}; }
    constraint c_shift  { shift_amt inside {[3'b000  : 3'b111 ]}; }

    function string opcode_name();
        case (opcode)
            4'b0000: return "ADD";
            4'b0001: return "SUB";
            4'b0010: return "AND";
            4'b0011: return "OR";
            4'b0100: return "XOR";
            4'b0101: return "NOT";
            4'b0110: return "SHL";
            4'b0111: return "SHR";
            default: return "UNKNOWN";
        endcase
    endfunction

    
    function void compute_expected();
        logic [8:0] temp;
        case (opcode)
            4'b0000: begin // ADD
                temp              = {1'b0, A} + {1'b0, B};
                expected_result   = temp[7:0];
                expected_carry    = temp[8];
                expected_overflow = (A[7] == B[7]) && (expected_result[7] != A[7]);
            end
            4'b0001: begin // SUB
                temp              = {1'b0, A} - {1'b0, B};
                expected_result   = temp[7:0];
                expected_carry    = (A < B);
                expected_overflow = (A[7] != B[7]) && (expected_result[7] != A[7]);
            end
            4'b0010: begin // AND
                expected_result   = A & B;
                expected_carry    = 1'b0;
                expected_overflow = 1'b0;
            end
            4'b0011: begin // OR
                expected_result   = A | B;
                expected_carry    = 1'b0;
                expected_overflow = 1'b0;
            end
            4'b0100: begin // XOR
                expected_result   = A ^ B;
                expected_carry    = 1'b0;
                expected_overflow = 1'b0;
            end
            4'b0101: begin // NOT
                expected_result   = ~A;
                expected_carry    = 1'b0;
                expected_overflow = 1'b0;
            end
            4'b0110: begin // SHL
                expected_result   = A << shift_amt;
                expected_carry    = (shift_amt > 0) ? A[8 - shift_amt] : 1'b0;
                expected_overflow = 1'b0;
            end
            4'b0111: begin // SHR
                expected_result   = A >> shift_amt;
                expected_carry    = (shift_amt > 0) ? A[shift_amt - 1] : 1'b0;
                expected_overflow = 1'b0;
            end
            default: begin
                expected_result   = 8'h00;
                expected_carry    = 1'b0;
                expected_overflow = 1'b0;
            end
        endcase
        expected_zero     = (expected_result == 8'h00);
        expected_negative = expected_result[7];
    endfunction

    function void post_randomize();
        compute_expected();
    endfunction

endclass

