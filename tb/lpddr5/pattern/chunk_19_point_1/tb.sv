module tb_chk_cas_wck2ck_sync_before_read;

  logic        clk;
  logic        rst_n;
  logic [3:0]  CAS;
  logic [3:0]  Read;
  logic [0:0]  WS_RD;
  logic [3:0]  current_cmd;

  chk_cas_wck2ck_sync_before_read dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .CAS         (CAS),
    .Read        (Read),
    .WS_RD       (WS_RD),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    CAS         = 4'h1;
    Read        = 4'h2;
    WS_RD       = 1'b0;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — CAS with WS_RD=1 issued before Read
    $display("[%0t] Case 1: CAS+WS_RD then Read (legal)", $time);
    WS_RD       = 1'b1;
    current_cmd = CAS;
    #10;
    current_cmd = Read;
    #30;
    current_cmd = 4'h0;

    // Case 2: ILLEGAL — Read issued without prior CAS+WS_RD
    $display("[%0t] Case 2: Read without prior CAS+WS_RD (ILLEGAL)", $time);
    rst_n = 0;
    #10;
    rst_n = 1;
    WS_RD       = 1'b0;
    current_cmd = 4'h0;
    #10;
    current_cmd = Read;
    #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
