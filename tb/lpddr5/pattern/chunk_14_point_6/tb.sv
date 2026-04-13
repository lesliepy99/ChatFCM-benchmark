module tb_chk_wrx_prohibited_during_training;

  logic        clk;
  logic        rst_n;
  logic [3:0]  RFF;
  logic [3:0]  RDC;
  logic [3:0]  WFF;
  logic [3:0]  MWR;
  logic [3:0]  CAS;
  logic [0:0]  WRX;
  logic [0:0]  MR26_OP_7;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_wrx_prohibited_during_training dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .RFF           (RFF),
    .RDC           (RDC),
    .WFF           (WFF),
    .MWR           (MWR),
    .CAS           (CAS),
    .WRX           (WRX),
    .MR26_OP_7     (MR26_OP_7),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    RFF           = 4'h2;
    RDC           = 4'h3;
    WFF           = 4'h4;
    MWR           = 4'h5;
    CAS           = 4'h6;
    WRX           = 1'b0;  // WRX cmd encoding: current_cmd must equal 4'h1 to match
    MR26_OP_7     = 1'b1;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — training active, no WRX (CAS issued instead)
    $display("[%0t] Case 1: training active, CAS issued, no WRX (legal)", $time);
    MR26_OP_7   = 1'b1;
    current_cmd = CAS;
    #30;
    current_cmd = 4'h0;

    // Case 2: LEGAL — WRX issued, training not active
    $display("[%0t] Case 2: WRX issued (current_cmd=4'h1), training inactive (legal)", $time);
    MR26_OP_7   = 1'b0;
    current_cmd = CAS;  // 4'h1
    WRX = 1'b1;
    #30;
    current_cmd = 4'h0;

    // Case 3: ILLEGAL — WRX issued during training
    $display("[%0t] Case 3: WRX issued (current_cmd=4'h1), training active (ILLEGAL)", $time);
    MR26_OP_7   = 1'b1;
    current_cmd = CAS;  // 4'h1
    WRX = 1'b1;
    #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
