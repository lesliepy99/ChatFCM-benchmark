module tb_chk_activate_same_bank_group_timing;

  logic        clk;
  logic        rst_n;
  logic [3:0]  ACT;
  logic [2:0]  BG;
  logic [1:0]  BA;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_activate_same_bank_group_timing dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .ACT           (ACT),
    .BG            (BG),
    .BA            (BA),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  // tRRD_L=8 (default)
  initial begin
    rst_n         = 0;
    ACT           = 4'h1;
    BG            = 3'b000;
    BA            = 2'b00;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — ACT to BG=000/BA=00, then ACT to same BG=000 after 9 cycles (>=tRRD_L=8)
    $display("[%0t] Case 1: ACT BG=000 at cycle 10, ACT BG=000 at cycle 19 (distance=9, legal)", $time);
    BG = 3'b000; BA = 2'b00;
    current_cycle = 32'd10;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;
    BA = 2'b01;  // same BG, different BA
    current_cycle = 32'd19;
    #80;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0; #10;

    // Case 2: LEGAL — ACT at exactly tRRD_L=8
    $display("[%0t] Case 2: ACT at cycle 100, ACT at cycle 108 same BG (distance=8, legal)", $time);
    BG = 3'b001; BA = 2'b00;
    current_cycle = 32'd100;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;
    BA = 2'b01;
    current_cycle = 32'd108;
    #70;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0; #10;

    // Case 3: ILLEGAL — ACT to same BG only 4 cycles later (<tRRD_L=8)
    $display("[%0t] Case 3: ACT at cycle 200, ACT at cycle 204 same BG (distance=4, ILLEGAL)", $time);
    BG = 3'b010; BA = 2'b00;
    current_cycle = 32'd200;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;
    BA = 2'b01;
    current_cycle = 32'd204;
    #30;
    current_cmd   = ACT; #10;
    current_cmd   = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
