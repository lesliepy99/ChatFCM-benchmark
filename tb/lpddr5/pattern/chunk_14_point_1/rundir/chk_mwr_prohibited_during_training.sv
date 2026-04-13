module chk_mwr_prohibited_during_training (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] RFF,
  input logic [3:0] RDC,
  input logic [3:0] WFF,
  input logic [3:0] MWR,
  input logic [3:0] CAS,
  input logic [0:0] WRX,
  input logic [0:0] MR26_OP_7,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR26_OP_7
  localparam logic [0:0] MR26_OP_7_SDRAM_does_not_support_RD_WR_based_WCK_RDQS_t_Training_Disable_Default = 1'b0;
  localparam logic [0:0] MR26_OP_7_SDRAM_supports_RD_WR_based_WCK_RDQS_t_Training_Enable = 1'b1;

  // rdqstfe
  logic [0:0] rdqstfe;
  localparam logic [0:0] rdqstfe_SDRAM_does_not_support_RD_WR_based_WCK_RDQS_t_Training_Disable_Default = 1'b0;
  localparam logic [0:0] rdqstfe_SDRAM_supports_RD_WR_based_WCK_RDQS_t_Training_Enable = 1'b1;
  assign rdqstfe = MR26_OP_7;

  // mwr_active
  logic mwr_active;
  assign mwr_active = (current_cmd == MWR);

  // rdqstfe_active
  logic rdqstfe_active;
  assign rdqstfe_active = rdqstfe;

  // Constraint: !(mwr_active && rdqstfe_active)

  covergroup cg_mwr_prohibited_during_training @(posedge clk);
      option.per_instance = 1;

      cp_mwr_active: coverpoint mwr_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_rdqstfe_active: coverpoint rdqstfe_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_mwr_active, cp_rdqstfe_active {
        bins only_mwr_active        = binsof(cp_mwr_active.active)   && binsof(cp_rdqstfe_active.inactive);
        bins only_rdqstfe_active    = binsof(cp_mwr_active.inactive) && binsof(cp_rdqstfe_active.active);
        bins neither                = binsof(cp_mwr_active.inactive) && binsof(cp_rdqstfe_active.inactive);
        illegal_bins both           = binsof(cp_mwr_active.active)   && binsof(cp_rdqstfe_active.active);
      }

    endgroup
    cg_mwr_prohibited_during_training cg_inst = new();

endmodule