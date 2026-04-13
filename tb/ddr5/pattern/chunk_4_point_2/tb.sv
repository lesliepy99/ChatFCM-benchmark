module tb_chk_presb_target;

  logic        clk;
  logic        rst_n;
  logic [3:0]  PREpb;
  logic [3:0]  PREab;
  logic [3:0]  PREsb;
  logic [2:0]  BG;
  logic [1:0]  BA;
  logic [3:0]  CID;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_presb_target dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .PREpb         (PREpb),
    .PREab         (PREab),
    .PREsb         (PREsb),
    .BG            (BG),
    .BA            (BA),
    .CID           (CID),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    PREpb         = 4'h1;
    PREab         = 4'h2;
    PREsb         = 4'h3;
    BG            = 3'b000;
    BA            = 2'b00;
    CID           = 4'h0;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — PREsb, BA=00
    $display("[%0t] Case 1: PREsb, BA=2'b00 (legal)", $time);
    BA = 2'b00; current_cmd = PREsb; #30; current_cmd = 4'h0; #10;

    // Case 2: LEGAL — PREsb, BA=01
    $display("[%0t] Case 2: PREsb, BA=2'b01 (legal)", $time);
    BA = 2'b01; current_cmd = PREsb; #30; current_cmd = 4'h0; #10;

    // Case 3: LEGAL — PREsb, BA=10
    $display("[%0t] Case 3: PREsb, BA=2'b10 (legal)", $time);
    BA = 2'b10; current_cmd = PREsb; #30; current_cmd = 4'h0; #10;

    // Case 4: LEGAL — PREsb, BA=11
    $display("[%0t] Case 4: PREsb, BA=2'b11 (legal)", $time);
    BA = 2'b11; current_cmd = PREsb; #30; current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
