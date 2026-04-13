module chk_read_link_ecc_rdcfe_mutual_exclusion (
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR22_OP_7_6,
  input logic [0:0] MR21_OP_5,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR22_OP_7_6
  localparam logic [1:0] MR22_OP_7_6_Read_link_ECC_disable = 2'b00;
  localparam logic [1:0] MR22_OP_7_6_Read_link_ECC_enable  = 2'b01;
  localparam logic [1:0] MR22_OP_7_6_Reserved_10           = 2'b10;
  localparam logic [1:0] MR22_OP_7_6_Reserved_11           = 2'b11;
  // MR21_OP_5
  localparam logic [0:0] MR21_OP_5_LPDDR5_READ_data_copy_function_disable = 1'b0;
  localparam logic [0:0] MR21_OP_5_LPDDR5_READ_data_copy_function_enable  = 1'b1;

  // MR22_OP_7_6_active
  logic MR22_OP_7_6_active;
  assign MR22_OP_7_6_active = (MR22_OP_7_6 != 2'b00);

  // MR21_OP_5_active
  logic MR21_OP_5_active;
  assign MR21_OP_5_active = (MR21_OP_5 == MR21_OP_5_LPDDR5_READ_data_copy_function_enable);

  // Constraint: !(MR22_OP_7_6_active && MR21_OP_5_active)

  covergroup cg_read_link_ecc_rdcfe_mutual_exclusion @(posedge clk);
      option.per_instance = 1;

      cp_MR22_OP_7_6_active: coverpoint MR22_OP_7_6_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_MR21_OP_5_active: coverpoint MR21_OP_5_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_MR22_OP_7_6_active, cp_MR21_OP_5_active {
        bins only_MR22_OP_7_6_active = binsof(cp_MR22_OP_7_6_active.active) && binsof(cp_MR21_OP_5_active.inactive);
        bins only_MR21_OP_5_active   = binsof(cp_MR22_OP_7_6_active.inactive) && binsof(cp_MR21_OP_5_active.active);
        bins neither                 = binsof(cp_MR22_OP_7_6_active.inactive) && binsof(cp_MR21_OP_5_active.inactive);
        illegal_bins both            = binsof(cp_MR22_OP_7_6_active.active) && binsof(cp_MR21_OP_5_active.active);
      }

    endgroup
    cg_read_link_ecc_rdcfe_mutual_exclusion cg_inst = new();

endmodule