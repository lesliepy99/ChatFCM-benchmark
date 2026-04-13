module chk_dmi_output_behavior_mode_selection (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR0_OP_4,
  input logic [0:0] MR13_OP_4
);


  // MR0_OP_4
  localparam logic [0:0] MR0_OP_4_Device_only_supports_DMI_Behavior_mode1 = 1'b0;
  localparam logic [0:0] MR0_OP_4_Device_supports_both_DMI_Behavior_mode1_2_and_mode_selection = 1'b1;
  // MR13_OP_4
  localparam logic [0:0] MR13_OP_4_DMI_output_behavior_follows_MR_setting_Read_DBI_Read_Link_ECC_and_Read_Data_Copy_default = 1'b0;
  localparam logic [0:0] MR13_OP_4_DMI_outputs_a_valid_data_if_Read_FIFO_Command_and_Read_DQ_Calibration_command_is_issued_when_Data_Mask_and_or_Write_DBI_are_enabled_even_though_Read_DBI_Read_Link_ECC_and_Read_Data_Copy_are_disabled = 1'b1;


  // is_MR0_OP_4_1B
  logic is_MR0_OP_4_1B;
  assign is_MR0_OP_4_1B = (MR0_OP_4 == MR0_OP_4_Device_supports_both_DMI_Behavior_mode1_2_and_mode_selection);


  // MR13_OP_4_legal
  logic MR13_OP_4_legal;
  assign MR13_OP_4_legal = (MR13_OP_4 == 1'b0) || (MR13_OP_4 == 1'b1);


  // Constraint: is_MR0_OP_4_1B -> MR13_OP_4_legal


  covergroup cg_dmi_output_behavior_mode_selection @(posedge clk);
      option.per_instance = 1;


      cp_condition: coverpoint is_MR0_OP_4_1B {
        bins true_case  = {1};
        bins false_case = {0};
      }


      cp_target: coverpoint MR13_OP_4 {
        bins legal_0   = {MR13_OP_4_DMI_output_behavior_follows_MR_setting_Read_DBI_Read_Link_ECC_and_Read_Data_Copy_default};
        bins legal_1   = {MR13_OP_4_DMI_outputs_a_valid_data_if_Read_FIFO_Command_and_Read_DQ_Calibration_command_is_issued_when_Data_Mask_and_or_Write_DBI_are_enabled_even_though_Read_DBI_Read_Link_ECC_and_Read_Data_Copy_are_disabled};
      }


      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && !binsof(cp_target.legal_0) && !binsof(cp_target.legal_1);
      }


    endgroup
    cg_dmi_output_behavior_mode_selection cg_inst = new();


endmodule