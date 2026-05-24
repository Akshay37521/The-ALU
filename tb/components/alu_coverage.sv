class alu_coverage;

    virtual alu_if vif;
    alu_transaction tx_h;   // handle updated before each sample

    covergroup alu_cg;

        // All 8 in-scope opcodes
        cp_opcode: coverpoint tx_h.opcode {
            bins ADD = {4'b0000};
            bins SUB = {4'b0001};
            bins AND = {4'b0010};
            bins OR  = {4'b0011};
            bins XOR = {4'b0100};
            bins NOT = {4'b0101};
            bins SHL = {4'b0110};
            bins SHR = {4'b0111};
        }

        
        cp_a_range: coverpoint tx_h.A {
            bins zero     = {8'h00};
            bins positive = {[8'h01 : 8'h7F]};
            bins negative = {[8'h80 : 8'hFE]};
            bins max      = {8'hFF};
        }

        
        cp_b_range: coverpoint tx_h.B {
            bins zero     = {8'h00};
            bins positive = {[8'h01 : 8'h7F]};
            bins negative = {[8'h80 : 8'hFE]};
            bins max      = {8'hFF};
        }

        
        cp_shift: coverpoint tx_h.shift_amt {
            bins zero = {3'b000};
            bins low  = {[3'b001 : 3'b011]};
            bins high = {[3'b100 : 3'b110]};
            bins max  = {3'b111};
        }

        
        cp_zero    : coverpoint tx_h.expected_zero;
        cp_carry   : coverpoint tx_h.expected_carry;
        cp_overflow: coverpoint tx_h.expected_overflow;
        cp_negative: coverpoint tx_h.expected_negative;

        // Cross coverage: opcode x A range (DVP Section 5: cx_op_a)
        cx_op_a: cross cp_opcode, cp_a_range;

    endgroup

    function new(virtual alu_if intf);
        this.vif = intf;
        alu_cg   = new();
    endfunction

    
    function void sample(alu_transaction tx);
        this.tx_h = tx;
        alu_cg.sample();
    endfunction

    function void report();
        real cov = alu_cg.get_coverage();
        $display("\n[COVERAGE] ");
        $display("[COVERAGE] Functional Coverage = %0.2f%%", cov);
        $display("[COVERAGE] cp_opcode   = %0.2f%%", alu_cg.cp_opcode.get_coverage());
        $display("[COVERAGE] cp_a_range  = %0.2f%%", alu_cg.cp_a_range.get_coverage());
        $display("[COVERAGE] cp_b_range  = %0.2f%%", alu_cg.cp_b_range.get_coverage());
        $display("[COVERAGE] cp_shift    = %0.2f%%", alu_cg.cp_shift.get_coverage());
        $display("[COVERAGE] cp_zero     = %0.2f%%", alu_cg.cp_zero.get_coverage());
        $display("[COVERAGE] cp_carry    = %0.2f%%", alu_cg.cp_carry.get_coverage());
        $display("[COVERAGE] cp_overflow = %0.2f%%", alu_cg.cp_overflow.get_coverage());
        $display("[COVERAGE] cp_negative = %0.2f%%", alu_cg.cp_negative.get_coverage());
        $display("[COVERAGE] cx_op_a     = %0.2f%%", alu_cg.cx_op_a.get_coverage());
        if (cov >= 90.0)
            $display("[COVERAGE] TARGET MET (>=90%%) —  OK");
        else
            $display("[COVERAGE] TARGET NOT MET (<90%%) — ADD MORE TESTS");
        $display("[COVERAGE] \n");
    endfunction

endclass

