module chk_dm_disabled_wr_partial_high (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] WR_Partial,
  input logic [0:0] MR5_OP_5
);

  // MR5_OP_5
  localparam logic [0:0] MR5_OP_5_Disable = 1'b0;
  localparam logic [0:0] MR5_OP_5_Enable  = 1'b1;

  // wr_partial_is_high
  logic wr_partial_is_high;
  assign wr_partial_is_high = (WR_Partial == 1'b1);

  // mr5_op_5_is_0
  logic mr5_op_5_is_0;
  assign mr5_op_5_is_0 = (MR5_OP_5 == MR5_OP_5_Disable);

  // Constraint: mr5_op_5_is_0 -> wr_partial_is_high

  covergroup cg_dm_disabled_wr_partial_high @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint mr5_op_5_is_0 {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_consequence: coverpoint wr_partial_is_high {
        bins holds = {1};
        bins fails = {0};
      }

      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_dm_disabled_wr_partial_high cg_inst = new();

endmodule