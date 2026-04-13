module tb_chk_refresh_during_prac_testing;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR71_OP_5;
  logic [3:0]  REFab;
  logic [3:0]  REFpb;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_refresh_during_prac_testing dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR71_OP_5     (MR71_OP_5),
    .REFab         (REFab),
    .REFpb         (REFpb),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    MR71_OP_5     = 1'b0;
    REFab         = 4'h1;
    REFpb         = 4'h2;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — PRAC testing disabled, REFab issued
    $display("[%0t] Case 1: PRAC disabled, REFab (legal)", $time);
    MR71_OP_5 = 1'b0; current_cmd = REFab; #30;
    current_cmd = 4'h0; #10;

    // Case 2: LEGAL — PRAC testing enabled, no refresh
    $display("[%0t] Case 2: PRAC enabled, no refresh (legal)", $time);
    MR71_OP_5 = 1'b1; current_cmd = 4'h0; #30;

    // Case 3: ILLEGAL — PRAC testing enabled, REFab issued
    $display("[%0t] Case 3: PRAC enabled, REFab issued (ILLEGAL)", $time);
    MR71_OP_5 = 1'b1; current_cmd = REFab; #30;
    current_cmd = 4'h0; #10;

    // Case 4: ILLEGAL — PRAC testing enabled, REFpb issued
    $display("[%0t] Case 4: PRAC enabled, REFpb issued (ILLEGAL)", $time);
    MR71_OP_5 = 1'b1; current_cmd = REFpb; #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
