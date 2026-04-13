module tb_chk_lpddr5x_cs_odt_value;

  logic        clk;
  logic        rst_n;
  logic [1:0]  MR8_OP_1_0;
  logic [1:0]  MR19_OP_7_6;

  chk_lpddr5x_cs_odt_value dut (
    .clk          (clk),
    .rst_n        (rst_n),
    .MR8_OP_1_0   (MR8_OP_1_0),
    .MR19_OP_7_6  (MR19_OP_7_6)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n        = 0;
    MR8_OP_1_0   = 2'b00;
    MR19_OP_7_6  = 2'b00;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — LPDDR5X (MR8_OP_1_0=2'b10), CS ODT = RZQ/3
    $display("[%0t] Case 1: LPDDR5X, CS_ODT=RZQ/3 (legal)", $time);
    MR8_OP_1_0  = 2'b10;
    MR19_OP_7_6 = 2'b00;
    #30;

    // Case 2: LEGAL — LPDDR5X (MR8_OP_1_0=2'b10), CS ODT = RZQ/2
    $display("[%0t] Case 2: LPDDR5X, CS_ODT=RZQ/2 (legal)", $time);
    MR8_OP_1_0  = 2'b10;
    MR19_OP_7_6 = 2'b01;
    #30;

    // Case 3: LEGAL — LPDDR5X (MR8_OP_1_0=2'b10), CS ODT = RZQ/1
    $display("[%0t] Case 3: LPDDR5X, CS_ODT=RZQ/1 (legal)", $time);
    MR8_OP_1_0  = 2'b10;
    MR19_OP_7_6 = 2'b10;
    #30;

    // Case 4: ILLEGAL — LPDDR5X (MR8_OP_1_0=2'b10), CS ODT = RFU
    $display("[%0t] Case 4: LPDDR5X, CS_ODT=RFU (ILLEGAL)", $time);
    MR8_OP_1_0  = 2'b10;
    MR19_OP_7_6 = 2'b11;
    #30;

 

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
