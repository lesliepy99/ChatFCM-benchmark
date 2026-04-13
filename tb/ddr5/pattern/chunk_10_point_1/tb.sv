module tb_chk_precharge_before_refab;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR4_OP_4;
  logic [3:0]  REFab;
  logic [3:0]  PREpb;
  logic [3:0]  PREab;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_precharge_before_refab dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR4_OP_4      (MR4_OP_4),
    .REFab         (REFab),
    .PREpb         (PREpb),
    .PREab         (PREab),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  // tRP=12
  initial begin
    rst_n         = 0;
    MR4_OP_4      = 1'b0;
    REFab         = 4'h1;
    PREpb         = 4'h2;
    PREab         = 4'h3;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — PREab then REFab 13 cycles later (distance=13 >= tRP=12)
    $display("[%0t] Case 1: PREab at cycle 10, REFab at cycle 23 (distance=13, legal)", $time);
    current_cycle = 32'd10;
    current_cmd   = PREab; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd23;
    #120;
    current_cmd   = REFab; #10;
    current_cmd   = 4'h0; #10;

    // Case 2: LEGAL — PREab then REFab exactly at tRP=12
    $display("[%0t] Case 2: PREab at cycle 100, REFab at cycle 112 (distance=12, legal)", $time);
    current_cycle = 32'd100;
    current_cmd   = PREab; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd112;
    #110;
    current_cmd   = REFab; #10;
    current_cmd   = 4'h0; #10;

    // Case 3: ILLEGAL — PREab then REFab only 5 cycles later (distance=5 < tRP=12)
    $display("[%0t] Case 3: PREab at cycle 200, REFab at cycle 205 (distance=5, ILLEGAL)", $time);
    current_cycle = 32'd200;
    current_cmd   = PREab; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd205;
    #40;
    current_cmd   = REFab; #10;
    current_cmd   = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
