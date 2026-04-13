module tb_chk_read_postamble_settings;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR8_OP_6;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_read_postamble_settings dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR8_OP_6      (MR8_OP_6),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    MR8_OP_6      = 1'b0;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;
    #10;

    // Case 1: Read Postamble = 0.5tCK (MR8_OP_6 = 0)
    $display("[%0t] Case 1: MR8_OP_6=0 (0.5tCK)", $time);
    MR8_OP_6 = 1'b0; #10;

    // Case 2: Read Postamble = 1.5tCK (MR8_OP_6 = 1)
    $display("[%0t] Case 2: MR8_OP_6=1 (1.5tCK)", $time);
    MR8_OP_6 = 1'b1; #10;

    // Toggle a few more times to ensure both bins are well-covered
    MR8_OP_6 = 1'b0; #10;
    MR8_OP_6 = 1'b1; #10;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
