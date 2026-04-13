module tb_chk_zq_reset_resets_mr28_op1;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR28_OP_0;
  logic [0:0]  MR28_OP_1;
  logic [3:0]  current_cmd;

  chk_zq_reset_resets_mr28_op1 dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .MR28_OP_0   (MR28_OP_0),
    .MR28_OP_1   (MR28_OP_1),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    MR28_OP_0   = 1'b0;
    MR28_OP_1   = 1'b0;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — ZQ Reset issued, MR28_OP_1 already reset (0)
    $display("[%0t] Case 1: ZQ Reset cmd, MR28_OP_1=0 (legal)", $time);
    MR28_OP_0   = 1'b1;  // ZQ_Reset
    MR28_OP_1   = 1'b0;
    current_cmd = 1'b1;  // matches zq_reset value
    #30;

    // Case 2: LEGAL — no ZQ Reset, MR28_OP_1 can be anything
    $display("[%0t] Case 2: no ZQ Reset cmd, MR28_OP_1=1 (legal)", $time);
    MR28_OP_0   = 1'b1;
    MR28_OP_1   = 1'b1;
    current_cmd = 4'h0;
    #30;

    // Case 3: ILLEGAL — ZQ Reset issued but MR28_OP_1 not reset
    $display("[%0t] Case 3: ZQ Reset cmd, MR28_OP_1=1 (ILLEGAL)", $time);
    MR28_OP_0   = 1'b1;
    MR28_OP_1   = 1'b1;
    current_cmd = 1'b1;
    #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
