module tb_chk_command_based_calibration_selection;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR28_OP_5;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_command_based_calibration_selection dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR28_OP_5     (MR28_OP_5),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    MR28_OP_5     = 1'b0;
    current_cmd   = 4'b0000;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: MR28_OP_5 = 0 (Background ZQ Calibration)
    $display("[%0t] Case 1: MR28_OP_5 = 0", $time);
    MR28_OP_5 = 1'b0;
    #30;

    // Case 2: MR28_OP_5 = 1 (Command Based ZQ Calibration)
    $display("[%0t] Case 2: MR28_OP_5 = 1", $time);
    MR28_OP_5 = 1'b1;
    #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end



endmodule