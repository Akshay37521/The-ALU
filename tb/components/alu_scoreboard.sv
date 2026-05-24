class alu_scoreboard;

    mailbox #(alu_transaction) gen2scb;
    mailbox #(alu_transaction) mon2scb;

    int pass_count;
    int fail_count;
    int total_count;

    
    int fail_result;
    int fail_zero;
    int fail_carry;
    int fail_overflow;
    int fail_negative;

    // Per-opcode counters
    int fail_by_opcode[8];
    int pass_by_opcode[8];

    function new(mailbox #(alu_transaction) g2s,
                 mailbox #(alu_transaction) m2s);
        this.gen2scb = g2s;
        this.mon2scb = m2s;
        reset_counts();
    endfunction

    function void reset_counts();
        pass_count    = 0;
        fail_count    = 0;
        total_count   = 0;
        fail_result   = 0;
        fail_zero     = 0;
        fail_carry    = 0;
        fail_overflow = 0;
        fail_negative = 0;
        foreach (fail_by_opcode[i]) fail_by_opcode[i] = 0;
        foreach (pass_by_opcode[i]) pass_by_opcode[i] = 0;
    endfunction

    
    function bit compare(alu_transaction tx);
        return (
            (tx.expected_result   === tx.result)   &&
            (tx.expected_zero     === tx.zero)     &&
            (tx.expected_carry    === tx.carry)    &&
            (tx.expected_overflow === tx.overflow) &&
            (tx.expected_negative === tx.negative)
        );
    endfunction

    
    function bit compare_exp_act(alu_transaction exp,
                                  alu_transaction act);
        bit pass = 1;
        if (exp.expected_result   !== act.result)   begin fail_result++;   pass = 0; end
        if (exp.expected_zero     !== act.zero)     begin fail_zero++;     pass = 0; end
        if (exp.expected_carry    !== act.carry)    begin fail_carry++;    pass = 0; end
        if (exp.expected_overflow !== act.overflow) begin fail_overflow++; pass = 0; end
        if (exp.expected_negative !== act.negative) begin fail_negative++; pass = 0; end
        if (pass) pass_by_opcode[exp.opcode]++;
        else      fail_by_opcode[exp.opcode]++;
        return pass;
    endfunction

    
    task run();
        alu_transaction exp_tx;
        alu_transaction act_tx;
        forever begin
            gen2scb.get(exp_tx);
            mon2scb.get(act_tx);
            total_count++;
            if (compare_exp_act(exp_tx, act_tx)) begin
                pass_count++;
            end else begin
                fail_count++;
                $display("[RAND-FAIL] Tx=%0d | %s(A=0x%0h,B=0x%0h,sh=%0d)",
                         total_count, exp_tx.opcode_name(),
                         exp_tx.A, exp_tx.B, exp_tx.shift_amt);
                $display("  EXP: result=0x%0h z=%b c=%b o=%b n=%b",
                         exp_tx.expected_result, exp_tx.expected_zero,
                         exp_tx.expected_carry,  exp_tx.expected_overflow,
                         exp_tx.expected_negative);
                $display("  ACT: result=0x%0h z=%b c=%b o=%b n=%b",
                         act_tx.result,   act_tx.zero,
                         act_tx.carry,    act_tx.overflow,
                         act_tx.negative);
            end
        end
    endtask

    function void report(string phase_name);
        $display("\n[SCB-REPORT] %s", phase_name);
        $display("[SCB-REPORT] Total    : %0d", total_count);
        $display("[SCB-REPORT] Pass     : %0d", pass_count);
        $display("[SCB-REPORT] Fail     : %0d", fail_count);
        $display("\n[PASS-BY-OPCODE]");
        $display("  ADD(0) : %0d", pass_by_opcode[0]);
        $display("  SUB(1) : %0d", pass_by_opcode[1]);
        $display("  AND(2) : %0d", pass_by_opcode[2]);
        $display("  OR (3) : %0d", pass_by_opcode[3]);
        $display("  XOR(4) : %0d", pass_by_opcode[4]);
        $display("  NOT(5) : %0d", pass_by_opcode[5]);
        $display("  SHL(6) : %0d", pass_by_opcode[6]);
        $display("  SHR(7) : %0d", pass_by_opcode[7]);
        if (fail_count > 0) begin
            $display("\n[FAIL-BREAKDOWN] Per field:");
            $display("  Wrong result   : %0d", fail_result);
            $display("  Wrong zero     : %0d", fail_zero);
            $display("  Wrong carry    : %0d", fail_carry);
            $display("  Wrong overflow : %0d", fail_overflow);
            $display("  Wrong negative : %0d", fail_negative);
            $display("\n[FAIL-BY-OPCODE]");
            $display("  ADD(0) : %0d", fail_by_opcode[0]);
            $display("  SUB(1) : %0d", fail_by_opcode[1]);
            $display("  AND(2) : %0d", fail_by_opcode[2]);
            $display("  OR (3) : %0d", fail_by_opcode[3]);
            $display("  XOR(4) : %0d", fail_by_opcode[4]);
            $display("  NOT(5) : %0d", fail_by_opcode[5]);
            $display("  SHL(6) : %0d", fail_by_opcode[6]);
            $display("  SHR(7) : %0d", fail_by_opcode[7]);
        end
        if (fail_count == 0)
            $display("\n[SCB-REPORT] ALL TESTS PASSED");
        else
            $display("\n[SCB-REPORT] TESTS FAILED");
        $display("[SCB-REPORT] \n");
    endfunction

endclass

