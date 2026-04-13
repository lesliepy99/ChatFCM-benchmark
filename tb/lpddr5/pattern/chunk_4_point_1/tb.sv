module tb_chk_bl32_interleaved_mode;

  logic        clk;
  logic        rst_n;
  logic [0:0]  MR18_OP_7;
  logic [1:0]  MR3_OP_4_3;
  logic [3:0]  Read;
  logic [3:0]  Read32;
  logic [3:0]  Write;
  logic [3:0]  Write32;
  logic [3:0]  current_cmd;

  localparam logic [3:0] CMD_NOP     = 4'b0000;
  localparam logic [3:0] CMD_READ    = 4'b0110;
  localparam logic [3:0] CMD_READ32  = 4'b1000;
  localparam logic [3:0] CMD_WRITE   = 4'b0101;
  localparam logic [3:0] CMD_WRITE32 = 4'b1001;

  chk_bl32_interleaved_mode dut (
    .clk         (clk),
    .rst_n       (rst_n),
    .MR18_OP_7   (MR18_OP_7),
    .MR3_OP_4_3  (MR3_OP_4_3),
    .Read        (CMD_READ),
    .Read32      (CMD_READ32),
    .Write       (CMD_WRITE),
    .Write32     (CMD_WRITE32),
    .current_cmd (current_cmd)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    rst_n       = 0;
    current_cmd = CMD_NOP;
    MR18_OP_7   = 1'b0;   // CKR = 4:1
    MR3_OP_4_3  = 2'b00;  // BG mode
    #20;
    rst_n = 1;

    // Case 1: LEGAL — CKR=4:1, BG mode, Read32
    $display("[%0t] Case 1: CKR=4:1, BG mode, Read32 (legal)", $time);
    current_cmd = CMD_READ32;
    #10;
    current_cmd = CMD_NOP;
    #20;

    // Case 2: ILLEGAL — CKR=4:1, BG mode, Read (non-BL32)
    $display("[%0t] Case 2: CKR=4:1, BG mode, Read (ILLEGAL)", $time);
    current_cmd = CMD_READ;
    #10;
    current_cmd = CMD_NOP;
    #20;

    $display("\n========== ALL CASES DONE ==========");
    $finish;
  end



endmodule