module chk_read_preamble_training_no_act (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR2_OP_0,
  input logic [3:0] ACT,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR2_OP_0
  localparam logic [0:0] MR2_OP_0_Normal_Mode_Default = 1'b0;
  localparam logic [0:0] MR2_OP_0_Read_Preamble_Training = 1'b1;

  // read_preamble_training_mode
  logic read_preamble_training_mode;
  assign read_preamble_training_mode = (MR2_OP_0 == MR2_OP_0_Read_Preamble_Training);

  // act_command_issued
  logic act_command_issued;
  assign act_command_issued = (current_cmd == ACT);

  // Constraint: !(read_preamble_training_mode && act_command_issued)

  covergroup cg_read_preamble_training_no_act @(posedge clk);
      option.per_instance = 1;

      cp_read_preamble_training_mode: coverpoint read_preamble_training_mode {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_act_command_issued: coverpoint act_command_issued {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_read_preamble_training_mode, cp_act_command_issued {
        bins only_read_preamble_training_mode = binsof(cp_read_preamble_training_mode.active) && binsof(cp_act_command_issued.inactive);
        bins only_act_command_issued          = binsof(cp_read_preamble_training_mode.inactive) && binsof(cp_act_command_issued.active);
        bins neither                          = binsof(cp_read_preamble_training_mode.inactive) && binsof(cp_act_command_issued.inactive);
        illegal_bins both                     = binsof(cp_read_preamble_training_mode.active) && binsof(cp_act_command_issued.active);
      }

    endgroup
    cg_read_preamble_training_no_act cg_inst = new();

endmodule
