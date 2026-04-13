module tb_chk_rdqs_pre_amble_length_and_type;

  logic        clk;
  logic        rst_n;
  logic [1:0]  MR10_OP_5_4;
  logic [0:0]  MR10_OP_1;

  chk_rdqs_pre_amble_length_and_type dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .MR10_OP_5_4 (MR10_OP_5_4),
    .MR10_OP_1   (MR10_OP_1)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n        = 0;
    MR10_OP_5_4  = 2'b00;
    MR10_OP_1    = 1'b0;
    #20;
    rst_n = 1;

    // MR10_OP_1=0: length/type determined by MR10_OP_5_4
    // Case 1: OP_1=0, OP_5_4=00 (Static 4tWCK Toggle 0, default)
    $display("[%0t] Case 1: OP_1=0, OP_5_4=2'b00 (legal)", $time);
    MR10_OP_1 = 1'b0; MR10_OP_5_4 = 2'b00; #30;

    // Case 2: OP_1=0, OP_5_4=01 (Static 2tWCK Toggle 2tWCK)
    $display("[%0t] Case 2: OP_1=0, OP_5_4=2'b01 (legal)", $time);
    MR10_OP_5_4 = 2'b01; #30;

    // Case 3: OP_1=0, OP_5_4=10 (Static 0 Toggle 4tWCK)
    $display("[%0t] Case 3: OP_1=0, OP_5_4=2'b10 (legal)", $time);
    MR10_OP_5_4 = 2'b10; #30;

    // Case 4: OP_1=0, OP_5_4=11 (Static tRDQS_PRE Toggle 4tWCK)
    $display("[%0t] Case 4: OP_1=0, OP_5_4=2'b11 (legal)", $time);
    MR10_OP_5_4 = 2'b11; #30;

    // MR10_OP_1=1: ignore OP_5_4, use Static tRDQS_PRE+2tWCK Toggle 2tWCK
    // Case 5: OP_1=1, OP_5_4=00
    $display("[%0t] Case 5: OP_1=1, OP_5_4=2'b00 (legal, OP_5_4 ignored)", $time);
    MR10_OP_1 = 1'b1; MR10_OP_5_4 = 2'b00; #30;

    // Case 6: OP_1=1, OP_5_4=11
    $display("[%0t] Case 6: OP_1=1, OP_5_4=2'b11 (legal, OP_5_4 ignored)", $time);
    MR10_OP_5_4 = 2'b11; #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
