module tb_chk_masked_write_tccdmw_constraint;

  logic        clk;
  logic        rst_n;
  logic [3:0]  MWR;
  logic [1:0]  MR3_OP_4_3;
  logic [1:0]  BG;
  logic [3:0]  BA;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_masked_write_tccdmw_constraint dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MWR           (MWR),
    .MR3_OP_4_3    (MR3_OP_4_3),
    .BG            (BG),
    .BA            (BA),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  // tCCDMW=4 (default parameter)
  initial begin
    rst_n         = 0;
    MWR           = 4'h1;
    MR3_OP_4_3    = 2'b00;  // BG mode
    BG            = 2'b00;
    BA            = 4'h0;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — BG mode, MWR to BG=00/BA=0, then MWR to same bank after 5 cycles (>=tCCDMW=4)
    $display("[%0t] Case 1: BG mode, MWR at cycle 10, MWR at cycle 15 (distance=5, legal)", $time);
    MR3_OP_4_3    = 2'b00;
    BG = 2'b00; BA = 4'h0;
    current_cycle = 32'd10;
    current_cmd   = MWR; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd15;
    #40;
    current_cmd   = MWR; #10;
    current_cmd   = 4'h0; #10;

    // Case 2: LEGAL — BG mode, MWR to different BG (no constraint)
    $display("[%0t] Case 2: BG mode, MWR to BG=00, then MWR to BG=01 (different BG, legal)", $time);
    BG = 2'b00; BA = 4'h0;
    current_cycle = 32'd200;
    current_cmd   = MWR; #10;
    current_cmd   = 4'h0;
    BG = 2'b01;
    current_cycle = 32'd201;
    #10;
    current_cmd   = MWR; #10;
    current_cmd   = 4'h0;

    // Case 3: ILLEGAL — BG mode, MWR to same BG/BA only 2 cycles later (< tCCDMW=4)
    $display("[%0t] Case 3: BG mode, MWR at cycle 100, MWR at cycle 102 (distance=2, ILLEGAL)", $time);
    BG = 2'b01; BA = 4'h1;
    current_cycle = 32'd100;
    current_cmd   = MWR; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd102;
    #10;
    current_cmd   = MWR; #10;
    current_cmd   = 4'h0; #10;

    

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
