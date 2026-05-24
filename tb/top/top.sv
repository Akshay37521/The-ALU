`include "../interface/alu_if.sv"

`include "../transaction/alu_transaction.sv"
`include "../transaction/alu_transaction_edge.sv"
`include "../transaction/alu_transaction_targeted.sv"
`include "../transaction/alu_transaction_flag.sv"
`include "../transaction/alu_transaction_same.sv"

`include "../components/alu_generator.sv"
`include "../components/alu_driver.sv"
`include "../components/alu_monitor.sv"
`include "../components/alu_scoreboard.sv"
`include "../components/alu_coverage.sv"

`include "../test/test_alu.sv"

module top;

   alu_if intf();

   initial begin
      $dumpfile("dump.vcd");
      $dumpvars(0, top);
   end

   initial begin
      intf.clk=0;
      forever #5 intf.clk=~intf.clk;
   end

   alu_8bit dut(...);

   test_alu test(intf);

endmodule
