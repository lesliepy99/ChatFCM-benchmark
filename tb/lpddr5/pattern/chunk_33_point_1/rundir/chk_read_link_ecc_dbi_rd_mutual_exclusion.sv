module chk_read_link_ecc_dbi_rd_mutual_exclusion (
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR22_OP_7_6,
  input logic [0:0] MR3_OP_7,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR22_OP_7_6
  localparam logic [1:0] MR22_OP_7_6_Read_link_ECC_disable = 2'b00;
  localparam logic [1:0] MR22_OP_7_6_Read_link_ECC_enable  = 2'b01;
  localparam logic [1:0] MR22_OP_7_6_Reserved_10           = 2'b10;
  localparam logic [1:0] MR22_OP_7_6_Reserved_11           = 2'b11;
  // MR3_OP_7
  localparam logic [0:0] MR3_OP_7_Disabled = 1'b0;
  localparam logic [0:0] MR3_OP_7_Write_DBI_DC_Enabled = 1'b1;

  // read_link_ecc_active
  logic read_link_ecc_active;
  assign read_link_ecc_active = (MR22_OP_7_6 == MR22_OP_7_6_Read_link_ECC_enable);

  // dbi_rd_active
  logic dbi_rd_active;
  assign dbi_rd_active = MR3_OP_7;

  // Constraint: !(MR22_OP_7_6 && MR3_OP_7)

  covergroup cg_read_link_ecc_dbi_rd_mutual_exclusion @(posedge clk);
      option.per_instance = 1;

      cp_read_link_ecc_active: coverpoint read_link_ecc_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_dbi_rd_active: coverpoint dbi_rd_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_read_link_ecc_active, cp_dbi_rd_active {
        bins only_read_link_ecc_active = binsof(cp_read_link_ecc_active.active) && binsof(cp_dbi_rd_active.inactive);
        bins only_dbi_rd_active        = binsof(cp_read_link_ecc_active.inactive) && binsof(cp_dbi_rd_active.active);
        bins neither                   = binsof(cp_read_link_ecc_active.inactive) && binsof(cp_dbi_rd_active.inactive);
        illegal_bins both              = binsof(cp_read_link_ecc_active.active) && binsof(cp_dbi_rd_active.active);
      }

    endgroup
    cg_read_link_ecc_dbi_rd_mutual_exclusion cg_inst = new();

endmodule