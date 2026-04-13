module chk_wr_partial_low_with_dm_n (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] WR_Partial,
  input logic [3:0] WR,
  input logic DM_n,
  input logic [3:0] current_cmd
);

  // wr_partial_is_low
  logic wr_partial_is_low;
  assign wr_partial_is_low = (WR_Partial == 1'b0);

  // dm_n_is_used
  logic dm_n_is_used;
  assign dm_n_is_used = DM_n;

  // is_WR
  logic is_WR;
  assign is_WR = (current_cmd == WR);

  // Constraint: is_WR && wr_partial_is_low -> dm_n_is_used

  covergroup cg_wr_partial_low_with_dm_n @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint (is_WR && wr_partial_is_low) {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_consequence: coverpoint dm_n_is_used {
        bins holds = {1};
        bins fails = {0};
      }

      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_wr_partial_low_with_dm_n cg_inst = new();

endmodule