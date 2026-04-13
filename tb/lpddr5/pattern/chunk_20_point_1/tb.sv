module tb_chk_ws_wr_set_for_write;

  logic        clk;
  logic        rst_n;
  logic [3:0]  CAS;
  logic [3:0]  Write;
  logic [0:0]  WS_WR;
  logic [3:0]  current_cmd;

  chk_ws_wr_set_for_write dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .CAS         (CAS),
    .Write       (Write),
    .WS_WR       (WS_WR),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    CAS         = 4'h1;
    Write       = 4'h2;
    WS_WR       = 1'b0;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — CAS+WS_WR=1 immediately followed by Write
    $display("[%0t] Case 1: CAS+WS_WR=1 then Write (legal)", $time);
    WS_WR       = 1'b1;
    current_cmd = CAS;
    #10;
    current_cmd = Write;
    #30;
    current_cmd = 4'h0;
    #10;

    // Case 2: ILLEGAL — CAS+WS_WR=1 not followed by Write (NOP instead)
    $display("[%0t] Case 2: CAS+WS_WR=1 then NOP (ILLEGAL)", $time);
    WS_WR       = 1'b1;
    current_cmd = CAS;
    #10;
    current_cmd = 4'h0;  // NOP instead of Write
    #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
