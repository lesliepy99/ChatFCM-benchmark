module tb_chk_bank_address_usage_16b_mode;

  logic        clk;
  logic        rst_n;
  logic [1:0]  MR3_OP_4_3;
  logic [3:0]  BA;

  chk_bank_address_usage_16b_mode dut (
    .clk        (clk),
    .rst_n      (rst_n),
    .MR3_OP_4_3 (MR3_OP_4_3),
    .BA         (BA)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n      = 0;
    // MR3_OP_4_3 = 2'b10;
    // BA         = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — 16B mode, BA=0000
    $display("[%0t] Case 1: 16B mode, BA=4'b0000 (legal)", $time);
    MR3_OP_4_3 = 2'b10; BA = 4'b0000; #30;

    // Case 2: LEGAL — 16B mode, BA=0011 (bank 3)
    $display("[%0t] Case 2: 16B mode, BA=4'b0011 (legal)", $time);
    BA = 4'b0011; #30;

    // Case 3: ILLEGAL — 16B mode, BA=0100 (bank 4, out of range)
    $display("[%0t] Case 3: 16B mode, BA=4'b0100 (ILLEGAL)", $time);
    BA = 4'b0100; #30;

    // Case 4: LEGAL — not 16B mode (8B), BA=0100 unconstrained
    $display("[%0t] Case 4: 8B mode, BA=4'b0100 (legal)", $time);
    MR3_OP_4_3 = 2'b01; BA = 4'b0100; #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
