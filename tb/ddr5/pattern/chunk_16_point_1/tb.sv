module tb_chk_non_mrr_transactions_disallowed_in_rptm;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR2_OP_0;
  logic [3:0]  MRR;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_non_mrr_transactions_disallowed_in_rptm dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR2_OP_0      (MR2_OP_0),
    .MRR           (MRR),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    MRR = 4'h3;
  end

  initial begin
    rst_n         = 0;
    MR2_OP_0      = 1'b0;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;
    #10;

    // Case 1: LEGAL — RPTM disabled, non-MRR command (e.g. WR=4'h5)
    $display("[%0t] Case 1: RPTM disabled, non-MRR cmd (legal)", $time);
    MR2_OP_0 = 1'b0; current_cmd = 4'h5; #10;
    current_cmd = 4'h0; #10;

    // Case 2: LEGAL — RPTM disabled, MRR command
    $display("[%0t] Case 2: RPTM disabled, MRR (legal)", $time);
    MR2_OP_0 = 1'b0; current_cmd = MRR; #10;
    current_cmd = 4'h0; #10;

    // Case 3: LEGAL — RPTM enabled, MRR command
    $display("[%0t] Case 3: RPTM enabled, MRR (legal)", $time);
    MR2_OP_0 = 1'b1; current_cmd = MRR; #10;
 

    // Case 4: ILLEGAL — RPTM enabled, non-MRR command (WR)
    $display("[%0t] Case 4: RPTM enabled, non-MRR cmd (ILLEGAL)", $time);
    MR2_OP_0 = 1'b1; current_cmd = 4'h5; #10;


    // Case 5: ILLEGAL — RPTM enabled, another non-MRR command (RD=4'h6)
    $display("[%0t] Case 5: RPTM enabled, RD cmd (ILLEGAL)", $time);
    MR2_OP_0 = 1'b1; current_cmd = 4'h6; #10;


    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
