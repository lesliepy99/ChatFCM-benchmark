module chk_burst_length_write_pattern_mode (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] WRP,
  input logic [1:0] MR0_OP_1_0,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR0_OP_1_0
  localparam logic [1:0] MR0_OP_1_0_BL16         = 2'b00;
  localparam logic [1:0] MR0_OP_1_0_BC8_OTF      = 2'b01;
  localparam logic [1:0] MR0_OP_1_0_BL32         = 2'b10;
  localparam logic [1:0] MR0_OP_1_0_BL32_OTF     = 2'b11;

  // MR0_OP_1_0_legal
  logic MR0_OP_1_0_legal;
  assign MR0_OP_1_0_legal = (MR0_OP_1_0 == MR0_OP_1_0_BL16) || (MR0_OP_1_0 == MR0_OP_1_0_BL32);

  // is_write_pattern_mode
  logic is_write_pattern_mode;
  assign is_write_pattern_mode = (current_cmd == WRP);

  // Constraint: is_write_pattern_mode -> MR0_OP_1_0_legal

  covergroup cg_burst_length_write_pattern_mode @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_write_pattern_mode {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint MR0_OP_1_0 {
        bins legal_BL16     = {MR0_OP_1_0_BL16};
        bins legal_BL32     = {MR0_OP_1_0_BL32};
        bins illegal_BC8_OTF = {MR0_OP_1_0_BC8_OTF};
        bins illegal_BL32_OTF = {MR0_OP_1_0_BL32_OTF};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (binsof(cp_target.illegal_BC8_OTF) || binsof(cp_target.illegal_BL32_OTF));
      }

    endgroup
    cg_burst_length_write_pattern_mode cg_inst = new();

endmodule