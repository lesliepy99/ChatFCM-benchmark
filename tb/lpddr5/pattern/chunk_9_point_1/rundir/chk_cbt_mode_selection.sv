module chk_cbt_mode_selection (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR13_OP_6,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR13_OP_6
  localparam logic [0:0] MR13_OP_6_CBT_Training_Mode_1 = 1'b0;
  localparam logic [0:0] MR13_OP_6_CBT_Training_Mode_2 = 1'b1;

  // MR13_OP_6_legal
  logic MR13_OP_6_legal;
  assign MR13_OP_6_legal = (MR13_OP_6 == MR13_OP_6_CBT_Training_Mode_1) || (MR13_OP_6 == MR13_OP_6_CBT_Training_Mode_2);

  // Constraint: MR13_OP_6_legal

  covergroup cg_cbt_mode_selection @(posedge clk);
      option.per_instance = 1;

      cp_target: coverpoint MR13_OP_6 {
        bins legal_CBT_Training_Mode_1 = {MR13_OP_6_CBT_Training_Mode_1};
        bins legal_CBT_Training_Mode_2 = {MR13_OP_6_CBT_Training_Mode_2};
      }

    endgroup
    cg_cbt_mode_selection cg_inst = new();

endmodule