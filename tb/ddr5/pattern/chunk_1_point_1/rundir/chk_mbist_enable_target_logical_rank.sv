module chk_mbist_enable_target_logical_rank (
  input  logic clk,
  input  logic rst_n,
  input logic MRW,
  input logic MR23_OP_4,
  input logic [3:0] MR14_OP_3_0,
  input logic CID,
  input logic [3:0] current_cmd
);

  // is_MBIST_enabled
  logic is_MBIST_enabled;
  assign is_MBIST_enabled = (MR23_OP_4 == 1'b1);

  // target_logical_rank_selected
  logic target_logical_rank_selected;
  assign target_logical_rank_selected = (MR14_OP_3_0 == CID);

  // Constraint: is_MBIST_enabled -> target_logical_rank_selected

  covergroup cg_mbist_enable_target_logical_rank @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_MBIST_enabled {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_consequence: coverpoint target_logical_rank_selected {
        bins holds = {1};
        bins fails = {0};
      }

      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_mbist_enable_target_logical_rank cg_inst = new();

endmodule