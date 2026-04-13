module chk_wrx_prohibited_during_training (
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

  // wrx_active
  logic wrx_active;
  assign wrx_active = (current_cmd == CAS) && WRX;

  // rdqstfe_active
  logic rdqstfe_active;
  assign rdqstfe_active = rdqstfe;

  // Constraint: !(wrx_active && rdqstfe_active)

  covergroup cg_wrx_prohibited_during_training @(posedge clk);
      option.per_instance = 1;

      cp_wrx_active: coverpoint wrx_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_rdqstfe_active: coverpoint rdqstfe_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_wrx_active, cp_rdqstfe_active {
        bins only_wrx_active        = binsof(cp_wrx_active.active)   && binsof(cp_rdqstfe_active.inactive);
        bins only_rdqstfe_active    = binsof(cp_wrx_active.inactive) && binsof(cp_rdqstfe_active.active);
        bins neither                = binsof(cp_wrx_active.inactive) && binsof(cp_rdqstfe_active.inactive);
        illegal_bins both           = binsof(cp_wrx_active.active)   && binsof(cp_rdqstfe_active.active);
      }

    endgroup
    cg_wrx_prohibited_during_training cg_inst = new();

endmodule