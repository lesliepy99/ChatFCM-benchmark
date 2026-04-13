module chk_activate_1_before_activate_2 (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] ACT_1,
  input logic [3:0] ACT_2,
  input logic [3:0] current_cmd
);

  // is_ACT_2
  logic is_ACT_2;
  assign is_ACT_2 = (current_cmd == ACT_2);

  // is_ACT_1
  logic is_ACT_1;
  assign is_ACT_1 = (current_cmd == ACT_1);

  // act_1_issued_before_act_2
  logic act_1_issued_before_act_2;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) act_1_issued_before_act_2 <= 1'b0;
    else if (is_ACT_1) act_1_issued_before_act_2 <= 1'b1;
  end

  // Constraint: is_ACT_2 -> act_1_issued_before_act_2

  covergroup cg_activate_1_before_activate_2 @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_ACT_2 {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint act_1_issued_before_act_2 {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_activate_1_before_activate_2 cg_inst = new();

endmodule