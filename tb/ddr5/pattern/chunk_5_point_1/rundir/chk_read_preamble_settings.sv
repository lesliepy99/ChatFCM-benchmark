module chk_read_preamble_settings (
  input  logic clk,
  input  logic rst_n,
  input logic [2:0] MR8_OP_2_0,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR8_OP_2_0
  localparam logic [2:0] MR8_OP_2_0_1_tCK_10_Pattern = 3'b000;
  localparam logic [2:0] MR8_OP_2_0_2_tCK_0010_Pattern = 3'b001;
  localparam logic [2:0] MR8_OP_2_0_2_tCK_1110_Pattern_DDR4_Style = 3'b010;
  localparam logic [2:0] MR8_OP_2_0_3_tCK_000010_Pattern = 3'b011;
  localparam logic [2:0] MR8_OP_2_0_4_tCK_00001010_Pattern = 3'b100;
  localparam logic [2:0] MR8_OP_2_0_Reserved_101B = 3'b101;
  localparam logic [2:0] MR8_OP_2_0_Reserved_110B = 3'b110;
  localparam logic [2:0] MR8_OP_2_0_Reserved_111B = 3'b111;

  // MR8_OP_2_0_legal
  logic MR8_OP_2_0_legal;
  assign MR8_OP_2_0_legal = (MR8_OP_2_0 == MR8_OP_2_0_1_tCK_10_Pattern) || 
                            (MR8_OP_2_0 == MR8_OP_2_0_2_tCK_0010_Pattern) || 
                            (MR8_OP_2_0 == MR8_OP_2_0_2_tCK_1110_Pattern_DDR4_Style) || 
                            (MR8_OP_2_0 == MR8_OP_2_0_3_tCK_000010_Pattern) || 
                            (MR8_OP_2_0 == MR8_OP_2_0_4_tCK_00001010_Pattern);

  // Constraint: MR8_OP_2_0_legal

  covergroup cg_read_preamble_settings @(posedge clk);
      option.per_instance = 1;

      cp_target: coverpoint MR8_OP_2_0 {
        bins legal_1_tCK_10_Pattern = {MR8_OP_2_0_1_tCK_10_Pattern};
        bins legal_2_tCK_0010_Pattern = {MR8_OP_2_0_2_tCK_0010_Pattern};
        bins legal_2_tCK_1110_Pattern_DDR4_Style = {MR8_OP_2_0_2_tCK_1110_Pattern_DDR4_Style};
        bins legal_3_tCK_000010_Pattern = {MR8_OP_2_0_3_tCK_000010_Pattern};
        bins legal_4_tCK_00001010_Pattern = {MR8_OP_2_0_4_tCK_00001010_Pattern};
        bins illegal_Reserved_101B = {MR8_OP_2_0_Reserved_101B};
        bins illegal_Reserved_110B = {MR8_OP_2_0_Reserved_110B};
        bins illegal_Reserved_111B = {MR8_OP_2_0_Reserved_111B};
      }

    endgroup
    cg_read_preamble_settings cg_inst = new();

endmodule