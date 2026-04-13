module tb_chk_bank_address_usage_8b_mode;

  logic        clk;
  logic        rst_n;
  logic [1:0]  MR3_OP_4_3;
  logic [3:0]  BA;

  chk_bank_address_usage_8b_mode dut (
    .clk        (clk),
    .rst_n      (rst_n),
    .MR3_OP_4_3 (MR3_OP_4_3),
    .BA         (BA)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    MR3_OP_4_3  = 2'b01;
    BA          = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — 8B mode, BA=000 (bank 0)
    $display("[%0t] Case 1: 8B mode, BA=3'b000 (legal)", $time);
    MR3_OP_4_3 = 2'b01; BA = 4'b0000; #30;

    // Case 2: LEGAL — 8B mode, BA=001 (bank 1)
    $display("[%0t] Case 2: 8B mode, BA=3'b001 (legal)", $time);
    BA = 4'b0001; #30;

    // Case 3: LEGAL — 8B mode, BA=010 (bank 2)
    $display("[%0t] Case 3: 8B mode, BA=3'b010 (legal)", $time);
    BA = 4'b0010; #30;

    // Case 4: ILLEGAL — 8B mode, BA=011 (bank 3, out of range)
    $display("[%0t] Case 4: 8B mode, BA=3'b011 (ILLEGAL)", $time);
    BA = 4'b0011; #30;


    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
