module tb_chk_wr_partial_low_with_dm_n;

  logic        clk;
  logic        rst_n;
  logic [0:0]  WR_Partial;
  logic [3:0]  WR;
  logic        DM_n;
  logic [3:0]  current_cmd;

  chk_wr_partial_low_with_dm_n dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .WR_Partial  (WR_Partial),
    .WR          (WR),
    .DM_n        (DM_n),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    WR = 4'h1;
  end

  initial begin
    rst_n       = 0;
    WR_Partial  = 1'b0;
    DM_n        = 1'b1;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;
    #10;

    // Case 1: LEGAL — WR with WR_Partial=L and DM_n=H (DM_n used)
    $display("[%0t] Case 1: WR, WR_Partial=L, DM_n=H (legal)", $time);
    WR_Partial = 1'b0; DM_n = 1'b1; current_cmd = WR; #10;
    current_cmd = 4'h0; #10;

    // Case 2: LEGAL — WR with WR_Partial=H (condition not triggered)
    $display("[%0t] Case 2: WR, WR_Partial=H, DM_n=L (legal, condition not triggered)", $time);
    WR_Partial = 1'b1; DM_n = 1'b0; current_cmd = WR; #10;
    current_cmd = 4'h0; #10;

    // Case 3: LEGAL — non-WR cmd with WR_Partial=L (condition not triggered)
    $display("[%0t] Case 3: non-WR, WR_Partial=L, DM_n=L (legal, not a WR)", $time);
    WR_Partial = 1'b0; DM_n = 1'b0; current_cmd = 4'h5; #10;
    current_cmd = 4'h0; #10;

    // Case 4: ILLEGAL — WR with WR_Partial=L and DM_n=L (DM_n not used)
    $display("[%0t] Case 4: WR, WR_Partial=L, DM_n=L (ILLEGAL)", $time);
    WR_Partial = 1'b0; DM_n = 1'b0; current_cmd = WR; #10;
    current_cmd = 4'h0; #10;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
