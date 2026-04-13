module chk_bl32_interleaved_mode (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR18_OP_7,
  input logic [1:0] MR3_OP_4_3,
  input logic [3:0] Read,
  input logic [3:0] Read32,
  input logic [3:0] Write,
  input logic [3:0] Write32,
  input logic [3:0] current_cmd
);

  // MR18_OP_7
  localparam logic [0:0] MR18_OP_7_4_1_RATIO = 1'b0;
  localparam logic [0:0] MR18_OP_7_2_1_RATIO = 1'b1;
  // MR3_OP_4_3
  localparam logic [1:0] MR3_OP_4_3_BG       = 2'b00;
  localparam logic [1:0] MR3_OP_4_3_8B       = 2'b01;
  localparam logic [1:0] MR3_OP_4_3_16B      = 2'b10;
  localparam logic [1:0] MR3_OP_4_3_Reserved = 2'b11;

  // CKR
  logic [0:0] CKR;
  localparam logic [0:0] CKR_4_1_RATIO = 1'b0;
  localparam logic [0:0] CKR_2_1_RATIO = 1'b1;
  assign CKR = MR18_OP_7;

  // bank_mode
  logic [1:0] bank_mode;
  localparam logic [1:0] bank_mode_BG       = 2'b00;
  localparam logic [1:0] bank_mode_8B       = 2'b01;
  localparam logic [1:0] bank_mode_16B      = 2'b10;
  localparam logic [1:0] bank_mode_Reserved = 2'b11;
  assign bank_mode = MR3_OP_4_3;

  // burst_length
  logic [0:0] burst_length;
  localparam logic [0:0] burst_length_16 = 1'b0;
  localparam logic [0:0] burst_length_32 = 1'b1;
  assign burst_length = current_cmd;

  // is_bg_mode_and_ckr_4_1
  logic is_bg_mode_and_ckr_4_1;
  assign is_bg_mode_and_ckr_4_1 = (bank_mode == bank_mode_BG) && (CKR == CKR_4_1_RATIO);

  // burst_length_legal
  logic burst_length_legal;
  assign burst_length_legal = (burst_length == burst_length_32);

  // Constraint: is_bg_mode_and_ckr_4_1 -> burst_length_legal

  covergroup cg_bl32_interleaved_mode @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_bg_mode_and_ckr_4_1 {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint burst_length {
        bins legal_32   = {burst_length_32};
        bins illegal_16 = {burst_length_16};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (binsof(cp_target.illegal_16));
      }

    endgroup
    cg_bl32_interleaved_mode cg_inst = new();

endmodule