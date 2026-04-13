module tb_chk_rdc_prohibited_during_mr26_op_0_1b;

  logic        clk;
  logic        rst_n;
  logic [3:0]  Read;
  logic [3:0]  RDC;
  logic [3:0]  MRR;
  logic [3:0]  RFF;
  logic [0:0]  MR26_OP_0;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_rdc_prohibited_during_mr26_op_0_1b dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .Read          (Read),
    .RDC           (RDC),
    .MRR           (MRR),
    .RFF           (RFF),
    .MR26_OP_0     (MR26_OP_0),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    Read          = 4'h1;
    RDC           = 4'h2;
    MRR           = 4'h3;
    RFF           = 4'h4;
    MR26_OP_0     = 1'b0;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — RDC active, MR26_OP_0 stopped
    $display("[%0t] Case 1: RDC active, MR26_OP_0=Stop (legal)", $time);
    MR26_OP_0   = 1'b0;
    current_cmd = RDC;
    #30;

    // Case 2: LEGAL — MR26_OP_0 started, no RDC
    $display("[%0t] Case 2: MR26_OP_0=Start, current_cmd=NOP (legal)", $time);
    MR26_OP_0   = 1'b1;
    current_cmd = 4'h0;
    #30;

    // Case 3: ILLEGAL — RDC active while MR26_OP_0 started
    $display("[%0t] Case 3: RDC active, MR26_OP_0=Start (ILLEGAL)", $time);
    MR26_OP_0   = 1'b1;
    current_cmd = RDC;
    #30;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
