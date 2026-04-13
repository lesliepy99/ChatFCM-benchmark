module chk_lpddr5x_bank_mode_options (
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR8_OP_1_0,
  input logic [1:0] MR3_OP_4_3
);

  // MR8_OP_1_0
  localparam logic [1:0] MR8_OP_1_0_S32_32n_pre_fetch_8Banks_S16_SDRAM_16n_pre_fetch_4Bank_Groups_S16_SDRAM_16n_pre_fetch_16_Banks = 2'b00;
  localparam logic [1:0] MR8_OP_1_0_LPDDR5X_SDRAM_Support_Range_Up_to_8533Mbps = 2'b01;
  localparam logic [1:0] MR8_OP_1_0_LPDDR5X_SDRAM_Support_Range_Up_to_9600Mbps = 2'b10;
  localparam logic [1:0] MR8_OP_1_0_RFU = 2'b11;
  // MR3_OP_4_3
  localparam logic [1:0] MR3_OP_4_3_BG       = 2'b00;
  localparam logic [1:0] MR3_OP_4_3_8B       = 2'b01;
  localparam logic [1:0] MR3_OP_4_3_16B      = 2'b10;
  localparam logic [1:0] MR3_OP_4_3_Reserved = 2'b11;

  // is_lpddr5x_sdram
  logic is_lpddr5x_sdram;
  assign is_lpddr5x_sdram = (MR8_OP_1_0 == MR8_OP_1_0_LPDDR5X_SDRAM_Support_Range_Up_to_8533Mbps) || (MR8_OP_1_0 == MR8_OP_1_0_LPDDR5X_SDRAM_Support_Range_Up_to_9600Mbps);

  // bank_mode
  logic [1:0] bank_mode;
  localparam logic [1:0] bank_mode_BG       = 2'b00;
  localparam logic [1:0] bank_mode_8B       = 2'b01;
  localparam logic [1:0] bank_mode_16B      = 2'b10;
  localparam logic [1:0] bank_mode_Reserved = 2'b11;
  assign bank_mode = MR3_OP_4_3;

  // bank_mode_legal
  logic bank_mode_legal;
  assign bank_mode_legal = (bank_mode == bank_mode_BG) || (bank_mode == bank_mode_16B);

  // Constraint: is_lpddr5x_sdram -> bank_mode_legal

  covergroup cg_lpddr5x_bank_mode_options @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_lpddr5x_sdram {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint bank_mode {
        bins legal_BG       = {bank_mode_BG};
        bins legal_16B      = {bank_mode_16B};
        bins illegal_8B     = {bank_mode_8B};
        bins illegal_Reserved = {bank_mode_Reserved};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (binsof(cp_target.illegal_8B) || binsof(cp_target.illegal_Reserved));
      }

    endgroup
    cg_lpddr5x_bank_mode_options cg_inst = new();

endmodule