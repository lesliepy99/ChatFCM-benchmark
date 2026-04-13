module tb_chk_act_to_precharge_min_timing;

  logic        clk;
  logic        rst_n;
  logic [3:0]  RDA;
  logic [3:0]  ACT;
  logic [3:0]  PREpb;
  logic [2:0]  BG;
  logic [1:0]  BA;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_act_to_precharge_min_timing dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .RDA           (RDA),
    .ACT           (ACT),
    .PREpb         (PREpb),
    .BG            (BG),
    .BA            (BA),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  // tRAS=32
  initial begin
    rst_n         = 0;
    RDA           = 4'h1;
    ACT           = 4'h2;
    PREpb         = 4'h3;
    BG            = 3'b000;
    BA            = 2'b00;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — PREpb to same bank 33 cycles after ACT (distance=33 >= tRAS=32)
    $display("[%0t] Case 1: ACT at cycle 10, PREpb at cycle 43, same bank (distance=33, legal)", $time);
    BG = 3'b000; BA = 2'b00;
    current_cycle = 32'd10;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd43;
    #320;
    current_cmd   = PREpb; #10;
    current_cmd   = 4'h0; #10;

    // Case 2: LEGAL — PREpb exactly at tRAS=32
    $display("[%0t] Case 2: ACT at cycle 100, PREpb at cycle 132 (distance=32, legal)", $time);
    BG = 3'b001; BA = 2'b01;
    current_cycle = 32'd100;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd132;
    #310;
    current_cmd   = PREpb; #10;
    current_cmd   = 4'h0; #10;

    // Case 3: ILLEGAL — PREpb only 10 cycles after ACT (distance=10 < tRAS=32)
    $display("[%0t] Case 3: ACT at cycle 200, PREpb at cycle 210 (distance=10, ILLEGAL)", $time);
    BG = 3'b010; BA = 2'b10;
    current_cycle = 32'd200;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd210;
    #90;
    current_cmd   = PREpb; #10;
    current_cmd   = 4'h0; #10;

    // Case 4: LEGAL — PREpb to different bank (no constraint)
    $display("[%0t] Case 4: ACT at BG=000/BA=00, PREpb at BG=001 (different bank, legal)", $time);
    BG = 3'b000; BA = 2'b00;
    current_cycle = 32'd300;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;
    BG = 3'b001;
    current_cycle = 32'd301;
    #10;
    current_cmd   = PREpb; #10;
    current_cmd   = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
