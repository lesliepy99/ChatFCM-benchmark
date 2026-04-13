module tb_chk_mrr_exclusion_during_write_leveling;

  logic        clk;
  logic        rst_n;
  logic [3:0]  MRR;
  logic [0:0]  MR2_OP_1;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_mrr_exclusion_during_write_leveling dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MRR           (MRR),
    .MR2_OP_1      (MR2_OP_1),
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
    MR2_OP_1      = 1'b0;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;
    #10;

    // Case 1: LEGAL — Write leveling disabled, MRR issued
    $display("[%0t] Case 1: WL disabled, MRR (legal)", $time);
    MR2_OP_1 = 1'b0; current_cmd = MRR; #10;
    current_cmd = 4'h0; #10;

    // Case 2: LEGAL — Write leveling enabled, no MRR
    $display("[%0t] Case 2: WL enabled, no MRR (legal)", $time);
    MR2_OP_1 = 1'b1; current_cmd = 4'h5; #10;
    current_cmd = 4'h0; #10;

    // Case 3: LEGAL — Write leveling disabled, non-MRR command
    $display("[%0t] Case 3: WL disabled, non-MRR cmd (legal)", $time);
    MR2_OP_1 = 1'b0; current_cmd = 4'h5; #10;
    current_cmd = 4'h0; #10;

    // Case 4: ILLEGAL — Write leveling enabled, MRR issued
    $display("[%0t] Case 4: WL enabled, MRR issued (ILLEGAL)", $time);
    MR2_OP_1 = 1'b1; current_cmd = MRR; #10;
    current_cmd = 4'h0; #10;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
