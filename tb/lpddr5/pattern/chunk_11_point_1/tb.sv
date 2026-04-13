module tb_chk_dmi_output_behavior_mode_restriction;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR0_OP_4;
  logic [0:0]  MR13_OP_4;

  chk_dmi_output_behavior_mode_restriction dut (
    .clk       (clk),
    .rst_n     (rst_n),
    .MR0_OP_4  (MR0_OP_4),
    .MR13_OP_4 (MR13_OP_4)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n     = 0;
    MR0_OP_4  = 1'b0;
    MR13_OP_4 = 1'b0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — device only supports mode1 (OP_4=0), MR13_OP_4=0 (mode1)
    $display("[%0t] Case 1: MR0_OP_4=0, MR13_OP_4=0 (legal)", $time);
    MR0_OP_4  = 1'b0;
    MR13_OP_4 = 1'b0;
    #30;

    // Case 2: ILLEGAL — device only supports mode1 (OP_4=0), MR13_OP_4=1 (mode2)
    $display("[%0t] Case 2: MR0_OP_4=0, MR13_OP_4=1 (illegal)", $time);
    MR0_OP_4  = 1'b0;
    MR13_OP_4 = 1'b1;
    #30;


    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
