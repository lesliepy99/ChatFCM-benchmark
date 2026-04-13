module chk_rdc_prohibited_in_mode_2 (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] RDC,
  input logic [0:0] MR13_OP_4,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR13_OP_4
  localparam logic [0:0] MR13_OP_4_DMI_output_behavior_follows_MR_setting_Read_DBI_Read_Link_ECC_and_Read_Data_Copy_default = 1'b0;
  localparam logic [0:0] MR13_OP_4_DMI_outputs_a_valid_data_if_Read_FIFO_Command_and_Read_DQ_Calibration_command_is_issued_when_Data_Mask_and_or_Write_DBI_are_enabled_even_though_Read_DBI_Read_Link_ECC_and_Read_Data_Copy_are_disabled = 1'b1;

  // MR13_OP_4_mode_2
  logic MR13_OP_4_mode_2;
  assign MR13_OP_4_mode_2 = (MR13_OP_4 == 1'b1);

  // rdc_issued
  logic rdc_issued;
  assign rdc_issued = (current_cmd == RDC);

  // Constraint: !(MR13_OP_4_mode_2 && rdc_issued)

  covergroup cg_rdc_prohibited_in_mode_2 @(posedge clk);
      option.per_instance = 1;

      cp_MR13_OP_4_mode_2: coverpoint MR13_OP_4_mode_2 {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_rdc_issued: coverpoint rdc_issued {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_MR13_OP_4_mode_2, cp_rdc_issued {
        bins only_MR13_OP_4_mode_2 = binsof(cp_MR13_OP_4_mode_2.active) && binsof(cp_rdc_issued.inactive);
        bins only_rdc_issued       = binsof(cp_MR13_OP_4_mode_2.inactive) && binsof(cp_rdc_issued.active);
        bins neither               = binsof(cp_MR13_OP_4_mode_2.inactive) && binsof(cp_rdc_issued.inactive);
        illegal_bins both          = binsof(cp_MR13_OP_4_mode_2.active) && binsof(cp_rdc_issued.active);
      }

    endgroup
    cg_rdc_prohibited_in_mode_2 cg_inst = new();

endmodule