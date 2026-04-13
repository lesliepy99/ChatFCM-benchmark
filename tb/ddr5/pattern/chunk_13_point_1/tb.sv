module tb_chk_read_preamble_training_no_act;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR2_OP_0;
  logic [3:0]  ACT;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_read_preamble_training_no_act dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR2_OP_0      (MR2_OP_0),
    .ACT           (ACT),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    MR2_OP_0      = 1'b0;
    ACT           = 4'h1;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — training active, no ACT
    $display("[%0t] Case 1: MR2_OP_0=1 (training), no ACT (legal)", $time);
    MR2_OP_0 = 1'b1; current_cmd = 4'h0; #30;

    // Case 2: LEGAL — training inactive, ACT issued
    $display("[%0t] Case 2: MR2_OP_0=0 (normal), ACT issued (legal)", $time);
    MR2_OP_0 = 1'b0; current_cmd = ACT; #30;
    current_cmd = 4'h0; #10;

    // Case 3: ILLEGAL — training active, ACT issued
    $display("[%0t] Case 3: MR2_OP_0=1 (training), ACT issued (ILLEGAL)", $time);
    MR2_OP_0 = 1'b1; current_cmd = ACT; #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
