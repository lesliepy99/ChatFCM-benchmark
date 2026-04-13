module tb_chk_mbist_enable_target_logical_rank;

  logic        clk;
  logic        rst_n;
  logic        MRW;
  logic        MR23_OP_4;
  logic [3:0]  MR14_OP_3_0;
  logic        CID;
  logic [3:0]  current_cmd;

  chk_mbist_enable_target_logical_rank dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MRW           (MRW),
    .MR23_OP_4     (MR23_OP_4),
    .MR14_OP_3_0   (MR14_OP_3_0),
    .CID           (CID),
    .current_cmd   (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    MRW           = 1'b1;
    MR23_OP_4     = 1'b0;
    MR14_OP_3_0   = 4'h0;
    CID           = 1'b0;
    current_cmd   = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — MBIST enabled, CID matches target rank
    $display("[%0t] Case 1: MBIST enabled, CID matches MR14_OP_3_0 (legal)", $time);
    MR23_OP_4   = 1'b1;
    MR14_OP_3_0 = 4'h1;
    CID         = 1'b1;
    current_cmd = MRW;
    #20;
    current_cmd = 4'h0;
    #20;

    // Case 2: LEGAL — MBIST disabled, CID does not matter
    $display("[%0t] Case 2: MBIST disabled (legal)", $time);
    MR23_OP_4   = 1'b0;
    MR14_OP_3_0 = 4'h1;
    CID         = 1'b0;
    current_cmd = MRW;
    #20;
    current_cmd = 4'h0;
    #20;

    // Case 3: ILLEGAL — MBIST enabled, CID does not match target rank
    $display("[%0t] Case 3: MBIST enabled, CID mismatch (ILLEGAL)", $time);
    MR23_OP_4   = 1'b1;
    MR14_OP_3_0 = 4'h1;
    CID         = 1'b0;
    current_cmd = MRW;
    #20;
    current_cmd = 4'h0;
    #20;


    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
