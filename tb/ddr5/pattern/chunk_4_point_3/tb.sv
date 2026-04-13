module tb_chk_precharge_3ds_target;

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

  chk_precharge_3ds_target dut (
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

    // Case 1: LEGAL — PREpb, CID=0000
    $display("[%0t] Case 1: PREpb, CID=4'b0000 (legal)", $time);
    CID = 4'b0000; current_cmd = PREpb; #30; current_cmd = 4'h0; #10;

    // Case 2: LEGAL — PREpb, CID=1111
    $display("[%0t] Case 2: PREpb, CID=4'b1111 (legal)", $time);
    CID = 4'b1111; current_cmd = PREpb; #30; current_cmd = 4'h0; #10;

    // Case 3: LEGAL — PREsb, CID=0101
    $display("[%0t] Case 3: PREsb, CID=4'b0101 (legal)", $time);
    CID = 4'b0101; current_cmd = PREsb; #30; current_cmd = 4'h0; #10;

    // Case 4: LEGAL — PREab, CID=1010
    $display("[%0t] Case 4: PREab, CID=4'b1010 (legal)", $time);
    CID = 4'b1010; current_cmd = PREab; #30; current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule

