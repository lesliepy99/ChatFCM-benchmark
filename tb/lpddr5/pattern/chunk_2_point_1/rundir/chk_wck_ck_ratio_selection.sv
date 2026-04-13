module chk_wck_ck_ratio_selection (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR18_OP_7
);

  // MR18_OP_7
  localparam logic [0:0] MR18_OP_7_4_1_RATIO = 1'b0;
  localparam logic [0:0] MR18_OP_7_2_1_RATIO = 1'b1;

  // CKR
  logic [0:0] CKR;
  localparam logic [0:0] CKR_4_1_RATIO = 1'b0;
  localparam logic [0:0] CKR_2_1_RATIO = 1'b1;
  assign CKR = MR18_OP_7;

  // CKR_legal
  logic CKR_legal;
  assign CKR_legal = (CKR == CKR_4_1_RATIO) || (CKR == CKR_2_1_RATIO);

  // Constraint: CKR_legal

  covergroup cg_wck_ck_ratio_selection @(posedge clk);
      option.per_instance = 1;

      cp_target: coverpoint CKR {
        bins legal_4_1_RATIO = {CKR_4_1_RATIO};
        bins legal_2_1_RATIO = {CKR_2_1_RATIO};
        bins illegal_other   = default;
      }

    endgroup
    cg_wck_ck_ratio_selection cg_inst = new();

endmodule