module tb_chk_commands_between_activate_1_and_activate_2;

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

  chk_commands_between_activate_1_and_activate_2 dut (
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

    // Case 1: LEGAL — ACT_1, then CAS, then ACT_2
    $display("[%0t] Case 1: ACT_1 -> CAS -> ACT_2 (legal)", $time);
    current_cmd = ACT_1; #10;
    current_cmd = CAS;   #10;
    current_cmd = ACT_2; #10;
    current_cmd = 4'h0;  #20;

    // Case 2: LEGAL — ACT_1, then Read, then ACT_2
    $display("[%0t] Case 2: ACT_1 -> Read -> ACT_2 (legal)", $time);
    current_cmd = ACT_1; #10;
    current_cmd = Read;  #10;
    current_cmd = ACT_2; #10;
    current_cmd = 4'h0;  #20;

    // Case 3: ILLEGAL — ACT_1, then illegal cmd (4'hF), then ACT_2
    $display("[%0t] Case 3: ACT_1 -> illegal_cmd -> ACT_2 (ILLEGAL)", $time);
    current_cmd = ACT_1; #10;
    current_cmd = 4'hF;  #10;  // not in allowed set
    current_cmd = ACT_2; #10;
    current_cmd = 4'h0;  #20;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
