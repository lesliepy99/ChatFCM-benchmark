module tb_chk_activate_before_read_write;

  logic        clk;
  logic        rst_n;
  logic [3:0]  ACT_2;
  logic [3:0]  Read;
  logic [3:0]  Write;
  logic [3:0]  MWR;
  logic [3:0]  current_cmd;

  chk_activate_before_read_write dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .ACT_2       (ACT_2),
    .Read        (Read),
    .Write       (Write),
    .MWR         (MWR),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    ACT_2       = 4'h1;
    Read        = 4'h2;
    Write       = 4'h3;
    MWR         = 4'h4;
    current_cmd = 4'h0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — ACT_2 issued before Read
    $display("[%0t] Case 1: ACT_2 then Read (legal)", $time);
    current_cmd = ACT_2; #10;
    current_cmd = Read;  #30;
    current_cmd = 4'h0;  #10;

    // Case 2: LEGAL — ACT_2 issued before Write
    $display("[%0t] Case 2: ACT_2 then Write (legal)", $time);
    current_cmd = Write; #30;  // act_applied still set from Case 1
    current_cmd = 4'h0;  #10;

    // Case 3: ILLEGAL — Read without prior ACT_2
    $display("[%0t] Case 3: Read without prior ACT_2 (ILLEGAL)", $time);
    rst_n = 0; #10;
    rst_n = 1; #10;
    current_cmd = Read; #30;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
