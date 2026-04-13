module tb_chk_refsb_allowed_in_fgr_mode;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR4_OP_4;
  logic [3:0]  REFsb;
  logic [3:0]  current_cmd;

  chk_refsb_allowed_in_fgr_mode dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .MR4_OP_4    (MR4_OP_4),
    .REFsb       (REFsb),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    MR4_OP_4    = 1'b0;
    REFsb       = 4'h1;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — FGR mode enabled, REFsb issued
    $display("[%0t] Case 1: MR4_OP_4=1 (FGR), REFsb issued (legal)", $time);
    MR4_OP_4 = 1'b1; current_cmd = REFsb; #30;
    current_cmd = 4'h0; #10;

    // Case 2: LEGAL — FGR mode disabled, no REFsb
    $display("[%0t] Case 2: MR4_OP_4=0 (Normal), no REFsb (legal)", $time);
    MR4_OP_4 = 1'b0; current_cmd = 4'h0; #30;

    // Case 3: ILLEGAL — FGR mode disabled, REFsb issued
    $display("[%0t] Case 3: MR4_OP_4=0 (Normal), REFsb issued (ILLEGAL)", $time);
    MR4_OP_4 = 1'b0; current_cmd = REFsb; #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
