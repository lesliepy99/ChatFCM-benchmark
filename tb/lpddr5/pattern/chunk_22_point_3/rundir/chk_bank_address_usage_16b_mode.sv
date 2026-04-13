module chk_bank_address_usage_16b_mode (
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
  assign BA_legal = (BA == 2'b00) || (BA == 2'b01) || (BA == 2'b10) || (BA == 2'b11);

  // is_16B_mode
  logic is_16B_mode;
  assign is_16B_mode = (bank_mode == bank_mode_16B);

  // Constraint: is_16B_mode -> BA_legal

  covergroup cg_bank_address_usage_16b_mode @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_16B_mode {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint BA {
        bins legal_0   = {2'b00};
        bins legal_1   = {2'b01};
        bins legal_2   = {2'b10};
        bins legal_3   = {2'b11};
        bins illegal_4 = {2'b100};
        bins illegal_5 = {2'b101};
        bins illegal_6 = {2'b110};
        bins illegal_7 = {2'b111};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (binsof(cp_target.illegal_4) || binsof(cp_target.illegal_5) || binsof(cp_target.illegal_6) || binsof(cp_target.illegal_7));
      }

    endgroup
    cg_bank_address_usage_16b_mode cg_inst = new();

endmodule