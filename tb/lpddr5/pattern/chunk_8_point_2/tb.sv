module tb_chk_zq_reset_resets_mr4_op5;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR28_OP_0;
  logic [0:0]  MR4_OP_5;
  logic [3:0]  current_cmd;

  chk_zq_reset_resets_mr4_op5 dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .MR28_OP_0   (MR28_OP_0),
    .MR4_OP_5    (MR4_OP_5),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    MR28_OP_0   = 1'b0;
    MR4_OP_5    = 1'b0;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — no ZQ Reset, MR4_OP_5 unchanged
    $display("[%0t] Case 1: no ZQ Reset cmd (legal)", $time);
    MR28_OP_0   = 1'b1;
    current_cmd = 4'h0;
    #30;

    // Case 2: LEGAL — ZQ Reset issued, mr4_op5_is_reset asserts on next cycle
    $display("[%0t] Case 2: ZQ Reset cmd issued (legal, mr4_op5_is_reset latches)", $time);
    MR28_OP_0   = 1'b1;
    current_cmd = 1'b1;  // matches zq_reset value
    #30;
    current_cmd = 4'h0;
    #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
