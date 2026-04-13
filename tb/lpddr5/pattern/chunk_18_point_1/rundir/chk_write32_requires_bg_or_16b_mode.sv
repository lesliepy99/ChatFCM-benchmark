module chk_write32_requires_bg_or_16b_mode (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] Write32,
  input logic [1:0] MR3_OP_4_3,
  input logic [3:0] current_cmd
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

  // is_Write32
  logic is_Write32;
  assign is_Write32 = (current_cmd == Write32);

  // bank_mode_is_BG_or_16B
  logic bank_mode_is_BG_or_16B;
  assign bank_mode_is_BG_or_16B = (bank_mode == bank_mode_BG) || (bank_mode == bank_mode_16B);

  // Constraint: is_Write32 -> bank_mode_is_BG_or_16B

  covergroup cg_write32_requires_bg_or_16b_mode @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_Write32 {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_consequence: coverpoint bank_mode_is_BG_or_16B {
        bins holds = {1};
        bins fails = {0};
      }

      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_write32_requires_bg_or_16b_mode cg_inst = new();

endmodule