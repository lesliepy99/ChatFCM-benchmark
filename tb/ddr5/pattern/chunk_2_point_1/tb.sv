module tb_chk_burst_length_options;

  logic        clk;
  logic        rst_n;
  logic [1:0]  MR0_OP_1_0;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_burst_length_options dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR0_OP_1_0    (MR0_OP_1_0),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    MR0_OP_1_0    = 2'b00;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: BL16 (MR0 OP[1:0] = 00)
    $display("[%0t] Case 1: BL16 (MR0_OP_1_0=00)", $time);
    MR0_OP_1_0 = 2'b00;
    #20;

    // Case 2: BC8 OTF (MR0 OP[1:0] = 01)
    $display("[%0t] Case 2: BC8 OTF (MR0_OP_1_0=01)", $time);
    MR0_OP_1_0 = 2'b01;
    #20;

    // Case 3: BL32 optional (MR0 OP[1:0] = 10)
    $display("[%0t] Case 3: BL32 optional (MR0_OP_1_0=10)", $time);
    MR0_OP_1_0 = 2'b10;
    #20;

    // Case 4: BL32 OTF (MR0 OP[1:0] = 11)
    $display("[%0t] Case 4: BL32 OTF (MR0_OP_1_0=11)", $time);
    MR0_OP_1_0 = 2'b11;
    #20;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
