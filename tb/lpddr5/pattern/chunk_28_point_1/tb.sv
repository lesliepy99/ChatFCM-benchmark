module tb_chk_masked_write_illegal_when_dm_disabled;

  logic        clk;
  logic        rst_n;
  logic [3:0]  MWR;
  logic [0:0]  MR13_OP_5;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_masked_write_illegal_when_dm_disabled dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MWR           (MWR),
    .MR13_OP_5     (MR13_OP_5),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    MWR           = 4'h1;
    MR13_OP_5     = 1'b0;  // DM enabled
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — MWR issued, DM enabled (MR13_OP_5=0)
    $display("[%0t] Case 1: MWR issued, DM enabled (legal)", $time);
    MR13_OP_5   = 1'b0;
    current_cmd = MWR;
    #30;
    current_cmd = 4'h0;

    // Case 2: LEGAL — DM disabled, no MWR
    $display("[%0t] Case 2: DM disabled, no MWR (legal)", $time);
    MR13_OP_5   = 1'b1;
    current_cmd = 4'h0;
    #30;

    // Case 3: ILLEGAL — MWR issued while DM disabled (MR13_OP_5=1)
    $display("[%0t] Case 3: MWR issued, DM disabled (ILLEGAL)", $time);
    MR13_OP_5   = 1'b1;
    current_cmd = MWR;
    #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
