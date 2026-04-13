module tb_chk_wck_sync_before_read;

  logic        clk;
  logic        rst_n;
  logic [3:0]  Read;
  logic [3:0]  CAS;
  logic [0:0]  WS_RD;
  logic [3:0]  current_cmd;

  localparam logic [3:0] CMD_NOP  = 4'b0000;
  localparam logic [3:0] CMD_CAS  = 4'b0010;
  localparam logic [3:0] CMD_READ = 4'b0110;

  chk_wck_sync_before_read dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .Read        (CMD_READ),
    .CAS         (CMD_CAS),
    .WS_RD       (WS_RD),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    current_cmd = CMD_NOP;
    WS_RD       = 1'b0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — CAS+WS_RD sync first, then Read
    $display("[%0t] Case 1: CAS+WS_RD then Read (legal)", $time);
    WS_RD       = 1'b1;
    current_cmd = CMD_CAS;
    #10;
    current_cmd = CMD_NOP;
    WS_RD       = 1'b0;
    #10;
    current_cmd = CMD_READ;
    #10;
    current_cmd = CMD_NOP;
    #20;

    // Reset to clear sync flag
    rst_n = 0;
    #20;
    rst_n = 1;
    #10;

    // Case 2: ILLEGAL — Read without prior WCK sync
    $display("[%0t] Case 2: Read without sync (ILLEGAL)", $time);
    current_cmd = CMD_READ;
    #10;
    current_cmd = CMD_NOP;
    #20;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end



endmodule