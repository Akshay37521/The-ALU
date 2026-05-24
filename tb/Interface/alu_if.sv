interface alu_if;
    logic        clk;
    logic [7:0]  A;
    logic [7:0]  B;
    logic [3:0]  opcode;
    logic [2:0]  shift_amt;
    logic [7:0]  result;
    logic        zero;
    logic        carry;
    logic        overflow;
    logic        negative;

    // Handshake event:
    // Driver fires after inputs driven + #2 settle time.
    // Monitor waits on this — guarantees 1-to-1 alignment.
    event drv_done;

    clocking drv_cb @(posedge clk);
        output A, B, opcode, shift_amt;
    endclocking

    clocking mon_cb @(posedge clk);
        input result, zero, carry, overflow, negative;
    endclocking
endinterface

