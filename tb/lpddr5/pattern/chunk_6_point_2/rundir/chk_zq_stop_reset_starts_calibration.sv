module chk_zq_stop_reset_starts_calibration (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR28_OP_1,
  input logic [3:0] current_cmd
);

  // MR28_OP_1
  localparam logic [0:0] MR28_OP_1_Normal_Operation_Default = 1'b0;
  localparam logic [0:0] MR28_OP_1_Background_ZQ_Calibration_is_halted_after_tZQSTOP = 1'b1;
  // calibration_sequence_starts
  assign calibration_sequence_starts = zq_stop_is_reset;

  // zq_stop
  logic [0:0] zq_stop;
  localparam logic [0:0] zq_stop_Normal_Operation_Default = 1'b0;
  localparam logic [0:0] zq_stop_Background_ZQ_Calibration_is_halted_after_tZQSTOP = 1'b1;
  assign zq_stop = MR28_OP_1;

  // zq_stop_is_reset
  logic zq_stop_is_reset;
  assign zq_stop_is_reset = (zq_stop == 1'b0);

  // Constraint: zq_stop_is_reset -> calibration_sequence_starts

  covergroup cg_zq_stop_reset_starts_calibration @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint zq_stop_is_reset {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_consequence: coverpoint calibration_sequence_starts {
        bins holds = {1};
        bins fails = {0};
      }

      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_zq_stop_reset_starts_calibration cg_inst = new();

endmodule