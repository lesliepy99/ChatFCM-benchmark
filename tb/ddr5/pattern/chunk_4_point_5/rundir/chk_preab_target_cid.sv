module chk_preab_target_cid (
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

  // is_PREab
  logic is_PREab;
  assign is_PREab = (current_cmd == PREab);

  // Constraint: is_PREab -> CID_legal

  covergroup cg_preab_target_cid @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_PREab {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint CID {
        bins legal_0000 = {4'b0000};
        bins legal_0001 = {4'b0001};
        bins legal_0010 = {4'b0010};
        bins legal_0011 = {4'b0011};
        bins legal_0100 = {4'b0100};
        bins legal_0101 = {4'b0101};
        bins legal_0110 = {4'b0110};
        bins legal_0111 = {4'b0111};
        bins legal_1000 = {4'b1000};
        bins legal_1001 = {4'b1001};
        bins legal_1010 = {4'b1010};
        bins legal_1011 = {4'b1011};
        bins legal_1100 = {4'b1100};
        bins legal_1101 = {4'b1101};
        bins legal_1110 = {4'b1110};
        bins legal_1111 = {4'b1111};
        bins illegal_others = default;
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_target.illegal_others);
      }

    endgroup
    cg_preab_target_cid cg_inst = new();

endmodule