module chk_read_postamble_settings (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR8_OP_6,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR8_OP_6
  localparam logic [0:0] MR8_OP_6_0_5_tCK_0_PATTERN = 1'b0;
  localparam logic [0:0] MR8_OP_6_1_5_tCK_010_PATTERN = 1'b1;

  // MR8_OP_6_legal
  logic MR8_OP_6_legal;
  assign MR8_OP_6_legal = (MR8_OP_6 == MR8_OP_6_0_5_tCK_0_PATTERN) || (MR8_OP_6 == MR8_OP_6_1_5_tCK_010_PATTERN);

  // Constraint: MR8_OP_6_legal

  covergroup cg_read_postamble_settings @(posedge clk);
      option.per_instance = 1;

      cp_target: coverpoint MR8_OP_6 {
        bins legal_0_5_tCK_0_PATTERN   = {MR8_OP_6_0_5_tCK_0_PATTERN};
        bins legal_1_5_tCK_010_PATTERN = {MR8_OP_6_1_5_tCK_010_PATTERN};
      }

    endgroup
    cg_read_postamble_settings cg_inst = new();

endmodule