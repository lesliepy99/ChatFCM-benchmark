module tb_chk_read_after_write_gap;

  logic        clk;
  logic        rst_n;
  logic [3:0]  Read;
  logic [3:0]  Write;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_read_after_write_gap dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .Read          (Read),
    .Write         (Write),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  // tWTR=4 (default parameter)
  initial begin
    rst_n         = 0;
    Read          = 4'h1;
    Write         = 4'h2;
    current_cmd   = 4'h0;
    current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — Read 5 cycles after Write (distance=5 >= tWTR=4)
    $display("[%0t] Case 1: Write at cycle 10, Read at cycle 15 (distance=5, legal)", $time);
    current_cycle = 32'd10;
    current_cmd   = Write; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd15;
    #40;
    current_cmd   = Read; #10;
    current_cmd   = 4'h0; #10;

    // Case 2: LEGAL — Read exactly at tWTR=4
    $display("[%0t] Case 2: Write at cycle 100, Read at cycle 104 (distance=4, legal)", $time);
    current_cycle = 32'd100;
    current_cmd   = Write; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd104;
    #30;
    current_cmd   = Read; #10;
    current_cmd   = 4'h0; #10;

    // Case 3: ILLEGAL — Read only 2 cycles after Write (distance=2 < tWTR=4)
    $display("[%0t] Case 3: Write at cycle 200, Read at cycle 202 (distance=2, ILLEGAL)", $time);
    current_cycle = 32'd200;
    current_cmd   = Write; #10;
    current_cmd   = 4'h0;
    current_cycle = 32'd202;
    #10;
    current_cmd   = Read; #10;
    current_cmd   = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
