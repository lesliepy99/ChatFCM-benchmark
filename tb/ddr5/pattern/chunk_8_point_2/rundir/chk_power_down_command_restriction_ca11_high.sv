module chk_power_down_command_restriction_ca11_high (
  input  logic clk,
  input  logic rst_n,
  input logic CA,
  input logic [3:0] PDX,
  input logic [3:0] PDE,
  input logic [3:0] NT_ODT,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // is_CA11_high_during_PDE
  logic is_CA11_high_during_PDE;
  assign is_CA11_high_during_PDE = CA && (current_cmd == PDE);

  // PDX_legal
  logic PDX_legal;
  assign PDX_legal = (current_cmd == PDX);

  // Constraint: is_CA11_high_during_PDE -> PDX_legal

  covergroup cg_power_down_command_restriction_ca11_high @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_CA11_high_during_PDE {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_target: coverpoint PDX_legal {
        bins legal_1   = {1};
        bins illegal_0 = {0};
      }

      cx_cond_x_target: cross cp_condition, cp_target {
        illegal_bins violation =
          binsof(cp_condition.true_case) && (binsof(cp_target.illegal_0));
      }

    endgroup
    cg_power_down_command_restriction_ca11_high cg_inst = new();

endmodule