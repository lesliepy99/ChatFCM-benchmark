module chk_rff_prohibited_during_training (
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
  localparam logic [0:0] MR26_OP_7_SDRAM_DOES_NOT_SUPPORT_RD_WR_BASED_WCK_RDQS_T_TRAINING_DISABLE_DEFAULT = 1'b0;
  localparam logic [0:0] MR26_OP_7_SDRAM_SUPPORTS_RD_WR_BASED_WCK_RDQS_T_TRAINING_ENABLE = 1'b1;

  // rdqstfe
  logic [0:0] rdqstfe;
  localparam logic [0:0] rdqstfe_SDRAM_DOES_NOT_SUPPORT_RD_WR_BASED_WCK_RDQS_T_TRAINING_DISABLE_DEFAULT = 1'b0;
  localparam logic [0:0] rdqstfe_SDRAM_SUPPORTS_RD_WR_BASED_WCK_RDQS_T_TRAINING_ENABLE = 1'b1;
  assign rdqstfe = MR26_OP_7;

  // rff_active
  logic rff_active;
  assign rff_active = (current_cmd == RFF);

  // rdqstfe_active
  logic rdqstfe_active;
  assign rdqstfe_active = rdqstfe;

  // Constraint: !(rff_active && rdqstfe_active)

  covergroup cg_rff_prohibited_during_training @(posedge clk);
      option.per_instance = 1;

      cp_rff_active: coverpoint rff_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_rdqstfe_active: coverpoint rdqstfe_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_rff_active, cp_rdqstfe_active {
        bins only_rff_active        = binsof(cp_rff_active.active)   && binsof(cp_rdqstfe_active.inactive);
        bins only_rdqstfe_active    = binsof(cp_rff_active.inactive) && binsof(cp_rdqstfe_active.active);
        bins neither                = binsof(cp_rff_active.inactive) && binsof(cp_rdqstfe_active.inactive);
        illegal_bins both_active    = binsof(cp_rff_active.active)   && binsof(cp_rdqstfe_active.active);
      }

    endgroup
    cg_rff_prohibited_during_training cg_inst = new();

endmodule