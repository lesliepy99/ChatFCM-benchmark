module chk_prepb_target_group (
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

  // BG_legal
  logic BG_legal;
  assign BG_legal = (BG == 3'b000) || (BG == 3'b001) || (BG == 3'b010) || (BG == 3'b011) || (BG == 3'b100) || (BG == 3'b101) || (BG == 3'b110) || (BG == 3'b111);

  // is_PREpb
  logic is_PREpb;
  assign is_PREpb = (current_cmd == PREpb);

  // Constraint: is_PREpb -> BG_legal

  covergroup cg_prepb_target_group @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_PREpb {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint BG {
        bins legal_000 = {3'b000};
        bins legal_001 = {3'b001};
        bins legal_010 = {3'b010};
        bins legal_011 = {3'b011};
        bins legal_100 = {3'b100};
        bins legal_101 = {3'b101};
        bins legal_110 = {3'b110};
        bins legal_111 = {3'b111};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && !(binsof(cp_target));
      }

    endgroup
    cg_prepb_target_group cg_inst = new();

endmodule