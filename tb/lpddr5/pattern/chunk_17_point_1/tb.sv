module tb_chk_activate_1_before_activate_2;

  logic        clk;
  logic        rst_n;
  logic [3:0]  ACT_1;
  logic [3:0]  ACT_2;
  logic [3:0]  current_cmd;

  chk_activate_1_before_activate_2 dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .ACT_1       (ACT_1),
    .ACT_2       (ACT_2),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    ACT_1       = 4'h1;
    ACT_2       = 4'h2;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — ACT_1 issued then ACT_2
    $display("[%0t] Case 1: ACT_1 then ACT_2 (legal)", $time);
    current_cmd = ACT_1;
    #10;
    current_cmd = ACT_2;
    #30;
    current_cmd = 4'h0;
    #10;

    // Case 2: ILLEGAL — ACT_2 issued without prior ACT_1
    $display("[%0t] Case 2: ACT_2 without prior ACT_1 (ILLEGAL)", $time);
    rst_n = 0;
    #10;
    rst_n = 1;
    #10;
    current_cmd = ACT_2;
    #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
