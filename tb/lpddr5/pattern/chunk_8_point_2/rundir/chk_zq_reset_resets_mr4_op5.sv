module chk_zq_reset_resets_mr4_op5 (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR28_OP_0,
  input logic [0:0] MR4_OP_5,
  input logic [3:0] current_cmd
);

  // MR28_OP_0
  localparam logic [0:0] MR28_OP_0_Normal_Operation_Default = 1'b0;
  localparam logic [0:0] MR28_OP_0_ZQ_Reset = 1'b1;
  // MR4_OP_5
  localparam logic [0:0] MR4_OP_5_No_change_in_calibration_code_since_previous_ZQ_Latch_command = 1'b0;
  localparam logic [0:0] MR4_OP_5_Calibration_code_has_changed_since_previous_ZQ_Latch_command = 1'b1;

  // zq_reset
  logic [0:0] zq_reset;
  localparam logic [0:0] zq_reset_Normal_Operation_Default = 1'b0;
  localparam logic [0:0] zq_reset_ZQ_Reset = 1'b1;
  assign zq_reset = MR28_OP_0;

  // is_zq_reset
  logic is_zq_reset;
  assign is_zq_reset = (current_cmd == zq_reset);

  // mr4_op_5_is_reset
  logic mr4_op_5_is_reset;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) mr4_op_5_is_reset <= 1'b0;
    else if (is_zq_reset) mr4_op_5_is_reset <= 1'b1;
  end

  // Constraint: is_zq_reset -> mr4_op_5_is_reset

  covergroup cg_zq_reset_resets_mr4_op5 @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_zq_reset {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint mr4_op_5_is_reset {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_zq_reset_resets_mr4_op5 cg_inst = new();

endmodule