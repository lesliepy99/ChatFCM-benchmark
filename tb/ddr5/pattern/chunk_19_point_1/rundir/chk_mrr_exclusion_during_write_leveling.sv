module chk_mrr_exclusion_during_write_leveling (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] MRR,
  input logic [0:0] MR2_OP_1,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR2_OP_1
  localparam logic [0:0] MR2_OP_1_Normal_Mode_Default = 1'b0;
  localparam logic [0:0] MR2_OP_1_Write_Leveling = 1'b1;

  // Write_Leveling_Mode
  logic [0:0] Write_Leveling_Mode;
  localparam logic [0:0] Write_Leveling_Mode_Write_Leveling_Training_Mode_Disabled_Exit = 1'b0;
  localparam logic [0:0] Write_Leveling_Mode_Write_Leveling_Training_Mode_Enabled_Enter = 1'b1;
  assign Write_Leveling_Mode = MR2_OP_1;

  // mrr_active
  logic mrr_active;
  assign mrr_active = (current_cmd == MRR);

  // write_leveling_active
  logic write_leveling_active;
  assign write_leveling_active = Write_Leveling_Mode;

  // Constraint: !(mrr_active && write_leveling_active)

  covergroup cg_mrr_exclusion_during_write_leveling @(posedge clk);
      option.per_instance = 1;

      cp_mrr_active: coverpoint mrr_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_write_leveling_active: coverpoint write_leveling_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_mrr_active, cp_write_leveling_active {
        bins only_mrr_active        = binsof(cp_mrr_active.active)   && binsof(cp_write_leveling_active.inactive);
        bins only_write_leveling_active = binsof(cp_mrr_active.inactive) && binsof(cp_write_leveling_active.active);
        bins neither                = binsof(cp_mrr_active.inactive) && binsof(cp_write_leveling_active.inactive);
        illegal_bins both           = binsof(cp_mrr_active.active)   && binsof(cp_write_leveling_active.active);
      }

    endgroup
    cg_mrr_exclusion_during_write_leveling cg_inst = new();

endmodule