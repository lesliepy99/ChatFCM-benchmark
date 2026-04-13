module chk_rff_prohibited_during_mr26_op_0_1b (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] Read,
  input logic [3:0] RDC,
  input logic [3:0] MRR,
  input logic [3:0] RFF,
  input logic [0:0] MR26_OP_0,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR26_OP_0
  localparam logic [0:0] MR26_OP_0_Stop  = 1'b0;
  localparam logic [0:0] MR26_OP_0_Start = 1'b1;

  // mr26_op_0_1b_active
  logic mr26_op_0_1b_active;
  assign mr26_op_0_1b_active = (MR26_OP_0 == MR26_OP_0_Start);

  // rff_active
  logic rff_active;
  assign rff_active = (current_cmd == RFF);

  // Constraint: !(rff_active && mr26_op_0_1b_active)

  covergroup cg_rff_prohibited_during_mr26_op_0_1b @(posedge clk);
      option.per_instance = 1;

      cp_rff_active: coverpoint rff_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_mr26_op_0_1b_active: coverpoint mr26_op_0_1b_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_rff_active, cp_mr26_op_0_1b_active {
        bins only_rff_active        = binsof(cp_rff_active.active)   && binsof(cp_mr26_op_0_1b_active.inactive);
        bins only_mr26_op_0_1b_active = binsof(cp_rff_active.inactive) && binsof(cp_mr26_op_0_1b_active.active);
        bins neither                = binsof(cp_rff_active.inactive) && binsof(cp_mr26_op_0_1b_active.inactive);
        illegal_bins both           = binsof(cp_rff_active.active)   && binsof(cp_mr26_op_0_1b_active.active);
      }

    endgroup
    cg_rff_prohibited_during_mr26_op_0_1b cg_inst = new();

endmodule