module chk_zq_reset_resets_mr28_op1 (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR28_OP_0,
  input logic [0:0] MR28_OP_1,
  input logic [3:0] current_cmd
);

  // MR28_OP_0
  localparam logic [0:0] MR28_OP_0_Normal_Operation_Default = 1'b0;
  localparam logic [0:0] MR28_OP_0_ZQ_Reset = 1'b1;
  // MR28_OP_1
  localparam logic [0:0] MR28_OP_1_Normal_Operation_Default = 1'b0;
  localparam logic [0:0] MR28_OP_1_Background_ZQ_Calibration_is_halted_after_tZQSTOP = 1'b1;

  // zq_reset
  logic [0:0] zq_reset;
  localparam logic [0:0] zq_reset_Normal_Operation_Default = 1'b0;
  localparam logic [0:0] zq_reset_ZQ_Reset = 1'b1;
  assign zq_reset = MR28_OP_0;

  // mr28_op_1_is_reset
  logic mr28_op_1_is_reset;
  assign mr28_op_1_is_reset = (MR28_OP_1 == 1'b0);

  // is_zq_reset
  logic is_zq_reset;
  assign is_zq_reset = (current_cmd == zq_reset);

  // Constraint: is_zq_reset -> mr28_op_1_is_reset

  covergroup cg_zq_reset_resets_mr28_op1 @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_zq_reset {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_consequence: coverpoint mr28_op_1_is_reset {
        bins holds = {1};
        bins fails = {0};
      }

      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_zq_reset_resets_mr28_op1 cg_inst = new();

endmodule