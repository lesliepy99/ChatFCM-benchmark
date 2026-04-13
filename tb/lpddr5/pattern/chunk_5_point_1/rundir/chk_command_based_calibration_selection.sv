module chk_command_based_calibration_selection (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR28_OP_5,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR28_OP_5
  localparam logic [0:0] MR28_OP_5_Background_ZQ_Calibration_Default = 1'b0;
  localparam logic [0:0] MR28_OP_5_Command_Based_ZQ_Calibration = 1'b1;

  // zq_mode
  logic [0:0] zq_mode;
  localparam logic [0:0] zq_mode_Background_ZQ_Calibration_Default = 1'b0;
  localparam logic [0:0] zq_mode_Command_Based_ZQ_Calibration = 1'b1;
  assign zq_mode = MR28_OP_5;

  // mr28_op_5_is_1
  logic mr28_op_5_is_1;
  assign mr28_op_5_is_1 = (MR28_OP_5 == 1'b1);

  // zq_mode_is_command_based
  logic zq_mode_is_command_based;
  assign zq_mode_is_command_based = (zq_mode == zq_mode_Command_Based_ZQ_Calibration);

  // Constraint: mr28_op_5_is_1 -> zq_mode_is_command_based

  covergroup cg_command_based_calibration_selection @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint mr28_op_5_is_1 {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint zq_mode_is_command_based {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_command_based_calibration_selection cg_inst = new();

endmodule