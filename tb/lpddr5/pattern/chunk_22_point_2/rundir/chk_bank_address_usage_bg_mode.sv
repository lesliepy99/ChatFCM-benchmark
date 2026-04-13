module chk_bank_address_usage_bg_mode (
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR3_OP_4_3,
  input logic [3:0] BA
);

  // MR3_OP_4_3
  localparam logic [1:0] MR3_OP_4_3_BG       = 2'b00;
  localparam logic [1:0] MR3_OP_4_3_8B       = 2'b01;
  localparam logic [1:0] MR3_OP_4_3_16B      = 2'b10;
  localparam logic [1:0] MR3_OP_4_3_Reserved = 2'b11;

  // bank_mode
  logic [1:0] bank_mode;
  localparam logic [1:0] bank_mode_BG  = 2'b00;
  localparam logic [1:0] bank_mode_8B  = 2'b01;
  localparam logic [1:0] bank_mode_16B = 2'b10;
  assign bank_mode = MR3_OP_4_3;

  // BA_legal
  logic BA_legal;
  assign BA_legal = (BA == 2'b00) || (BA == 2'b01);

  // is_BG_mode
  logic is_BG_mode;
  assign is_BG_mode = (bank_mode == bank_mode_BG);

  // Constraint: is_BG_mode -> BA_legal

  covergroup cg_bank_address_usage_bg_mode @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_BG_mode {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint BA {
        bins legal_0   = {4'b0000};
        bins legal_1   = {4'b0001};
        bins illegal_2 = {4'b0010};
        bins illegal_3 = {4'b0011};
        bins illegal_4 = {4'b0100};
        bins illegal_5 = {4'b0101};
        bins illegal_6 = {4'b0110};
        bins illegal_7 = {4'b0111};
        bins illegal_8 = {4'b1000};
        bins illegal_9 = {4'b1001};
        bins illegal_10 = {4'b1010};
        bins illegal_11 = {4'b1011};
        bins illegal_12 = {4'b1100};
        bins illegal_13 = {4'b1101};
        bins illegal_14 = {4'b1110};
        bins illegal_15 = {4'b1111};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (
            binsof(cp_target.illegal_2) ||
            binsof(cp_target.illegal_3) ||
            binsof(cp_target.illegal_4) ||
            binsof(cp_target.illegal_5) ||
            binsof(cp_target.illegal_6) ||
            binsof(cp_target.illegal_7) ||
            binsof(cp_target.illegal_8) ||
            binsof(cp_target.illegal_9) ||
            binsof(cp_target.illegal_10) ||
            binsof(cp_target.illegal_11) ||
            binsof(cp_target.illegal_12) ||
            binsof(cp_target.illegal_13) ||
            binsof(cp_target.illegal_14) ||
            binsof(cp_target.illegal_15)
          );
      }

    endgroup
    cg_bank_address_usage_bg_mode cg_inst = new();

endmodule