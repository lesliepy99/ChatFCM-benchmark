module tb_chk_zq_stop_enabled_in_background_calibration;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR28_OP_1;
  logic [0:0]  MR28_OP_5;

  chk_zq_stop_enabled_in_background_calibration dut (
    .clk       (clk),
    .rst_n     (rst_n),
    .MR28_OP_1 (MR28_OP_1),
    .MR28_OP_5 (MR28_OP_5)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n      = 0;
    // MR28_OP_1  = 1'b0;
    // MR28_OP_5  = 1'b0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — Background calibration (OP_5=0) with zq_stop enabled (OP_1=1)
    $display("[%0t] Case 1: MR28_OP_5=0, MR28_OP_1=1 (legal)", $time);
    MR28_OP_5 = 1'b0;
    MR28_OP_1 = 1'b1;
    #30;

    // Case 2: ILLEGAL — Background calibration (OP_5=0) with zq_stop disabled (OP_1=0)
    $display("[%0t] Case 2: MR28_OP_5=0, MR28_OP_1=0 (ILLEGAL)", $time);
    MR28_OP_5 = 1'b0;
    MR28_OP_1 = 1'b0;
    #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

  

endmodule