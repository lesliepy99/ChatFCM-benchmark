module chk_presb_target (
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

  // BA_legal
  logic BA_legal;
  assign BA_legal = (BA == 2'b00) || (BA == 2'b01) || (BA == 2'b10) || (BA == 2'b11);

  // is_PREsb
  logic is_PREsb;
  assign is_PREsb = (current_cmd == PREsb);

  // Constraint: is_PREsb -> BA_legal

  covergroup cg_presb_target @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_PREsb {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint BA {
        bins legal_00 = {2'b00};
        bins legal_01 = {2'b01};
        bins legal_10 = {2'b10};
        bins legal_11 = {2'b11};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (!binsof(cp_target));
      }

    endgroup
    cg_presb_target cg_inst = new();

endmodule