module tb_chk_burst_length_write_pattern_mode;

  logic        clk;
  logic        rst_n;
  logic [3:0]  WRP;
  logic [1:0]  MR0_OP_1_0;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_burst_length_write_pattern_mode dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .WRP           (WRP),
    .MR0_OP_1_0    (MR0_OP_1_0),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    WRP = 4'h1;
  end

  initial begin
    rst_n         = 0;
    MR0_OP_1_0    = 2'b00;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;
    #10;

    // Case 1: LEGAL — WRP with BL16 (MR0_OP_1_0 = 2'b00)
    $display("[%0t] Case 1: WRP, MR0_OP_1_0=BL16 (legal)", $time);
    MR0_OP_1_0 = 2'b00; current_cmd = WRP; #10;
    current_cmd = 4'h0; #10;

    // Case 2: LEGAL — WRP with BL32 (MR0_OP_1_0 = 2'b10)
    $display("[%0t] Case 2: WRP, MR0_OP_1_0=BL32 (legal)", $time);
    MR0_OP_1_0 = 2'b10; current_cmd = WRP; #10;
    current_cmd = 4'h0; #10;

    // Case 3: LEGAL — non-WRP cmd with OTF mode (condition not triggered)
    $display("[%0t] Case 3: non-WRP, MR0_OP_1_0=BC8_OTF (legal, not WRP)", $time);
    MR0_OP_1_0 = 2'b01; current_cmd = 4'h5; #10;
    current_cmd = 4'h0; #10;

    // Case 4: ILLEGAL — WRP with BC8 OTF (MR0_OP_1_0 = 2'b01)
    $display("[%0t] Case 4: WRP, MR0_OP_1_0=BC8_OTF (ILLEGAL)", $time);
    MR0_OP_1_0 = 2'b01; current_cmd = WRP; #10;
    current_cmd = 4'h0; #10;

    // Case 5: ILLEGAL — WRP with BL32 OTF (MR0_OP_1_0 = 2'b11)
    $display("[%0t] Case 5: WRP, MR0_OP_1_0=BL32_OTF (ILLEGAL)", $time);
    MR0_OP_1_0 = 2'b11; current_cmd = WRP; #10;
    current_cmd = 4'h0; #10;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
