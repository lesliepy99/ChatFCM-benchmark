module chk_auto_precharge_followed_by_activate (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] ACT_2,
  input logic [0:0] AP,
  input logic [1:0] BG,
  input logic [3:0] BA,
  input logic [3:0] current_cmd
);

  // auto_precharge_operation
  logic auto_precharge_operation;
  assign auto_precharge_operation = AP;

  // is_ACT_2
  logic is_ACT_2;
  assign is_ACT_2 = (current_cmd == ACT_2);

  // auto_precharge_completed
  logic auto_precharge_completed;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) auto_precharge_completed <= 1'b0;
    else if (auto_precharge_operation) auto_precharge_completed <= 1'b1;
  end

  // prev_BG
  logic [1:0] prev_BG;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_BG <= '0;
    else if (auto_precharge_operation) prev_BG <= BG;
  end

  // prev_BA
  logic [3:0] prev_BA;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_BA <= '0;
    else if (auto_precharge_operation) prev_BA <= BA;
  end

  // same_BG
  logic same_BG;
  assign same_BG = (BG == prev_BG);

  // same_BA
  logic same_BA;
  assign same_BA = (BA == prev_BA);

  // Constraint: is_ACT_2 && same_BG && same_BA -> auto_precharge_completed

  covergroup cg_auto_precharge_followed_by_activate @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint (is_ACT_2 && same_BG && same_BA) {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint auto_precharge_completed {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_auto_precharge_followed_by_activate cg_inst = new();

endmodule