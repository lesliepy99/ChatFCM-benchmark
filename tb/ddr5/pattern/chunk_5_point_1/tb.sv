module tb_chk_read_preamble_settings;

  logic        clk;
  logic        rst_n;
  logic [2:0]  MR8_OP_2_0;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_read_preamble_settings dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR8_OP_2_0    (MR8_OP_2_0),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    MR8_OP_2_0    = 3'b000;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — 1tCK 10 Pattern
    $display("[%0t] Case 1: MR8_OP_2_0=3'b000 (1tCK, legal)", $time);
    MR8_OP_2_0 = 3'b000; #30;

    // Case 2: LEGAL — 2tCK 0010 Pattern
    $display("[%0t] Case 2: MR8_OP_2_0=3'b001 (2tCK 0010, legal)", $time);
    MR8_OP_2_0 = 3'b001; #30;

    // Case 3: LEGAL — 2tCK 1110 Pattern (DDR4 Style)
    $display("[%0t] Case 3: MR8_OP_2_0=3'b010 (2tCK 1110 DDR4, legal)", $time);
    MR8_OP_2_0 = 3'b010; #30;

    // Case 4: LEGAL — 3tCK 000010 Pattern
    $display("[%0t] Case 4: MR8_OP_2_0=3'b011 (3tCK, legal)", $time);
    MR8_OP_2_0 = 3'b011; #30;

    // Case 5: LEGAL — 4tCK 00001010 Pattern
    $display("[%0t] Case 5: MR8_OP_2_0=3'b100 (4tCK, legal)", $time);
    MR8_OP_2_0 = 3'b100; #30;

    // Case 6: ILLEGAL — Reserved 101B
    $display("[%0t] Case 6: MR8_OP_2_0=3'b101 (Reserved, ILLEGAL)", $time);
    MR8_OP_2_0 = 3'b101; #30;

    // Case 7: ILLEGAL — Reserved 110B
    $display("[%0t] Case 7: MR8_OP_2_0=3'b110 (Reserved, ILLEGAL)", $time);
    MR8_OP_2_0 = 3'b110; #30;

    // Case 8: ILLEGAL — Reserved 111B
    $display("[%0t] Case 8: MR8_OP_2_0=3'b111 (Reserved, ILLEGAL)", $time);
    MR8_OP_2_0 = 3'b111; #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
