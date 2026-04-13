module tb_chk_read_to_precharge_timing;

  logic        clk;
  logic        rst_n;
  logic [3:0]  Read;
  logic [3:0]  Read32;
  logic [3:0]  PRE_Per_Bank_w_o_address_sample;
  logic [1:0]  BG;
  logic [3:0]  BA;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_read_to_precharge_timing dut (
    .clk                            (clk),
    .rst_n                          (rst_n),
    .Read                           (Read),
    .Read32                         (Read32),
    .PRE_Per_Bank_w_o_address_sample (PRE_Per_Bank_w_o_address_sample),
    .BG                             (BG),
    .BA                             (BA),
    .current_cmd                    (current_cmd),
    .current_cycle                  (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  // tRBTP=4 (default parameter)
  initial begin
    rst_n                           = 0;
    Read                            = 4'h1;
    Read32                          = 4'h2;
    PRE_Per_Bank_w_o_address_sample = 4'h3;
    BG                              = 2'b00;
    BA                              = 4'h0;
    current_cmd                     = 4'h0;
    current_cycle                   = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — PRE to same BA 5 cycles after Read (distance=5 >= tRBTP=4)
    $display("[%0t] Case 1: Read at cycle 10, PRE at cycle 15, same BA (distance=5, legal)", $time);
    BA = 4'h0;
    current_cycle = 32'd10;
    current_cmd   = Read; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd15;
    #40;
    current_cmd   = PRE_Per_Bank_w_o_address_sample; #10;
    current_cmd   = 4'h0; #10;

    // Case 2: LEGAL — PRE to same BA exactly at tRBTP=4
    $display("[%0t] Case 2: Read at cycle 100, PRE at cycle 104, same BA (distance=4, legal)", $time);
    BA = 4'h1;
    current_cycle = 32'd100;
    current_cmd   = Read; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd104;
    #30;
    current_cmd   = PRE_Per_Bank_w_o_address_sample; #10;
    current_cmd   = 4'h0; #10;

    // Case 3: LEGAL — PRE to different BA (no constraint)
    $display("[%0t] Case 3: Read at BA=0, PRE at BA=1 (different BA, legal)", $time);
    BA = 4'h0;
    current_cycle = 32'd300;
    current_cmd   = Read; #10;
    current_cmd   = 4'h0;
    BA = 4'h1;
    current_cycle = 32'd301;
    #10;
    current_cmd   = PRE_Per_Bank_w_o_address_sample; #10;
    current_cmd   = 4'h0;

    // Case 4: ILLEGAL — PRE to same BA only 2 cycles after Read (distance=2 < tRBTP=4)
    $display("[%0t] Case 4: Read at cycle 200, PRE at cycle 202, same BA (distance=2, ILLEGAL)", $time);
    BA = 4'h2;
    current_cycle = 32'd200;
    current_cmd   = Read; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd202;
    #10;
    current_cmd   = PRE_Per_Bank_w_o_address_sample; #10;
    current_cmd   = 4'h0; #10;

    

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
