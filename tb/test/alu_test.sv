program test_alu(alu_if intf);

    mailbox #(alu_transaction) gen2drv;
    mailbox #(alu_transaction) gen2scb;
    mailbox #(alu_transaction) mon2scb;

    alu_generator  gen;
    alu_driver     drv;
    alu_monitor    mon;
    alu_scoreboard scb;
    alu_coverage   cov;   

    int packets_sent = 0;

    function string opcode_str(logic [3:0] op);
        case (op)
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

    task drive_directed(input logic [7:0] a_val,
                        input logic [7:0] b_val,
                        input logic [3:0] op_val,
                        input logic [2:0] sh_val);
        alu_transaction tx;
        tx           = new();
        tx.A         = a_val;
        tx.B         = b_val;
        tx.opcode    = op_val;
        tx.shift_amt = sh_val;
        tx.compute_expected();

        @(intf.drv_cb);
        intf.drv_cb.A         <= tx.A;
        intf.drv_cb.B         <= tx.B;
        intf.drv_cb.opcode    <= tx.opcode;
        intf.drv_cb.shift_amt <= tx.shift_amt;
        #2;

        tx.result   = intf.result;
        tx.zero     = intf.zero;
        tx.carry    = intf.carry;
        tx.overflow = intf.overflow;
        tx.negative = intf.negative;

        if (scb.compare(tx)) begin
            scb.pass_count++;
            $display("[DIRECTED-PASS] %s(A=0x%0h,B=0x%0h,sh=%0d) result=0x%0h z=%b c=%b o=%b n=%b",
                      tx.opcode_name(), tx.A, tx.B, tx.shift_amt,
                      tx.result, tx.zero, tx.carry, tx.overflow, tx.negative);
        end else begin
            scb.fail_count++;
            $display("[DIRECTED-FAIL] %s(A=0x%0h,B=0x%0h,sh=%0d)",
                      tx.opcode_name(), tx.A, tx.B, tx.shift_amt);
            $display("  EXP: result=0x%0h z=%b c=%b o=%b n=%b",
                      tx.expected_result,   tx.expected_zero,
                      tx.expected_carry,    tx.expected_overflow,
                      tx.expected_negative);
            $display("  ACT: result=0x%0h z=%b c=%b o=%b n=%b",
                      tx.result, tx.zero, tx.carry, tx.overflow, tx.negative);
        end
        scb.total_count++;
        packets_sent++;
    endtask

    task test_tc018();
        $display("\n[TC018] X-state opcode test (force/release)");
        @(intf.drv_cb);
        intf.drv_cb.A      <= 8'hAA;
        intf.drv_cb.B      <= 8'h55;
        intf.drv_cb.shift_amt <= 3'd2;
        force intf.opcode  =  4'bx;
        #2;

        
        if ((intf.result   === 8'h00) &&
            (intf.zero     === 1'b0)  &&
            (intf.carry    === 1'b0)  &&
            (intf.overflow === 1'b0)  &&
            (intf.negative === 1'b0)) begin
            scb.pass_count++;
            $display("[DIRECTED-PASS] TC018 | X-state opcode → all outputs zero, no X/Z");
        end else begin
            scb.fail_count++;
            $display("[DIRECTED-FAIL] TC018 | X-state opcode output not safe");
            $display("  ACT: result=0x%0h z=%b c=%b o=%b n=%b",
                      intf.result, intf.zero, intf.carry,
                      intf.overflow, intf.negative);
        end
        release intf.opcode;
        scb.total_count++;
        packets_sent++;
    endtask

    task run_rand001(int count);
        alu_transaction tx;
        repeat(count) begin
            tx = new();
            if (!tx.randomize())
                $fatal(1, "[ERROR] RAND-001 randomization failed!");
            cov.sample(tx);
            gen.send(tx);
            packets_sent++;
        end
    endtask

    
    task run_rand002(int count);
        alu_transaction_edge tx;
        repeat(count) begin
            tx = new();
            if (!tx.randomize())
                $fatal(1, "[ERROR] RAND-002 randomization failed!");
            cov.sample(tx);
            gen.send(tx);
            packets_sent++;
        end
    endtask

    task run_rand003(int count_per_opcode);
        alu_transaction_targeted tx;
        logic [3:0] opcodes[8];
        opcodes[0] = 4'b0000;
        opcodes[1] = 4'b0001;
        opcodes[2] = 4'b0010;
        opcodes[3] = 4'b0011;
        opcodes[4] = 4'b0100;
        opcodes[5] = 4'b0101;
        opcodes[6] = 4'b0110;
        opcodes[7] = 4'b0111;

        foreach (opcodes[i]) begin
            $display("[RAND-003] %0d transactions | opcode=%s",
                      count_per_opcode, opcode_str(opcodes[i]));
            repeat(count_per_opcode) begin
                tx = new(opcodes[i]);
                if (!tx.randomize())
                    $fatal(1, "[ERROR] RAND-003 failed on opcode %0d", i);
                cov.sample(tx);
                gen.send(tx);
                packets_sent++;
            end
        end
    endtask

    task run_rand004(int count);
        alu_transaction_flag tx;
        repeat(count) begin
            tx = new();
            if (!tx.randomize())
                $fatal(1, "[ERROR] RAND-004 randomization failed!");
            cov.sample(tx);
            gen.send(tx);
            packets_sent++;
        end
    endtask

    task run_rand005(int count);
        alu_transaction_same tx;
        repeat(count) begin
            tx = new();
            if (!tx.randomize())
                $fatal(1, "[ERROR] RAND-005 randomization failed!");
            cov.sample(tx);
            gen.send(tx);
            packets_sent++;
        end
    endtask

    task run_rand006(int count);
        alu_transaction tx1;
        alu_transaction tx2;

        repeat(count) begin
            // Transaction 1: ADD with carry+zero likely
            // 0xFF + 0x01 = guaranteed carry and zero
            tx1           = new();
            tx1.A         = 8'hFF;
            tx1.B         = 8'h01;
            tx1.opcode    = 4'b0000; // ADD
            tx1.shift_amt = 3'd0;
            tx1.compute_expected();
            cov.sample(tx1);
            gen.send(tx1);
            packets_sent++;

            // Transaction 2: AND with random non-zero values
            // Must clear carry and zero from previous op
            tx2           = new();
            if (!tx2.randomize() with {
                opcode == 4'b0010;    // AND
                A inside {[8'h01:8'hFE]};
                B inside {[8'h01:8'hFE]};
            })
                $fatal(1, "[ERROR] RAND-006 randomization failed!");
            cov.sample(tx2);
            gen.send(tx2);
            packets_sent++;
        end
    endtask

    task wait_for_scoreboard(int timeout_cycles);
        fork : watchdog
            begin
                wait(scb.total_count == packets_sent);
            end
            begin
                repeat(timeout_cycles) @(intf.mon_cb);
                $display("[TIMEOUT] Scoreboard stuck at %0d/%0d",
                          scb.total_count, packets_sent);
            end
        join_any
        disable watchdog;
    endtask

    initial begin

        // Phase 1: Create components
        gen2drv = new();
        gen2scb = new();
        mon2scb = new();

        gen = new(gen2drv, gen2scb);
        drv = new(gen2drv, intf);
        mon = new(mon2scb, intf);   // mon.active=0 by default
        scb = new(gen2scb, mon2scb);
        cov = new(intf);

        fork
            drv.run();
            mon.run();
            scb.run();
        join_none

        scb.reset_counts();
        packets_sent = 0;

        drive_directed(8'h00, 8'h00, 4'b0000, 3'd0); // TC001: ADD zero+zero
        drive_directed(8'hFF, 8'h01, 4'b0000, 3'd0); // TC002: ADD carry+zero
        drive_directed(8'h7F, 8'h01, 4'b0000, 3'd0); // TC003: ADD signed overflow
        drive_directed(8'h05, 8'h05, 4'b0001, 3'd0); // TC004: SUB equal operands
        drive_directed(8'h00, 8'h01, 4'b0001, 3'd0); // TC005: SUB borrow from zero
        drive_directed(8'hFF, 8'h00, 4'b0010, 3'd0); // TC006: AND with zero
        drive_directed(8'h00, 8'hFF, 4'b0011, 3'd0); // TC007: OR with 0xFF
        drive_directed(8'h80, 8'h00, 4'b0110, 3'd1); // TC008: SHL MSB out
        drive_directed(8'hFF, 8'h00, 4'b0101, 3'd0); // TC009: NOT all-ones
        drive_directed(8'h00, 8'h00, 4'b0101, 3'd0); // TC010: NOT all-zeros
        drive_directed(8'h55, 8'h55, 4'b0001, 3'd0); // TC011: SUB same operands
        drive_directed(8'hFF, 8'hFF, 4'b0100, 3'd0); // TC012: XOR same operands
        drive_directed(8'hAB, 8'hAB, 4'b0010, 3'd0); // TC013: AND same operands
        drive_directed(8'h40, 8'h40, 4'b0000, 3'd0); // TC014: ADD same overflow
        drive_directed(8'h01, 8'h00, 4'b0111, 3'd1); // TC015: SHR LSB out
        drive_directed(8'hAB, 8'h00, 4'b0110, 3'd0); // TC016: SHL by zero
        drive_directed(8'hFF, 8'h00, 4'b0110, 3'd7); // TC017: SHL by max amt
        test_tc018();                                  // TC018: X-state opcode
        drive_directed(8'hAA, 8'h00, 4'b0101, 3'd0); // TC019 P1: NOT B=0x00
        drive_directed(8'hAA, 8'hFF, 4'b0101, 3'd0); // TC019 P2: NOT B=0xFF
        drive_directed(8'hFF, 8'h01, 4'b0000, 3'd0); // TC020 P1: ADD sets flags
        drive_directed(8'h0F, 8'h0F, 4'b0010, 3'd0); // TC020 P2: AND clears flags

        $display("[PHASE-3] Directed complete | Pass=%0d | Fail=%0d | Total=%0d",
                  scb.pass_count, scb.fail_count, scb.total_count);

        
        if (scb.fail_count > 0) begin
            $display("[ABORT] Directed tests failed. Fix RTL before random phases.");
            $finish;
        end

        $display("\n[PHASE-4] == RAND-001: 10,000 FULLY RANDOM ==");
        scb.reset_counts();
        packets_sent = 0;
        mon.active   = 1;   // enable monitor for all random phases

        run_rand001(10000);
      wait_for_scoreboard(10001);
        scb.report("RAND-001 (10,000 fully random)");

        $display("\n[PHASE-5] == RAND-002: 5,000 EDGE-WEIGHTED ==");
        scb.reset_counts();
        packets_sent = 0;

        run_rand002(5000);
        wait_for_scoreboard(5001);
        scb.report("RAND-002 (5,000 edge-weighted)");

        $display("\n[PHASE-6] == RAND-003: 1,000 PER OPCODE ==");
        scb.reset_counts();
        packets_sent = 0;

        run_rand003(1000);
      wait_for_scoreboard(8001);
        scb.report("RAND-003 (1,000 per opcode = 8,000 total)");

        $display("\n[PHASE-7] == RAND-004: 2,000 FLAG HUNTING ==");
        scb.reset_counts();
        packets_sent = 0;

        run_rand004(2000);
      wait_for_scoreboard(2001);
        scb.report("RAND-004 (2,000 flag hunting)");

        $display("\n[PHASE-8] == RAND-005: 1,000 SAME OPERAND ==");
        scb.reset_counts();
        packets_sent = 0;

        run_rand005(1000);
      wait_for_scoreboard(1001);
        scb.report("RAND-005 (1,000 same operand A=B)");

        $display("\n[PHASE-9] == RAND-006: 500 SEQUENTIAL PAIRS ==");
        scb.reset_counts();
        packets_sent = 0;

      run_rand006(2000);   
      wait_for_scoreboard(2001);
        scb.report("RAND-006 clear ");

        cov.report();

        $display("\n[SIGN-OFF] ========================================");
        $display(" All phases complete.");
        $display(" Check coverage report above.");
        $display(" DVP targets: Functional>=90%%, Code>=95%%");
        $display(" Code coverage: run Questa with -coverage flag");
        
        $finish;
    end

endprogram
