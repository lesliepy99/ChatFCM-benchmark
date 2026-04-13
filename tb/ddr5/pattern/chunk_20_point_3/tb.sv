module tb_chk_dm_disabled_wr_partial_high;

  logic        clk;
  logic        rst_n;
  logic [0:0]  WR_Partial;
  logic [0:0]  MR5_OP_5;

  chk_dm_disabled_wr_partial_high dut (
    .clk        (clk),
    .rst_n      (rst_n),
    .WR_Partial (WR_Partial),
    .MR5_OP_5   (MR5_OP_5)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n      = 0;
    WR_Partial = 1'b1;
    MR5_OP_5   = 1'b0;
    #20;
    rst_n = 1;
    #10;

    // Case 1: LEGAL — DM disabled (MR5_OP_5=0), WR_Partial=H
    $display("[%0t] Case 1: DM disabled, WR_Partial=H (legal)", $time);
    MR5_OP_5 = 1'b0; WR_Partial = 1'b1; #10;

    // Case 2: LEGAL — DM enabled (MR5_OP_5=1), WR_Partial=L
    $display("[%0t] Case 2: DM enabled, WR_Partial=L (legal)", $time);
    MR5_OP_5 = 1'b1; WR_Partial = 1'b0; #10;

    // Case 3: LEGAL — DM enabled (MR5_OP_5=1), WR_Partial=H
    $display("[%0t] Case 3: DM enabled, WR_Partial=H (legal)", $time);
    MR5_OP_5 = 1'b1; WR_Partial = 1'b1; #10;

    // Case 4: ILLEGAL — DM disabled (MR5_OP_5=0), WR_Partial=L
    $display("[%0t] Case 4: DM disabled, WR_Partial=L (ILLEGAL)", $time);
    MR5_OP_5 = 1'b0; WR_Partial = 1'b0; #10;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
