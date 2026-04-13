module chk_allowed_commands_in_continuous_burst_mode (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR25_OP_3,
  input logic [7:0] MR31_OP_7_0,
  input logic [3:0] MRR,
  input logic [3:0] MRW,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR25_OP_3
  localparam logic [0:0] MR25_OP_3_MRR_COMMAND_BASED = 1'b0;
  localparam logic [0:0] MR25_OP_3_CONTINUOUS_BURST_OUTPUT = 1'b1;

  // continuous_burst_mode_active
  logic continuous_burst_mode_active;
  assign continuous_burst_mode_active = (MR25_OP_3 == MR25_OP_3_CONTINUOUS_BURST_OUTPUT);

  // valid_command_in_continuous_burst_mode
  logic valid_command_in_continuous_burst_mode;
  assign valid_command_in_continuous_burst_mode = (current_cmd == MRR && MR31_OP_7_0) || (current_cmd == MRW && MR25_OP_3 == 0);

  // invalid_command_in_continuous_burst_mode
  logic invalid_command_in_continuous_burst_mode;
  assign invalid_command_in_continuous_burst_mode = !valid_command_in_continuous_burst_mode;

  // Constraint: continuous_burst_mode_active -> !(invalid_command_in_continuous_burst_mode)

  covergroup cg_allowed_commands_in_continuous_burst_mode @(posedge clk);
      option.per_instance = 1;

      cp_continuous_burst_mode_active: coverpoint continuous_burst_mode_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_invalid_command_in_continuous_burst_mode: coverpoint invalid_command_in_continuous_burst_mode {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_continuous_burst_mode_active, cp_invalid_command_in_continuous_burst_mode {
        bins only_continuous_burst_mode_active = binsof(cp_continuous_burst_mode_active.active) && binsof(cp_invalid_command_in_continuous_burst_mode.inactive);
        bins only_invalid_command_in_continuous_burst_mode = binsof(cp_continuous_burst_mode_active.inactive) && binsof(cp_invalid_command_in_continuous_burst_mode.active);
        bins neither = binsof(cp_continuous_burst_mode_active.inactive) && binsof(cp_invalid_command_in_continuous_burst_mode.inactive);
        illegal_bins both = binsof(cp_continuous_burst_mode_active.active) && binsof(cp_invalid_command_in_continuous_burst_mode.active);
      }

    endgroup
    cg_allowed_commands_in_continuous_burst_mode cg_inst = new();

endmodule