module chk_burst_length_options (
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR0_OP_1_0,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR0_OP_1_0
  localparam logic [1:0] MR0_OP_1_0_BL16          = 2'b00;
  localparam logic [1:0] MR0_OP_1_0_BC8_OTF       = 2'b01;
  localparam logic [1:0] MR0_OP_1_0_BL32          = 2'b10;
  localparam logic [1:0] MR0_OP_1_0_BL32_OTF      = 2'b11;

  // Burst_Length
  logic [1:0] Burst_Length;
  localparam logic [1:0] Burst_Length_BL16     = 2'b00;
  localparam logic [1:0] Burst_Length_BC8_OTF  = 2'b01;
  localparam logic [1:0] Burst_Length_BL32     = 2'b10;
  localparam logic [1:0] Burst_Length_BL32_OTF = 2'b11;
  assign Burst_Length = MR0_OP_1_0;

  // Burst_Length_legal
  logic Burst_Length_legal;
  assign Burst_Length_legal = (Burst_Length == Burst_Length_BL16) || (Burst_Length == Burst_Length_BC8_OTF) || (Burst_Length == Burst_Length_BL32) || (Burst_Length == Burst_Length_BL32_OTF);

  // Constraint: Burst_Length_legal

  covergroup cg_burst_length_options @(posedge clk);
      option.per_instance = 1;

      cp_target: coverpoint Burst_Length {
        bins legal_BL16     = {Burst_Length_BL16};
        bins legal_BC8_OTF  = {Burst_Length_BC8_OTF};
        bins legal_BL32     = {Burst_Length_BL32};
        bins legal_BL32_OTF = {Burst_Length_BL32_OTF};
      }

    endgroup
    cg_burst_length_options cg_inst = new();

endmodule