module tb_chk_bank_address_usage_bg_mode;

  logic        clk;
  logic        rst_n;
  logic [1:0]  MR3_OP_4_3;
  logic [3:0]  BA;
  logic [1:0]  BG;

  chk_bank_address_usage_bg_mode dut_ba (
    .clk        (clk),
    .rst_n      (rst_n),
    .MR3_OP_4_3 (MR3_OP_4_3),
    .BA         (BA)
  );

  chk_bank_group_address_usage_bg_mode dut_bg (
    .clk        (clk),
    .rst_n      (rst_n),
    .MR3_OP_4_3 (MR3_OP_4_3),
    .BG         (BG)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n      = 0;
    MR3_OP_4_3 = 2'b00;
    BA         = 4'h0;
    BG         = 2'b00;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — BG mode, BA=0 (legal), BG=00
    $display("[%0t] Case 1: BG mode, BA=0, BG=00 (legal)", $time);
    MR3_OP_4_3 = 2'b00; BA = 4'b0000; BG = 2'b00; #30;

    // Case 2: LEGAL — BG mode, BA=1 (legal), BG=11
    $display("[%0t] Case 2: BG mode, BA=1, BG=11 (legal)", $time);
    BA = 4'b0001; BG = 2'b11; #30;

    // Case 3: ILLEGAL — BG mode, BA=2 (out of range for BG)
    $display("[%0t] Case 3: BG mode, BA=2 (ILLEGAL)", $time);
    BA = 4'b0010; BG = 2'b00; #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
