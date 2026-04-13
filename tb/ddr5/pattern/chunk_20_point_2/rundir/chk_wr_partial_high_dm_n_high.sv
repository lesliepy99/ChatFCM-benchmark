module chk_wr_partial_high_dm_n_high (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] WR_Partial,
  input logic [3:0] WR,
  input logic DM_n,
  input logic [3:0] current_cmd
);

  // WR_Partial_is_High
  logic WR_Partial_is_High;
  assign WR_Partial_is_High = WR_Partial;

  // DM_n_is_High
  logic DM_n_is_High;
  assign DM_n_is_High = DM_n;

  // is_WR
  logic is_WR;
  assign is_WR = (current_cmd == WR);

  // Constraint: is_WR && WR_Partial_is_High -> DM_n_is_High

  covergroup cg_wr_partial_high_dm_n_high @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint (is_WR && WR_Partial_is_High) {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_consequence: coverpoint DM_n_is_High {
        bins holds = {1};
        bins fails = {0};
      }

      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_wr_partial_high_dm_n_high cg_inst = new();

endmodule