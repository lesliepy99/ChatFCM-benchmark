module tb_chk_mrw_after_timing;

  logic        clk;
  logic        rst_n;
  logic [3:0]  MRW_1;
  logic [3:0]  CAS;
  logic [0:0]  WS_FS;
  logic [0:0]  MR46_OP_1;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_mrw_after_timing dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MRW_1         (MRW_1),
    .CAS           (CAS),
    .WS_FS         (WS_FS),
    .MR46_OP_1     (MR46_OP_1),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  // tWCKENL_FS=1, tWCKPRE_static=4 → min distance = 5
  initial begin
    rst_n         = 0;
    MRW_1         = 4'h1;
    CAS           = 4'h2;
    WS_FS         = 1'b0;
    MR46_OP_1     = 1'b1;  // bg mode enabled
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — MRW issued 6 cycles after CAS+WS_FS (distance >= 5)
    $display("[%0t] Case 1: CAS+WS_FS then MRW after 6 cycles (legal)", $time);
    WS_FS         = 1'b1;
    current_cmd   = CAS;
    current_cycle = 32'd10;
    #10;
    current_cmd   = 4'h0;
    WS_FS         = 1'b0;
    current_cycle = 32'd16;
    #60;
    current_cmd   = MRW_1;
    #10;
    current_cmd   = 4'h0;
    #20;

    // Case 2: ILLEGAL — MRW issued only 2 cycles after CAS+WS_FS (distance < 5)
    $display("[%0t] Case 2: CAS+WS_FS then MRW after 2 cycles (ILLEGAL)", $time);
    WS_FS         = 1'b1;
    current_cmd   = CAS;
    current_cycle = 32'd100;
    #10;
    current_cmd   = 4'h0;
    WS_FS         = 1'b0;
    current_cycle = 32'd102;
    #10;
    current_cmd   = MRW_1;
    #10;
    current_cmd   = 4'h0;
    #20;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
