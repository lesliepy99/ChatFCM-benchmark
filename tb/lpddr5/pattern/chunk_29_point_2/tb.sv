module tb_chk_srx_to_sre_requires_extra_refresh;

  logic        clk;
  logic        rst_n;
  logic [3:0]  SRX;
  logic [3:0]  SRE;
  logic [3:0]  REF_Per_Bank_All_Banks;
  logic [3:0]  current_cmd;

  chk_srx_to_sre_requires_extra_refresh dut (
    .clk                   (clk),
    .rst_n                 (rst_n),
    .SRX                   (SRX),
    .SRE                   (SRE),
    .REF_Per_Bank_All_Banks (REF_Per_Bank_All_Banks),
    .current_cmd           (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n                 = 0;
    SRX                   = 4'h1;
    SRE                   = 4'h2;
    REF_Per_Bank_All_Banks = 4'h3;
    current_cmd           = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — SRX then extra REF then SRE
    $display("[%0t] Case 1: SRX -> REF -> SRE (legal)", $time);
    current_cmd = SRX; #10;
    current_cmd = REF_Per_Bank_All_Banks; #10;
    current_cmd = SRE; #30;
    current_cmd = 4'h0; #10;

    // Case 2: ILLEGAL — SRX then SRE without extra REF
    $display("[%0t] Case 2: SRX -> SRE without extra REF (ILLEGAL)", $time);
    current_cmd = SRX; #10;
    current_cmd = SRE; #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
