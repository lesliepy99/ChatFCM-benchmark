module chk_refresh_operation_modes (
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

  // Normal_Refresh_Mode
  logic [0:0] Normal_Refresh_Mode;
  localparam logic [0:0] Normal_Refresh_Mode_Normal_Refresh_Mode_tRFC1 = 1'b0;
  assign Normal_Refresh_Mode = MR4_OP_4;

  // Fine_Granularity_Refresh_Mode
  logic [0:0] Fine_Granularity_Refresh_Mode;
  localparam logic [0:0] Fine_Granularity_Refresh_Mode_Normal_Refresh_Mode_tRFC1 = 1'b0;
  localparam logic [0:0] Fine_Granularity_Refresh_Mode_Fine_Granularity_Refresh_Mode_tRFC2 = 1'b1;
  assign Fine_Granularity_Refresh_Mode = MR4_OP_4;

  // REFab_legal
  logic REFab_legal;
  assign REFab_legal = (current_cmd == REFab) && (Normal_Refresh_Mode == 1'b0 || Fine_Granularity_Refresh_Mode == 1'b1);

  // Constraint: REFab_legal

  covergroup cg_refresh_operation_modes @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint REFab_legal {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint MR4_OP_4 {
        bins legal_Normal_Refresh_Mode_tRFC1 = {MR4_OP_4_Normal_Refresh_Mode_tRFC1};
        bins legal_Fine_Granularity_Refresh_Mode_tRFC2 = {MR4_OP_4_Fine_Granularity_Refresh_Mode_tRFC2};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (binsof(cp_target.legal_Normal_Refresh_Mode_tRFC1));
      }

    endgroup
    cg_refresh_operation_modes cg_inst = new();

endmodule