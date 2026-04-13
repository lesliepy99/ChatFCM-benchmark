module chk_mrr_nt_odt_during_power_down_not_allowed (
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR0_OP_1_0,
  input logic [3:0] PDE,
  input logic [3:0] PDX,
  input logic [3:0] NT_ODT,
  input logic [3:0] MRR,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // Track power-down state: entered on PDE, exited on PDX
  logic in_power_down;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      in_power_down <= 1'b0;
    else if (current_cmd == PDE)
      in_power_down <= 1'b1;
    else if (current_cmd == PDX)
      in_power_down <= 1'b0;
  end

  // mode_01: MR0:OP[1:0] == 2'b01
  logic mode_01;
  assign mode_01 = (MR0_OP_1_0 == 2'b01);

  // power_down_mode_01: in power-down AND mode is 01
  logic power_down_mode_01;
  assign power_down_mode_01 = in_power_down && mode_01;

  // mrr_active
  logic mrr_active;
  assign mrr_active = (current_cmd == MRR);

  // nt_odt_active
  logic nt_odt_active;
  assign nt_odt_active = (current_cmd == NT_ODT);

  // Constraint: !(mrr_active && power_down_mode_01)
  // Constraint: !(nt_odt_active && power_down_mode_01)

  covergroup cg_mrr_nt_odt_during_power_down_not_allowed @(posedge clk);
      option.per_instance = 1;

      cp_mrr_active: coverpoint mrr_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_nt_odt_active: coverpoint nt_odt_active {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_power_down_mode_01: coverpoint power_down_mode_01 {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_mrr_x_pd: cross cp_mrr_active, cp_power_down_mode_01 {
        bins mrr_outside_pd   = binsof(cp_mrr_active.active)   && binsof(cp_power_down_mode_01.inactive);
        bins no_mrr_in_pd     = binsof(cp_mrr_active.inactive) && binsof(cp_power_down_mode_01.active);
        bins neither          = binsof(cp_mrr_active.inactive) && binsof(cp_power_down_mode_01.inactive);
        illegal_bins mrr_in_pd = binsof(cp_mrr_active.active)  && binsof(cp_power_down_mode_01.active);
      }

      cx_nt_odt_x_pd: cross cp_nt_odt_active, cp_power_down_mode_01 {
        bins nt_odt_outside_pd   = binsof(cp_nt_odt_active.active)   && binsof(cp_power_down_mode_01.inactive);
        bins no_nt_odt_in_pd     = binsof(cp_nt_odt_active.inactive) && binsof(cp_power_down_mode_01.active);
        bins neither             = binsof(cp_nt_odt_active.inactive) && binsof(cp_power_down_mode_01.inactive);
        illegal_bins nt_odt_in_pd = binsof(cp_nt_odt_active.active)  && binsof(cp_power_down_mode_01.active);
      }

    endgroup
    cg_mrr_nt_odt_during_power_down_not_allowed cg_inst = new();

endmodule
