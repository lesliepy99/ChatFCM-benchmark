module tb_chk_read_write_after_activate;

  logic        clk;
  logic        rst_n;
  logic [1:0]  MR3_OP_4_3;
  logic [3:0]  ACT_2;
  logic [3:0]  Read;
  logic [3:0]  Write;
  logic [3:0]  MWR;
  logic [1:0]  BG;
  logic [3:0]  BA;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_read_write_after_activate dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR3_OP_4_3    (MR3_OP_4_3),
    .ACT_2         (ACT_2),
    .Read          (Read),
    .Write         (Write),
    .MWR           (MWR),
    .BG            (BG),
    .BA            (BA),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  // tRCD=2 (default parameter)
  initial begin
    rst_n         = 0;
    MR3_OP_4_3    = 2'b00;
    ACT_2         = 4'h1;
    Read          = 4'h2;
    Write         = 4'h3;
    MWR           = 4'h4;
    BG            = 2'b00;
    BA            = 4'h0;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — Read issued 3 cycles after ACT_2 (distance=3 >= tRCD=2)
    $display("[%0t] Case 1: ACT_2 at cycle 10, Read at cycle 13 (distance=3, legal)", $time);
    current_cycle = 32'd10;
    current_cmd   = ACT_2; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd13;
    #20;
    current_cmd   = Read; #10;
    current_cmd   = 4'h0; #10;

    // Case 2: LEGAL — Write issued exactly at tRCD=2
    $display("[%0t] Case 2: ACT_2 at cycle 100, Write at cycle 102 (distance=2, legal)", $time);
    current_cycle = 32'd100;
    current_cmd   = ACT_2; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd102;
    #10;
    current_cmd   = Write; #10;
    current_cmd   = 4'h0; #10;

    // Case 3: ILLEGAL — Read issued 1 cycle after ACT_2 (distance=1 < tRCD=2)
    $display("[%0t] Case 3: ACT_2 at cycle 200, Read at cycle 201 (distance=1, ILLEGAL)", $time);
    current_cycle = 32'd200;
    current_cmd   = ACT_2; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd201;
    #10;
    current_cmd   = Read; #10;
    current_cmd   = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
