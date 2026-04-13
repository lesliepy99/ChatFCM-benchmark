module tb_chk_enter_continuous_burst_mode;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR25_OP_3;
  logic [3:0]  current_cmd;

  chk_enter_continuous_burst_mode dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .MR25_OP_3   (MR25_OP_3),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;

    #20;
    rst_n = 1;

    // Case 1: LEGAL — MR25_OP_3=1 set, continuous burst mode activates next cycle
    $display("[%0t] Case 1: MR25_OP_3=1 (enter CBM, legal)", $time);
    MR25_OP_3 = 1'b1; #30;

    // Case 2: LEGAL — MR25_OP_3=0, mode not active
    $display("[%0t] Case 2: MR25_OP_3=0 (CBM inactive, legal)", $time);
    MR25_OP_3 = 1'b0; #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
