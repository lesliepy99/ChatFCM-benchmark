module tb_chk_activate_before_read_write;

  logic        clk;
  logic        rst_n;
  logic [3:0]  ACT;
  logic [3:0]  RDA;
  logic [3:0]  WR;
  logic [2:0]  BG;
  logic [1:0]  BA;
  logic [3:0]  current_cmd;

  chk_activate_before_read_write dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .ACT         (ACT),
    .RDA         (RDA),
    .WR          (WR),
    .BG          (BG),
    .BA          (BA),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    ACT         = 4'h1;
    RDA         = 4'h2;
    WR          = 4'h3;
    BG          = 3'h0;
    BA          = 2'h0;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — ACT then RDA to same bank
    $display("[%0t] Case 1: ACT then RDA same BG/BA (legal)", $time);
    BG = 3'h0; BA = 2'h0;
    current_cmd = ACT;
    #10;
    current_cmd = 4'h0;
    #10;
    current_cmd = RDA;
    #10;
    current_cmd = 4'h0;
    #20;

    // Case 2: LEGAL — ACT then WR to same bank
    $display("[%0t] Case 2: ACT then WR same BG/BA (legal)", $time);
    rst_n = 0; #20; rst_n = 1; #10;
    BG = 3'h1; BA = 2'h1;
    current_cmd = ACT;
    #10;
    current_cmd = 4'h0;
    #10;
    current_cmd = WR;
    #10;
    current_cmd = 4'h0;
    #20;

     // Case 3: LEGAL — ACT to BG0/BA0, RDA to different bank (no violation)
    $display("[%0t] Case 3: ACT BG0/BA0, RDA BG1/BA0 (different bank, no violation)", $time);
    rst_n = 0; #20; rst_n = 1; #10;
    BG = 3'h0; BA = 2'h0;
    current_cmd = ACT;
    #10;
    current_cmd = 4'h0;
    #10;
    BG = 3'h1; BA = 2'h0;
    current_cmd = RDA;
    #10;
    current_cmd = 4'h0;
    #20;

    // Case 4: ILLEGAL — RDA without prior ACT
    $display("[%0t] Case 4: RDA without ACT (ILLEGAL)", $time);
    rst_n = 0; #20; rst_n = 1; #10;
    BG = 3'h0; BA = 2'h0;
    current_cmd = RDA;
    #10;
    current_cmd = 4'h0;
    #20;

    // // Case 4: ILLEGAL — WR without prior ACT
    // $display("[%0t] Case 4: WR without ACT (ILLEGAL)", $time);
    // rst_n = 0; #20; rst_n = 1; #10;
    // BG = 3'h2; BA = 2'h2;
    // current_cmd = WR;
    // #10;
    // current_cmd = 4'h0;
    // #20;

   

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
