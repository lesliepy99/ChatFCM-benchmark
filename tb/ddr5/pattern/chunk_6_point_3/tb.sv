module tb_chk_consecutive_activate_limit;

  logic        clk;
  logic        rst_n;
  logic [3:0]  ACT;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_consecutive_activate_limit dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .ACT           (ACT),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  // tFAW=32 — max 4 ACTs within 32 cycles
  initial begin
    rst_n         = 0;
    ACT           = 4'h1;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — 2nd ACT within tFAW window (distance <= 32)
    $display("[%0t] Case 1: ACT at cycle 10, ACT at cycle 20 (distance=10, legal)", $time);
    current_cycle = 32'd10;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd20;
    #90;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0; #10;

    // Case 2: LEGAL — ACT exactly at tFAW=32
    $display("[%0t] Case 2: ACT at cycle 100, ACT at cycle 132 (distance=32, legal)", $time);
    current_cycle = 32'd100;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd132;
    #310;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0; #10;

    // Case 3: ILLEGAL — ACT 33 cycles after previous (distance=33 > tFAW=32)
    $display("[%0t] Case 3: ACT at cycle 200, ACT at cycle 233 (distance=33, ILLEGAL)", $time);
    current_cycle = 32'd200;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd233;
    #320;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
