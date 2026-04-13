module chk_rdqs_pre_amble_length_and_type (
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR10_OP_5_4,
  input logic [0:0] MR10_OP_1
);

  // MR10_OP_5_4
  localparam logic [1:0] MR10_OP_5_4_Static_4_tWCK_Toggle_0_Default = 2'b00;
  localparam logic [1:0] MR10_OP_5_4_Static_2_tWCK_Toggle_2_tWCK = 2'b01;
  localparam logic [1:0] MR10_OP_5_4_Static_0_Toggle_4_tWCK = 2'b10;
  localparam logic [1:0] MR10_OP_5_4_Static_tRDQS_PRE_Toggle_4_tWCK = 2'b11;
  // MR10_OP_1
  localparam logic [0:0] MR10_OP_1_Follow_MR10_OP_5_4 = 1'b0;
  localparam logic [0:0] MR10_OP_1_Ignore_MR10_OP_5_4_and_Static_tRDQS_PRE_plus_2_tWCK_Toggle_2_tWCK = 1'b1;

  // RDQS_pre_amble_legal
  logic RDQS_pre_amble_legal;
  assign RDQS_pre_amble_legal = (MR10_OP_1 == 1'b0 && (MR10_OP_5_4 == 2'b00 || MR10_OP_5_4 == 2'b01 || MR10_OP_5_4 == 2'b10 || MR10_OP_5_4 == 2'b11)) || (MR10_OP_1 == 1'b1);

  // Constraint: RDQS_pre_amble_legal

  covergroup cg_rdqs_pre_amble_length_and_type @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint MR10_OP_1 {
        bins true_case  = {1'b1};
        bins false_case = {1'b0};
      }

      cp_target: coverpoint MR10_OP_5_4 {
        bins legal_00 = {MR10_OP_5_4_Static_4_tWCK_Toggle_0_Default};
        bins legal_01 = {MR10_OP_5_4_Static_2_tWCK_Toggle_2_tWCK};
        bins legal_10 = {MR10_OP_5_4_Static_0_Toggle_4_tWCK};
        bins legal_11 = {MR10_OP_5_4_Static_tRDQS_PRE_Toggle_4_tWCK};
      }

      cx_cond_x_target: cross cp_condition, cp_target;

    endgroup
    cg_rdqs_pre_amble_length_and_type cg_inst = new();

endmodule