// No SV generated for this checkpoint (CAS prohibited during training).
// Placeholder tb — update once chk_cas_prohibited_during_training.sv is available.
module tb_chk_cas_prohibited_during_training;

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

  // chk_cas_prohibited_during_training dut ( ... );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    RFF           = 4'h1;
    RDC           = 4'h2;
    WFF           = 4'h3;
    MWR           = 4'h4;
    CAS           = 4'h5;
    WRX           = 1'b0;
    MR26_OP_7     = 1'b1;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — training active, no CAS
    $display("[%0t] Case 1: training active, no CAS (legal)", $time);
    MR26_OP_7   = 1'b1;
    current_cmd = 4'h0;
    #30;

    // Case 2: LEGAL — CAS issued, training not active
    $display("[%0t] Case 2: CAS issued, training inactive (legal)", $time);
    MR26_OP_7   = 1'b0;
    current_cmd = CAS;
    #30;
    current_cmd = 4'h0;

    // Case 3: ILLEGAL — CAS issued during training
    $display("[%0t] Case 3: CAS issued during training (ILLEGAL)", $time);
    MR26_OP_7   = 1'b1;
    current_cmd = CAS;
    #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
