module tb_chk_power_down_command_restriction_ca11_high;

  logic        clk;
  logic        rst_n;
  logic        CA;
  logic [3:0]  PDX;
  logic [3:0]  PDE;
  logic [3:0]  NT_ODT;
  logic [3:0]  current_cmd;
  logic [31:0] current_cycle;

  chk_power_down_command_restriction_ca11_high dut (
    .clk           (clk),
    .rst_n         (rst_n),
    .CA            (CA),
    .PDX           (PDX),
    .PDE           (PDE),
    .NT_ODT        (NT_ODT),
    .current_cmd   (current_cmd),
    .current_cycle (current_cycle)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n         = 0;
    // CA            = 1'b0;
    // PDX           = 4'h1;
    // PDE           = 4'h2;
    // NT_ODT        = 4'h3;
    // current_cmd   = 4'h0;
    // current_cycle = 32'd0;
    #20;
    rst_n = 1;

    // Case 1: LEGAL — CA11=H during PDE, then PDX issued
    $display("[%0t] Case 1: CA11=H, PDE then PDX (legal)", $time);
    CA = 1'b1; current_cmd = PDE; #10;
    current_cmd = PDX; #30;
    current_cmd = 4'h0; #10;

    // Case 2: LEGAL — CA11=H during PDE, then NT_ODT (not allowed when CA11=H)
    $display("[%0t] Case 2: CA11=H, PDE then NT_ODT (LEGAL)", $time);
    CA = 1'b1; current_cmd = PDE; #10;
    current_cmd = NT_ODT; #30;
    current_cmd = 4'h0; #10;



    // Case 3: LEGAL — CA11=L during PDE (different constraint, not checked here)
    $display("[%0t] Case 3: CA11=L, PDE (no constraint in this checker)", $time);
    CA = 1'b0; current_cmd = PDE; #10;
    current_cmd = 4'h0;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end

endmodule
