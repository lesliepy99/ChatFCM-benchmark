module chk_bank_address_usage_8b_mode (
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR3_OP_4_3,
  input logic [3:0] BA
);

  // MR3_OP_4_3
  localparam logic [1:0] MR3_OP_4_3_BG_Mode  = 2'b00;
  localparam logic [1:0] MR3_OP_4_3_8B_Mode  = 2'b01;
  localparam logic [1:0] MR3_OP_4_3_16B_Mode = 2'b10;
  localparam logic [1:0] MR3_OP_4_3_Reserved = 2'b11;

  // bank_mode
  logic [1:0] bank_mode;
  localparam logic [1:0] bank_mode_BG_Mode  = 2'b00;
  localparam logic [1:0] bank_mode_8B_Mode  = 2'b01;
  localparam logic [1:0] bank_mode_16B_Mode = 2'b10;
  assign bank_mode = MR3_OP_4_3;

  // BA_legal
  logic BA_legal;
  assign BA_legal = (BA == 3'b000) || (BA == 3'b001) || (BA == 3'b010);

  // is_8B_mode
  logic is_8B_mode;
  assign is_8B_mode = (bank_mode == bank_mode_8B_Mode);

  // Constraint: is_8B_mode -> BA_legal

  covergroup cg_bank_address_usage_8b_mode @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_8B_mode {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint BA {
        bins legal_000   = {3'b000};
        bins legal_001   = {3'b001};
        bins legal_010   = {3'b010};
        bins illegal_011 = {3'b011};
        bins illegal_100 = {3'b100};
        bins illegal_101 = {3'b101};
        bins illegal_110 = {3'b110};
        bins illegal_111 = {3'b111};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (binsof(cp_target.illegal_011) ||
                                             binsof(cp_target.illegal_100) ||
                                             binsof(cp_target.illegal_101) ||
                                             binsof(cp_target.illegal_110) ||
                                             binsof(cp_target.illegal_111));
      }

    endgroup
    cg_bank_address_usage_8b_mode cg_inst = new();

endmodule