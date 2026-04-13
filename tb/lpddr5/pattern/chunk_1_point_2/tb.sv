module tb_chk_lpddr5x_bank_mode_options;

  logic clk;
  logic rst_n;
  logic [1:0] MR8_OP_1_0;
  logic [1:0] MR3_OP_4_3;

  chk_lpddr5x_bank_mode_options dut (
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


    // =============================================
    // LPDDR5X type A (MR8 = 01)
    // =============================================

    // Case 1: LPDDR5X_A + BG mode (legal)
    MR8_OP_1_0 = 2'b01;
    MR3_OP_4_3 = 2'b00;
    $display("[%0t] Case 4: LPDDR5X_A + BG mode (legal)", $time);
    #20;

    // Case 2: LPDDR5X_A + 8B mode (ILLEGAL)
    MR8_OP_1_0 = 2'b01;
    MR3_OP_4_3 = 2'b01;
    $display("[%0t] Case 5: LPDDR5X_A + 8B mode (ILLEGAL)", $time);
    #20;

    // Case 3: LPDDR5X_A + 16B mode (legal)
    MR8_OP_1_0 = 2'b01;
    MR3_OP_4_3 = 2'b10;
    $display("[%0t] Case 6: LPDDR5X_A + 16B mode (legal)", $time);
    #20;

    // =============================================
    // LPDDR5X type B (MR8 = 10)
    // =============================================

    // Case 4: LPDDR5X_B + BG mode (legal)
    MR8_OP_1_0 = 2'b10;
    MR3_OP_4_3 = 2'b00;
    $display("[%0t] Case 7: LPDDR5X_B + BG mode (legal)", $time);
    #20;

    // Case 5: LPDDR5X_B + 8B mode (ILLEGAL)
    MR8_OP_1_0 = 2'b10;
    MR3_OP_4_3 = 2'b01;
    $display("[%0t] Case 8: LPDDR5X_B + 8B mode (ILLEGAL)", $time);
    #20;

    // Case 6: LPDDR5X_B + 16B mode (legal)
    MR8_OP_1_0 = 2'b10;
    MR3_OP_4_3 = 2'b10;
    $display("[%0t] Case 9: LPDDR5X_B + 16B mode (legal)", $time);
    #20;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

  

endmodule