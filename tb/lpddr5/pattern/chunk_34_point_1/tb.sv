module tb_chk_read_link_ecc_rdcfe_mutual_exclusion;

  logic        clk;
  logic        rst_n;
  logic [1:0]  MR22_OP_7_6;
  logic [0:0]  MR21_OP_5;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_read_link_ecc_rdcfe_mutual_exclusion dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR22_OP_7_6   (MR22_OP_7_6),
    .MR21_OP_5     (MR21_OP_5),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    MR22_OP_7_6   = 2'b00;
    MR21_OP_5     = 1'b0;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — Read Link ECC enabled (MR22=01), RDCFE disabled (MR21_OP_5=0)
    $display("[%0t] Case 1: MR22_OP_7_6=01 (ECC on), MR21_OP_5=0 (RDCFE off) (legal)", $time);
    MR22_OP_7_6 = 2'b01; MR21_OP_5 = 1'b0; #30;

    // Case 2: LEGAL — Read Link ECC disabled (MR22=00), RDCFE enabled (MR21_OP_5=1)
    $display("[%0t] Case 2: MR22_OP_7_6=00 (ECC off), MR21_OP_5=1 (RDCFE on) (legal)", $time);
    MR22_OP_7_6 = 2'b00; MR21_OP_5 = 1'b1; #30;

    // Case 3: LEGAL — both disabled
    $display("[%0t] Case 3: MR22_OP_7_6=00, MR21_OP_5=0 (both off, legal)", $time);
    MR22_OP_7_6 = 2'b00; MR21_OP_5 = 1'b0; #30;

    // Case 4: ILLEGAL — both enabled simultaneously
    $display("[%0t] Case 4: MR22_OP_7_6=01 (ECC on), MR21_OP_5=1 (RDCFE on) (ILLEGAL)", $time);
    MR22_OP_7_6 = 2'b01; MR21_OP_5 = 1'b1; #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
