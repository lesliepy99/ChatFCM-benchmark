module tb_chk_max_gap_between_activate_1_and_activate_2;

  logic        clk;
  logic        rst_n;
  logic [3:0]  ACT_1;
  logic [3:0]  ACT_2;
  logic [3:0]  CAS;
  logic [3:0]  Write;
  logic [3:0]  MWR;
  logic [3:0]  Read;
  logic [3:0]  PRE_Per_Bank_All_Banks;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_max_gap_between_activate_1_and_activate_2 dut (
    .clk                  (clk),
    .rst_n                (rst_n),
    .ACT_1                (ACT_1),
    .ACT_2                (ACT_2),
    .CAS                  (CAS),
    .Write                (Write),
    .MWR                  (MWR),
    .Read                 (Read),
    .PRE_Per_Bank_All_Banks (PRE_Per_Bank_All_Banks),
    .current_cmd          (current_cmd),
    .current_cycle        (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n                = 0;
    ACT_1                = 4'h1;
    ACT_2                = 4'h2;
    CAS                  = 4'h3;
    Write                = 4'h4;
    MWR                  = 4'h5;
    Read                 = 4'h6;
    PRE_Per_Bank_All_Banks = 4'h7;
    current_cmd          = 4'h0;
    current_cycle        = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — ACT_2 issued 4 cycles after ACT_1 (distance=4 <= 8)
    $display("[%0t] Case 1: ACT_1 at cycle 10, ACT_2 at cycle 14 (distance=4, legal)", $time);
    current_cycle = 32'd10;
    current_cmd   = ACT_1; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd14;
    #30;
    current_cmd   = ACT_2; #10;
    current_cmd   = 4'h0;  #20;

    // Case 2: LEGAL — ACT_2 issued exactly 8 cycles after ACT_1 (distance=8)
    $display("[%0t] Case 2: ACT_1 at cycle 100, ACT_2 at cycle 108 (distance=8, legal)", $time);
    current_cycle = 32'd100;
    current_cmd   = ACT_1; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd108;
    #70;
    current_cmd   = ACT_2; #10;
    current_cmd   = 4'h0;  #20;

    // Case 3: ILLEGAL — ACT_2 issued 10 cycles after ACT_1 (distance=10 > 8)
    $display("[%0t] Case 3: ACT_1 at cycle 200, ACT_2 at cycle 210 (distance=10, ILLEGAL)", $time);
    current_cycle = 32'd200;
    current_cmd   = ACT_1; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd210;
    #90;
    current_cmd   = ACT_2; #10;
    current_cmd   = 4'h0;  #20;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
