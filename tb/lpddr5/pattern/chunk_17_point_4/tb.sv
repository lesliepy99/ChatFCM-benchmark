module tb_chk_activate_2_before_next_activate_1;

  logic        clk;
  logic        rst_n;
  logic [3:0]  ACT_1;
  logic [3:0]  ACT_2;
  logic [3:0]  current_cmd;

  chk_activate_2_before_next_activate_1 dut (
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

    // Case 1: LEGAL — ACT_1, ACT_2, then another ACT_1
    $display("[%0t] Case 1: ACT_1 -> ACT_2 -> ACT_1 (legal)", $time);
    current_cmd = ACT_1; #10;
    current_cmd = ACT_2; #10;
    current_cmd = ACT_1; #10;
    current_cmd = 4'h0;  #20;

    // Case 2: ILLEGAL — ACT_1 followed immediately by another ACT_1 (no ACT_2 in between)
    $display("[%0t] Case 2: ACT_1 -> ACT_1 without ACT_2 (ILLEGAL)", $time);
    current_cmd = ACT_2; #10;  // reset state: act_2_before_next_act_1 = 1
    current_cmd = ACT_1; #10;
    current_cmd = ACT_1; #10;  // second ACT_1 without ACT_2
    current_cmd = 4'h0;  #20;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
