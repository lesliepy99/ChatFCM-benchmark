module tb_chk_read_link_ecc_dbi_rd_mutual_exclusion;

  logic        clk;
  logic        rst_n;
  logic [1:0]  MR22_OP_7_6;
  logic [0:0]  MR3_OP_7;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_read_link_ecc_dbi_rd_mutual_exclusion dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR22_OP_7_6   (MR22_OP_7_6),
    .MR3_OP_7      (MR3_OP_7),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    MR22_OP_7_6   = 2'b00;
    MR3_OP_7      = 1'b0;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — Read Link ECC enabled, DBI_RD disabled
    $display("[%0t] Case 1: MR22_OP_7_6=01 (ECC on), MR3_OP_7=0 (DBI off) (legal)", $time);
    MR22_OP_7_6 = 2'b01; MR3_OP_7 = 1'b0; #30;

    // Case 2: LEGAL — Read Link ECC disabled, DBI_RD enabled
    $display("[%0t] Case 2: MR22_OP_7_6=00 (ECC off), MR3_OP_7=1 (DBI on) (legal)", $time);
    MR22_OP_7_6 = 2'b00; MR3_OP_7 = 1'b1; #30;

    // Case 3: LEGAL — both disabled
    $display("[%0t] Case 3: MR22_OP_7_6=00, MR3_OP_7=0 (both off, legal)", $time);
    MR22_OP_7_6 = 2'b00; MR3_OP_7 = 1'b0; #30;

    // Case 4: ILLEGAL — both enabled simultaneously
    $display("[%0t] Case 4: MR22_OP_7_6=01 (ECC on), MR3_OP_7=1 (DBI on) (ILLEGAL)", $time);
    MR22_OP_7_6 = 2'b01; MR3_OP_7 = 1'b1; #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
