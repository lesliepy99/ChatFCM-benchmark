module chk_zq_stop_halts_calibration (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR28_OP_1,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR28_OP_1
  localparam logic [0:0] MR28_OP_1_Normal_Operation_Default = 1'b0;
  localparam logic [0:0] MR28_OP_1_Background_ZQ_Calibration_is_halted_after_tZQSTOP = 1'b1;
  // calibration_activity_halted
  assign calibration_activity_halted = zq_stop_is_set;

  // zq_stop
  logic [0:0] zq_stop;
  localparam logic [0:0] zq_stop_Normal_Operation_Default = 1'b0;
  localparam logic [0:0] zq_stop_Background_ZQ_Calibration_is_halted_after_tZQSTOP = 1'b1;
  assign zq_stop = MR28_OP_1;

  // zq_stop_is_set
  logic zq_stop_is_set;
  assign zq_stop_is_set = zq_stop;

  // Constraint: zq_stop_is_set -> calibration_activity_halted

  covergroup cg_zq_stop_halts_calibration @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint zq_stop_is_set {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint calibration_activity_halted {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_zq_stop_halts_calibration cg_inst = new();

endmodule