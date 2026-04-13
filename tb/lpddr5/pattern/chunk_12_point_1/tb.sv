module tb_chk_cas_ws_fs_required_before_mrw;

  logic        clk;
  logic        rst_n;
  logic [3:0]  MRW_1;
  logic [3:0]  CAS;
  logic [0:0]  WS_FS;
  logic [3:0]  current_cmd;

  chk_cas_ws_fs_required_before_mrw dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .MRW_1       (MRW_1),
    .CAS         (CAS),
    .WS_FS       (WS_FS),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    MRW_1       = 4'h1;
    CAS         = 4'h2;
    WS_FS       = 1'b0;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — CAS with WS_FS=1 issued before MRW
    $display("[%0t] Case 1: CAS+WS_FS then MRW (legal)", $time);
    WS_FS       = 1'b1;
    current_cmd = CAS;
    #10;
    current_cmd = MRW_1;
    #30;

    // Case 2: ILLEGAL — MRW issued without prior CAS+WS_FS
    $display("[%0t] Case 2: MRW without prior CAS+WS_FS (ILLEGAL)", $time);
    rst_n = 0;
    #10;
    rst_n = 1;
    WS_FS       = 1'b0;
    current_cmd = 4'h0;
    #10;
    current_cmd = MRW_1;
    #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
