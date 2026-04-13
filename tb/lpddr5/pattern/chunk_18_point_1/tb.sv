module tb_chk_write32_requires_bg_or_16b_mode;

  logic        clk;
  logic        rst_n;
  logic [3:0]  Write32;
  logic [1:0]  MR3_OP_4_3;
  logic [3:0]  current_cmd;

  chk_write32_requires_bg_or_16b_mode dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .Write32     (Write32),
    .MR3_OP_4_3  (MR3_OP_4_3),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    Write32     = 4'h1;
    MR3_OP_4_3  = 2'b00;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — Write32 in BG mode (MR3_OP_4_3=2'b00)
    $display("[%0t] Case 1: Write32, bank_mode=BG (legal)", $time);
    MR3_OP_4_3  = 2'b00;
    current_cmd = Write32;
    #30;
    current_cmd = 4'h0;

    // Case 2: LEGAL — Write32 in 16B mode (MR3_OP_4_3=2'b10)
    $display("[%0t] Case 2: Write32, bank_mode=16B (legal)", $time);
    MR3_OP_4_3  = 2'b10;
    current_cmd = Write32;
    #30;
    current_cmd = 4'h0;

    // Case 3: ILLEGAL — Write32 in 8B mode (MR3_OP_4_3=2'b01)
    $display("[%0t] Case 3: Write32, bank_mode=8B (ILLEGAL)", $time);
    MR3_OP_4_3  = 2'b01;
    current_cmd = Write32;
    #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
