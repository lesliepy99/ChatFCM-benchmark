module chk_precharge_3ds_target (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] PREpb,
  input logic [3:0] PREab,
  input logic [3:0] PREsb,
  input logic [2:0] BG,
  input logic [1:0] BA,
  input logic [3:0] CID,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // CID_legal
  logic CID_legal;
  assign CID_legal = CID == 4'b0000 || CID == 4'b0001 || CID == 4'b0010 || CID == 4'b0011 ||
                     CID == 4'b0100 || CID == 4'b0101 || CID == 4'b0110 || CID == 4'b0111 ||
                     CID == 4'b1000 || CID == 4'b1001 || CID == 4'b1010 || CID == 4'b1011 ||
                     CID == 4'b1100 || CID == 4'b1101 || CID == 4'b1110 || CID == 4'b1111;

  // is_precharge_command
  logic is_precharge_command;
  assign is_precharge_command = (current_cmd == PREpb) || (current_cmd == PREab) || (current_cmd == PREsb);

  // Constraint: is_precharge_command -> CID_legal

  covergroup cg_precharge_3ds_target @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_precharge_command {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint CID {
        bins legal_0  = {4'b0000};
        bins legal_1  = {4'b0001};
        bins legal_2  = {4'b0010};
        bins legal_3  = {4'b0011};
        bins legal_4  = {4'b0100};
        bins legal_5  = {4'b0101};
        bins legal_6  = {4'b0110};
        bins legal_7  = {4'b0111};
        bins legal_8  = {4'b1000};
        bins legal_9  = {4'b1001};
        bins legal_10 = {4'b1010};
        bins legal_11 = {4'b1011};
        bins legal_12 = {4'b1100};
        bins legal_13 = {4'b1101};
        bins legal_14 = {4'b1110};
        bins legal_15 = {4'b1111};
      }

      cx_cond_x_target: cross cp_condition, cp_target;

    endgroup
    cg_precharge_3ds_target cg_inst = new();

endmodule