module chk_refsb_allowed_in_fgr_mode (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR4_OP_4,
  input logic [3:0] REFsb,
  input logic [3:0] current_cmd
);

  // MR4_OP_4
  localparam logic [0:0] MR4_OP_4_Normal_Refresh_Mode_tRFC1 = 1'b0;
  localparam logic [0:0] MR4_OP_4_Fine_Granularity_Refresh_Mode_tRFC2 = 1'b1;

  // Fine_Granularity_Refresh_Mode
  logic [0:0] Fine_Granularity_Refresh_Mode;
  localparam logic [0:0] Fine_Granularity_Refresh_Mode_Normal_Refresh_Mode_tRFC1 = 1'b0;
  localparam logic [0:0] Fine_Granularity_Refresh_Mode_Fine_Granularity_Refresh_Mode_tRFC2 = 1'b1;
  assign Fine_Granularity_Refresh_Mode = MR4_OP_4;

  // is_REFsb
  logic is_REFsb;
  assign is_REFsb = (current_cmd == REFsb);

  // fgr_mode_is_enabled
  logic fgr_mode_is_enabled;
  assign fgr_mode_is_enabled = (Fine_Granularity_Refresh_Mode == 1'b1);

  // Constraint: is_REFsb -> fgr_mode_is_enabled

  covergroup cg_refsb_allowed_in_fgr_mode @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_REFsb {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_consequence: coverpoint fgr_mode_is_enabled {
        bins holds = {1};
        bins fails = {0};
      }

      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_refsb_allowed_in_fgr_mode cg_inst = new();

endmodule