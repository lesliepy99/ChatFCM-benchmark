module tb_chk_mrr_nt_odt_during_power_down_not_allowed;

  logic        clk;
  logic        rst_n;
  logic [1:0]  MR0_OP_1_0;
  logic [3:0]  PDE;
  logic [3:0]  PDX;
  logic [3:0]  NT_ODT;
  logic [3:0]  MRR;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_mrr_nt_odt_during_power_down_not_allowed dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .MR0_OP_1_0    (MR0_OP_1_0),
    .PDE           (PDE),
    .PDX           (PDX),
    .NT_ODT        (NT_ODT),
    .MRR           (MRR),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  // Assign command encodings
  initial begin
    PDE    = 4'h1;
    PDX    = 4'h2;
    MRR    = 4'h3;
    NT_ODT = 4'h4;
  end

  initial begin
    rst_n         = 0;
    MR0_OP_1_0    = 2'b00;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;
    #10;

    // Case 1: LEGAL — MRR outside power-down (mode 01)
    $display("[%0t] Case 1: MRR outside power-down (legal)", $time);
    MR0_OP_1_0 = 2'b01;
    current_cmd = MRR; #10;
    current_cmd = 4'h0; #10;

    // Case 2: LEGAL — NT_ODT outside power-down (mode 01)
    $display("[%0t] Case 2: NT_ODT outside power-down (legal)", $time);
    current_cmd = NT_ODT; #10;
    current_cmd = 4'h0; #10;

    // Case 3: LEGAL — Enter power-down with mode != 01, then MRR (legal)
    $display("[%0t] Case 3: MRR during power-down but mode != 01 (legal)", $time);
    MR0_OP_1_0 = 2'b00;
    current_cmd = PDE; #10;
    current_cmd = 4'h0; #10;
    current_cmd = MRR; #10;
    current_cmd = 4'h0; #10;
    current_cmd = PDX; #10;
    current_cmd = 4'h0; #10;

    // Case 4: LEGAL — Enter power-down with mode 01, then exit, then MRR (legal)
    $display("[%0t] Case 4: MRR after power-down exit (legal)", $time);
    MR0_OP_1_0 = 2'b01;
    current_cmd = PDE; #10;
    current_cmd = 4'h0; #10;
    current_cmd = PDX; #10;
    current_cmd = 4'h0; #10;
    current_cmd = MRR; #10;
    current_cmd = 4'h0; #10;

    // Case 5: ILLEGAL — MRR during power-down when mode 01
    $display("[%0t] Case 5: MRR during power-down mode 01 (ILLEGAL)", $time);
    MR0_OP_1_0 = 2'b01;
    current_cmd = PDE; #10;
    current_cmd = 4'h0; #10;
    current_cmd = MRR; #10;
    current_cmd = 4'h0; #10;
    current_cmd = PDX; #10;
    current_cmd = 4'h0; #10;

    // Case 6: ILLEGAL — NT_ODT during power-down when mode 01
    $display("[%0t] Case 6: NT_ODT during power-down mode 01 (ILLEGAL)", $time);
    MR0_OP_1_0 = 2'b01;
    current_cmd = PDE; #10;
    current_cmd = 4'h0; #10;
    current_cmd = NT_ODT; #10;
    current_cmd = 4'h0; #10;
    current_cmd = PDX; #10;
    current_cmd = 4'h0; #10;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
