module chk_zq_stop_enabled_in_background_calibration (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR28_OP_1,
  input logic [0:0] MR28_OP_5
);

  // MR28_OP_1
  localparam logic [0:0] MR28_OP_1_Normal_Operation_Default = 1'b0;
  localparam logic [0:0] MR28_OP_1_Background_ZQ_Calibration_is_halted_after_tZQSTOP = 1'b1;
  // MR28_OP_5
  localparam logic [0:0] MR28_OP_5_Background_ZQ_Calibration_Default = 1'b0;
  localparam logic [0:0] MR28_OP_5_Command_Based_ZQ_Calibration = 1'b1;

  // zq_stop
  logic [0:0] zq_stop;
  localparam logic [0:0] zq_stop_Normal_Operation_Default = 1'b0;
  localparam logic [0:0] zq_stop_Background_ZQ_Calibration_is_halted_after_tZQSTOP = 1'b1;
  assign zq_stop = MR28_OP_1;

  // zq_mode
  logic [0:0] zq_mode;
  localparam logic [0:0] zq_mode_Background_ZQ_Calibration_Default = 1'b0;
  localparam logic [0:0] zq_mode_Command_Based_ZQ_Calibration = 1'b1;
  assign zq_mode = MR28_OP_5;

  // zq_stop_is_enabled
  logic zq_stop_is_enabled;
  assign zq_stop_is_enabled = (zq_stop == zq_stop_Background_ZQ_Calibration_is_halted_after_tZQSTOP);

  // zq_mode_is_background_calibration
  logic zq_mode_is_background_calibration;
  assign zq_mode_is_background_calibration = (zq_mode == zq_mode_Background_ZQ_Calibration_Default);

  // Constraint: zq_mode_is_background_calibration -> zq_stop_is_enabled

  covergroup cg_zq_stop_enabled_in_background_calibration @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint zq_mode_is_background_calibration {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint zq_stop_is_enabled {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_zq_stop_enabled_in_background_calibration cg_inst = new();

endmodule