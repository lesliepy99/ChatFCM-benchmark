module chk_activate_2_before_next_activate_1 (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] ACT_1,
  input logic [3:0] ACT_2,
  input logic [3:0] current_cmd
);

  // is_ACT_1
  logic is_ACT_1;
  assign is_ACT_1 = (current_cmd == ACT_1);

  // is_ACT_2
  logic is_ACT_2;
  assign is_ACT_2 = (current_cmd == ACT_2);

  // act_2_before_next_act_1
  logic act_2_before_next_act_1;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) act_2_before_next_act_1 <= 1'b0;
    else if (is_ACT_1 || is_ACT_2) act_2_before_next_act_1 <= is_ACT_2 ? 1 : 0;
  end

  // Constraint: is_ACT_1 -> act_2_before_next_act_1

  covergroup cg_activate_2_before_next_activate_1 @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_ACT_1 {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint act_2_before_next_act_1 {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_activate_2_before_next_activate_1 cg_inst = new();

endmodule