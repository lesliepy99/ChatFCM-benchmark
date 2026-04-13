module tb_chk_zq_stop_reset_starts_calibration;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR28_OP_1;
  logic [3:0]  current_cmd;

  chk_zq_stop_reset_starts_calibration dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .MR28_OP_1   (MR28_OP_1),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    MR28_OP_1   = 1'b1;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — zq_stop reset (OP_1=0), calibration starts
    $display("[%0t] Case 1: MR28_OP_1=0 (zq_stop reset, calibration starts)", $time);
    MR28_OP_1 = 1'b0;
    #30;

    // Case 2: LEGAL — zq_stop set (OP_1=1), calibration halted
    $display("[%0t] Case 2: MR28_OP_1=1 (zq_stop set, calibration halted)", $time);
    MR28_OP_1 = 1'b1;
    #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
