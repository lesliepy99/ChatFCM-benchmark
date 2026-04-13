module chk_same_bank_refresh_mode (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR4_OP_4,
  input logic [3:0] REFab,
  input logic [3:0] REFsb,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR4_OP_4
  localparam logic [0:0] MR4_OP_4_Normal_Refresh_Mode_tRFC1 = 1'b0;
  localparam logic [0:0] MR4_OP_4_Fine_Granularity_Refresh_Mode_tRFC2 = 1'b1;

  // Fine_Granularity_Refresh_Mode
  logic [0:0] Fine_Granularity_Refresh_Mode;
  assign Fine_Granularity_Refresh_Mode = MR4_OP_4;

  // is_REFsb
  logic is_REFsb;
  assign is_REFsb = (current_cmd == REFsb);

  // is_fine_granularity_refresh_mode
  logic is_fine_granularity_refresh_mode;
  assign is_fine_granularity_refresh_mode = (Fine_Granularity_Refresh_Mode == 1'b1);

  // Constraint: is_fine_granularity_refresh_mode -> is_REFsb

  covergroup cg_same_bank_refresh_mode @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_fine_granularity_refresh_mode {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint current_cmd {
        bins legal_REFsb    = {REFsb};
        bins legal_REFab    = {REFab};
        bins illegal_others = default;
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_target.illegal_others);
      }

    endgroup
    cg_same_bank_refresh_mode cg_inst = new();

endmodule
