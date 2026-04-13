module chk_bank_group_address_usage_bg_mode (
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR3_OP_4_3,
  input logic [1:0] BG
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

  // BG_legal
  logic BG_legal;
  assign BG_legal = (BG == 2'b00) || (BG == 2'b01) || (BG == 2'b10) || (BG == 2'b11);

  // is_BG_mode
  logic is_BG_mode;
  assign is_BG_mode = (bank_mode == bank_mode_BG_Mode);

  // Constraint: is_BG_mode -> BG_legal

  covergroup cg_bank_group_address_usage_bg_mode @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_BG_mode {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint BG {
        bins legal_0 = {2'b00};
        bins legal_1 = {2'b01};
        bins legal_2 = {2'b10};
        bins legal_3 = {2'b11};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (binsof(cp_target) intersect {2'b00, 2'b01, 2'b10, 2'b11} == 0);
      }

    endgroup
    cg_bank_group_address_usage_bg_mode cg_inst = new();

endmodule