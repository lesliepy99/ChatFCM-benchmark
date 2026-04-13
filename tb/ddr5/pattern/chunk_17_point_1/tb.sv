module tb_chk_read_to_write_same_bank_group;

  logic        clk;
  logic        rst_n;
  logic [3:0]  RDA;
  logic [3:0]  WR;
  logic [2:0]  BG;
  logic [1:0]  BA;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_read_to_write_same_bank_group dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .RDA           (RDA),
    .WR            (WR),
    .BG            (BG),
    .BA            (BA),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  // Increment current_cycle every clock
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) current_cycle <= 32'd0;
    else        current_cycle <= current_cycle + 1;
  end

  initial begin
    RDA = 4'h1;
    WR  = 4'h2;
  end

  initial begin
    rst_n       = 0;
    BG          = 3'h0;
    BA          = 2'h0;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;
    #10;

    // Case 1: LEGAL — WR with no prior RDA (sample never fires)
    $display("[%0t] Case 1: WR without prior RDA (legal, sample not fired)", $time);
    BG = 3'h0; current_cmd = WR; #10;
    current_cmd = 4'h0; #10;

    // Case 2: LEGAL — RDA then WR on different BG (sample not fired)
    $display("[%0t] Case 2: RDA then WR on different BG (legal)", $time);
    BG = 3'h0; current_cmd = RDA; #10;
    current_cmd = 4'h0; #10;
    BG = 3'h1; current_cmd = WR; #10;
    current_cmd = 4'h0; #10;

    // Case 3: LEGAL — RDA then WR same BG, distance >= tCCD_L_RTW (5)
    $display("[%0t] Case 3: RDA then WR same BG, distance=5 (legal)", $time);
    BG = 3'h2; current_cmd = RDA; #10;
    current_cmd = 4'h0; #40; // 4 idle cycles → distance = 5
    BG = 3'h2; current_cmd = WR; #10;
    current_cmd = 4'h0; #10;

    // Case 4: LEGAL — RDA then WR same BG, distance > tCCD_L_RTW
    $display("[%0t] Case 4: RDA then WR same BG, distance=8 (legal)", $time);
    BG = 3'h3; current_cmd = RDA; #10;
    current_cmd = 4'h0; #70; // 7 idle cycles → distance = 8
    BG = 3'h3; current_cmd = WR; #10;
    current_cmd = 4'h0; #10;

    // Case 5: ILLEGAL — RDA then WR same BG, distance < tCCD_L_RTW (distance=2)
    $display("[%0t] Case 5: RDA then WR same BG, distance=2 (ILLEGAL)", $time);
    BG = 3'h0; current_cmd = RDA; #10;
    current_cmd = 4'h0; #10; // 1 idle cycle → distance = 2
    BG = 3'h0; current_cmd = WR; #10;
    current_cmd = 4'h0; #10;

    // Case 6: ILLEGAL — RDA then WR same BG, distance=1
    $display("[%0t] Case 6: RDA then WR same BG, distance=1 (ILLEGAL)", $time);
    BG = 3'h1; current_cmd = RDA; #10;
    // immediately WR next cycle
    BG = 3'h1; current_cmd = WR; #10;
    current_cmd = 4'h0; #10;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
