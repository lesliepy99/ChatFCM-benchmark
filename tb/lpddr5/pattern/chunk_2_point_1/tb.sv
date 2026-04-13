module tb_chk_wck_ck_ratio_selection;

  logic clk;
  logic rst_n;
  logic [0:0] MR18_OP_7;

  chk_wck_ck_ratio_selection dut (
    .clk        (clk),
    .rst_n      (rst_n),
    .MR18_OP_7  (MR18_OP_7)
  );

  // Clock generation
  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n = 0;
    MR18_OP_7 = 1'b0;
    #20;
    rst_n = 1;

    // Case 1: 4:1 ratio (MR18_OP_7 = 0, legal)
    MR18_OP_7 = 1'b0;
    $display("[%0t] Case 1: WCK:CK = 4:1 ratio (legal)", $time);
    #20;

    // Case 2: 2:1 ratio (MR18_OP_7 = 1, legal)
    MR18_OP_7 = 1'b1;
    $display("[%0t] Case 2: WCK:CK = 2:1 ratio (legal)", $time);
    #20;


    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end


endmodule