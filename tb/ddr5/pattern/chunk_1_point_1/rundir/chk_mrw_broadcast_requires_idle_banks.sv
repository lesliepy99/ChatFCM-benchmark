module chk_mrw_broadcast_requires_idle_banks (
  input  logic clk,
  input  logic rst_n,
  input logic MRW,
  input logic [3:0] current_cmd
);

  // all_banks_idle_on_all_ranks
  assign all_banks_idle_on_all_ranks = all_banks_idle_on_all_ranks;

  // is_MRW
  logic is_MRW;
  assign is_MRW = (current_cmd == CMD_MRW);

  // Constraint: is_MRW -> all_banks_idle_on_all_ranks

  covergroup cg_mrw_broadcast_requires_idle_banks @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_MRW {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_consequence: coverpoint all_banks_idle_on_all_ranks {
        bins holds = {1};
        bins fails = {0};
      }

      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_mrw_broadcast_requires_idle_banks cg_inst = new();

endmodule