module tb_chk_auto_precharge_followed_by_activate;

  logic        clk;
  logic        rst_n;
  logic [3:0]  ACT_2;
  logic [0:0]  AP;
  logic [1:0]  BG;
  logic [3:0]  BA;
  logic [3:0]  current_cmd;

  chk_auto_precharge_followed_by_activate dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .ACT_2       (ACT_2),
    .AP          (AP),
    .BG          (BG),
    .BA          (BA),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    ACT_2       = 4'h1;
    AP          = 1'b0;
    BG          = 2'b00;
    BA          = 4'h0;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — Auto-Precharge on BG=00/BA=0, then ACT_2 to same bank
    $display("[%0t] Case 1: AP on BG=00/BA=0, then ACT_2 to same bank (legal)", $time);
    BG = 2'b00; BA = 4'h0;
    AP = 1'b1; current_cmd = 4'hF;  // some read/write with AP=1
    #10;
    AP = 1'b0; current_cmd = 4'h0;
    #10;
    current_cmd = ACT_2;  // ACT_2 to same BG=00/BA=0
    #30;
    current_cmd = 4'h0;
    #10;

    // Case 2: ILLEGAL — ACT_2 to same bank address but no prior Auto-Precharge
    $display("[%0t] Case 2: ACT_2 to BG=01/BA=1 without prior AP (ILLEGAL)", $time);
    rst_n = 0; #10;
    rst_n = 1; #10;
    BG = 2'b01; BA = 4'h1;
    current_cmd = ACT_2;
    #30;
    current_cmd = 4'h0;
    #10;

    // // Case 3: LEGAL — Auto-Precharge on BG=01/BA=1, then ACT_2 to different bank (no constraint)
    // $display("[%0t] Case 3: AP on BG=01/BA=1, ACT_2 to BG=00/BA=0 (different bank, no constraint)", $time);
    // BG = 2'b01; BA = 4'h1;
    // AP = 1'b1; current_cmd = 4'hF;
    // #10;
    // AP = 1'b0; current_cmd = 4'h0;
    // #10;
    // BG = 2'b00; BA = 4'h0;  // different bank
    // current_cmd = ACT_2;
    // #30;
    // current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
