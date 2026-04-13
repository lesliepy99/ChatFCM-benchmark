module chk_power_down_command_restriction_ca11_low (
  input  logic clk,
  input  logic rst_n,
  input logic CA,
  input logic [3:0] PDX,
  input logic [3:0] PDE,
  input logic [3:0] NT_ODT,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // is_ca11_low_during_pde
  logic is_ca11_low_during_pde;
  assign is_ca11_low_during_pde = (CA == 1'b0) && (current_cmd == PDE);

  // CA_legal
  logic CA_legal;
  assign CA_legal = (current_cmd == NT_ODT) || (current_cmd == PDX);

  // Constraint: is_ca11_low_during_pde -> CA_legal

  covergroup cg_power_down_command_restriction_ca11_low @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_ca11_low_during_pde {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint current_cmd {
        bins legal_NT_ODT = {NT_ODT};
        bins legal_PDX    = {PDX};
        bins illegal_PDE  = {PDE};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (binsof(cp_target.illegal_PDE));
      }

    endgroup
    cg_power_down_command_restriction_ca11_low cg_inst = new();

endmodule