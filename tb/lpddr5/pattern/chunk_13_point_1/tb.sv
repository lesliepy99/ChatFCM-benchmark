module tb_chk_rdc_prohibited_in_mode_2;

  logic        clk;
  logic        rst_n;
  logic [3:0]  RDC;
  logic [0:0]  MR13_OP_4;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_rdc_prohibited_in_mode_2 dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .RDC           (RDC),
    .MR13_OP_4     (MR13_OP_4),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    RDC           = 4'h2;
    MR13_OP_4     = 1'b0;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — RDC issued in mode 1 (MR13_OP_4=0)
    $display("[%0t] Case 1: MR13_OP_4=0, RDC issued (legal)", $time);
    MR13_OP_4   = 1'b0;
    current_cmd = RDC;
    #30;
    current_cmd = 4'h0;

    // Case 2: LEGAL — mode 2 active, no RDC
    $display("[%0t] Case 2: MR13_OP_4=1, no RDC (legal)", $time);
    MR13_OP_4   = 1'b1;
    current_cmd = 4'h0;
    #30;

    // Case 3: ILLEGAL — RDC issued while in mode 2 (MR13_OP_4=1)
    $display("[%0t] Case 3: MR13_OP_4=1, RDC issued (ILLEGAL)", $time);
    MR13_OP_4   = 1'b1;
    current_cmd = RDC;
    #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
