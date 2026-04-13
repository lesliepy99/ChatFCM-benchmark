module chk_lpddr5x_cs_odt_value (
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR8_OP_1_0,
  input logic [1:0] MR19_OP_7_6
);

  // MR8_OP_1_0
  localparam logic [1:0] MR8_OP_1_0_S32_32n_pre_fetch_8Banks_S16_SDRAM_16n_pre_fetch_4Bank_Groups_S16_SDRAM_16n_pre_fetch_16_Banks = 2'b00;
  localparam logic [1:0] MR8_OP_1_0_LPDDR5X_SDRAM_Support_Range_Up_to_8533Mbps = 2'b01;
  localparam logic [1:0] MR8_OP_1_0_LPDDR5X_SDRAM_Support_Range_Up_to_9600Mbps = 2'b10;
  localparam logic [1:0] MR8_OP_1_0_RFU = 2'b11;
  // MR19_OP_7_6
  localparam logic [1:0] MR19_OP_7_6_RZQ_3 = 2'b00;
  localparam logic [1:0] MR19_OP_7_6_RZQ_2 = 2'b01;
  localparam logic [1:0] MR19_OP_7_6_RZQ_1 = 2'b10;
  localparam logic [1:0] MR19_OP_7_6_RFU   = 2'b11;

  // is_lpddr5x
  logic is_lpddr5x;
  assign is_lpddr5x = (MR8_OP_1_0 == MR8_OP_1_0_LPDDR5X_SDRAM_Support_Range_Up_to_9600Mbps);

  // CS_ODT_legal
  logic CS_ODT_legal;
  assign CS_ODT_legal = (MR19_OP_7_6 == MR19_OP_7_6_RZQ_3) || (MR19_OP_7_6 == MR19_OP_7_6_RZQ_2) || (MR19_OP_7_6 == MR19_OP_7_6_RZQ_1);

  // Constraint: is_lpddr5x -> CS_ODT_legal

  covergroup cg_lpddr5x_cs_odt_value @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_lpddr5x {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint MR19_OP_7_6 {
        bins legal_RZQ_3 = {MR19_OP_7_6_RZQ_3};
        bins legal_RZQ_2 = {MR19_OP_7_6_RZQ_2};
        bins legal_RZQ_1 = {MR19_OP_7_6_RZQ_1};
        bins illegal_RFU = {MR19_OP_7_6_RFU};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (binsof(cp_target.illegal_RFU));
      }

    endgroup
    cg_lpddr5x_cs_odt_value cg_inst = new();

endmodule