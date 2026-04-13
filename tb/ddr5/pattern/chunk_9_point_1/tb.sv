module tb_chk_refresh_operation_modes;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR4_OP_4;
  logic [3:0]  REFab;
  logic [3:0]  REFsb;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_refresh_operation_modes dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR4_OP_4      (MR4_OP_4),
    .REFab         (REFab),
    .REFsb         (REFsb),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    // MR4_OP_4      = 1'b0;
    // REFab         = 4'h1;
    // REFsb         = 4'h2;
    // current_cmd   = 4'h0;
    // current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — Normal Refresh mode (MR4_OP_4=0), REFab issued
    $display("[%0t] Case 1: Normal Refresh mode, REFab (legal)", $time);
    MR4_OP_4 = 1'b0; current_cmd = REFab; #30;
    current_cmd = 4'h0; #10;

    // Case 2: LEGAL — Fine Granularity Refresh mode (MR4_OP_4=1), REFab issued
    $display("[%0t] Case 2: Fine Granularity mode, REFab (legal)", $time);
    MR4_OP_4 = 1'b1; current_cmd = REFab; #30;
    current_cmd = 4'h0; #10;

    // Case 3: LEGAL — Normal Refresh mode, REFsb issued (no constraint in this checker)
    $display("[%0t] Case 3: Normal Refresh mode, REFsb (legal)", $time);
    MR4_OP_4 = 1'b0; current_cmd = REFsb; #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
