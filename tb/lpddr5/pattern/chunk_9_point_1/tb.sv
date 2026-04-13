module tb_chk_cbt_mode_selection;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR13_OP_6;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_cbt_mode_selection dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR13_OP_6     (MR13_OP_6),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — CBT Training Mode 1 (OP_6=0)
    $display("[%0t] Case 1: MR13_OP_6=0 (CBT Training Mode 1, legal)", $time);
    MR13_OP_6 = 1'b0;
    #30;

    // Case 2: LEGAL — CBT Training Mode 2 (OP_6=1)
    $display("[%0t] Case 2: MR13_OP_6=1 (CBT Training Mode 2, legal)", $time);
    MR13_OP_6 = 1'b1;
    #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
