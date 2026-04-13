module tb_chk_lpddr5_bank_mode_options;

  logic clk;
  logic rst_n;
  logic [1:0] MR8_OP_1_0;
  logic [1:0] MR3_OP_4_3;

  chk_lpddr5_bank_mode_options dut (
    .clk        (clk),
    .rst_n      (rst_n),
    .MR8_OP_1_0 (MR8_OP_1_0),
    .MR3_OP_4_3 (MR3_OP_4_3)
  );

  // Clock generation
  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n = 0;
    MR8_OP_1_0 = 2'b00;
    MR3_OP_4_3 = 2'b00;
    #20;
    rst_n = 1;

    // Case 1: LPDDR5 + BG mode (legal)
    MR8_OP_1_0 = 2'b00;
    MR3_OP_4_3 = 2'b00;
    #10;

    // Case 2: LPDDR5 + 8B mode (legal)
    MR3_OP_4_3 = 2'b01;
    #10;

    // Case 3: LPDDR5 + 16B mode (legal)
    MR3_OP_4_3 = 2'b10;
    #10;

    // Case 4: LPDDR5 + Reserved (violation!)
    MR3_OP_4_3 = 2'b11;
    #10;

    // Case 5: LPDDR5 + Reserved (violation!)
    MR3_OP_4_3 = 2'b11;
    #10;

    #50;
    $finish;
  end

endmodule