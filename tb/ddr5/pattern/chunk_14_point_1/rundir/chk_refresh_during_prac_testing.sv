module chk_refresh_during_prac_testing (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR71_OP_5,
  input logic [3:0] REFab,
  input logic [3:0] REFpb,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // PRAC_Testing
  logic [0:0] PRAC_Testing;
  localparam logic [0:0] PRAC_Testing_Disabled = 1'b0;
  localparam logic [0:0] PRAC_Testing_Enabled  = 1'b1;
  assign PRAC_Testing = MR71_OP_5;

  // refresh_command
  logic refresh_command;
  assign refresh_command = (current_cmd == REFab) || (current_cmd == REFpb);

  // prac_testing_active
  logic prac_testing_active;
  assign prac_testing_active = PRAC_Testing;

  // Constraint: !(refresh_command && prac_testing_active)

  covergroup cg_refresh_during_prac_testing @(posedge clk);
      option.per_instance = 1;

      cp_refresh_command: coverpoint refresh_command {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_prac_testing_active: coverpoint prac_testing_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_refresh_command, cp_prac_testing_active {
        bins only_refresh_command = binsof(cp_refresh_command.active)   && binsof(cp_prac_testing_active.inactive);
        bins only_prac_testing    = binsof(cp_refresh_command.inactive) && binsof(cp_prac_testing_active.active);
        bins neither              = binsof(cp_refresh_command.inactive) && binsof(cp_prac_testing_active.inactive);
        illegal_bins both         = binsof(cp_refresh_command.active)   && binsof(cp_prac_testing_active.active);
      }

    endgroup
    cg_refresh_during_prac_testing cg_inst = new();

endmodule
