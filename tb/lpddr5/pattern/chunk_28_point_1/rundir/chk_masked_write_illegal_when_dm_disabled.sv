module chk_masked_write_illegal_when_dm_disabled (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] MWR,
  input logic [0:0] MR13_OP_5,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR13_OP_5
  localparam logic [0:0] MR13_OP_5_Data_Mask_Operation_Enabled = 1'b0;
  localparam logic [0:0] MR13_OP_5_Data_Mask_Operation_Disabled = 1'b1;

  // DMD
  logic [0:0] DMD;
  localparam logic [0:0] DMD_Data_Mask_Operation_Enabled = 1'b0;
  localparam logic [0:0] DMD_Data_Mask_Operation_Disabled = 1'b1;
  assign DMD = MR13_OP_5;

  // masked_write_illegal
  logic masked_write_illegal;
  assign masked_write_illegal = MWR && DMD;

  // Constraint: !(MWR && DMD)

  covergroup cg_masked_write_illegal_when_dm_disabled @(posedge clk);
      option.per_instance = 1;

      cp_MWR: coverpoint MWR {
        bins active   = {4'b0001, 4'b0010, 4'b0100, 4'b1000};
        bins inactive = default;
      }

      cp_DMD: coverpoint DMD {
        bins active   = {1'b1};
        bins inactive = {1'b0};
      }

      cx_exclusive: cross cp_MWR, cp_DMD {
        bins only_MWR       = binsof(cp_MWR.active)   && binsof(cp_DMD.inactive);
        bins only_DMD       = binsof(cp_MWR.inactive) && binsof(cp_DMD.active);
        bins neither        = binsof(cp_MWR.inactive) && binsof(cp_DMD.inactive);
        illegal_bins both   = binsof(cp_MWR.active)   && binsof(cp_DMD.active);
      }

    endgroup
    cg_masked_write_illegal_when_dm_disabled cg_inst = new();

endmodule