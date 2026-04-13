module tb_chk_allowed_commands_in_continuous_burst_mode;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR25_OP_3;
  logic [7:0]  MR31_OP_7_0;
  logic [3:0]  MRR;
  logic [3:0]  MRW;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_allowed_commands_in_continuous_burst_mode dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR25_OP_3     (MR25_OP_3),
    .MR31_OP_7_0   (MR31_OP_7_0),
    .MRR           (MRR),
    .MRW           (MRW),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    // MR25_OP_3     = 1'b0;
    // MR31_OP_7_0   = 8'hFF;
    // MRR           = 4'h1;
    // MRW           = 4'h2;
    // current_cmd   = 4'h0;
    // current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — CBM active, MRR to MR31 issued
    $display("[%0t] Case 1: CBM active, MRR (MR31) issued (legal)", $time);
    MR25_OP_3   = 1'b1;
    MR31_OP_7_0 = 8'hFF;
    current_cmd = MRR; #30;
    current_cmd = 4'h0; #10;

    // Case 2: LEGAL — CBM active, MRW to clear MR25_OP_3=0 issued
    $display("[%0t] Case 2: CBM active, MRW (MR25_OP_3=0) issued (legal)", $time);
    MR25_OP_3   = 1'b1;
    current_cmd = MRW; #10;
    MR25_OP_3   = 1'b0;  // MRW clears CBM
    current_cmd = 4'h0; #20;

    // Case 3: ILLEGAL — CBM active, other command issued
    $display("[%0t] Case 3: CBM active, other cmd (ILLEGAL)", $time);
    MR25_OP_3   = 1'b1;
    MR31_OP_7_0 = 8'h00;  // MRR not to MR31
    current_cmd = 4'hF; #30;
    current_cmd = 4'h0; #10;

    // Case 4: LEGAL — CBM inactive, any command allowed
    $display("[%0t] Case 4: CBM inactive, other cmd (legal)", $time);
    MR25_OP_3   = 1'b0;
    current_cmd = 4'hF; #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
