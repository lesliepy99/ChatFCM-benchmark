module chk_activate_before_read_write (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] ACT_2,
  input logic [3:0] Read,
  input logic [3:0] Write,
  input logic [3:0] MWR,
  input logic [3:0] current_cmd
);

  // is_Read
  logic is_Read;
  assign is_Read = (current_cmd == Read);

  // is_Write
  logic is_Write;
  assign is_Write = (current_cmd == Write);

  // is_MWR
  logic is_MWR;
  assign is_MWR = (current_cmd == MWR);

  // is_ACT_2
  logic is_ACT_2;
  assign is_ACT_2 = (current_cmd == ACT_2);

  // is_Read_or_Write_or_MWR
  logic is_Read_or_Write_or_MWR;
  assign is_Read_or_Write_or_MWR = is_Read || is_Write || is_MWR;

  // act_applied_before_read_write
  logic act_applied_before_read_write;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) act_applied_before_read_write <= 1'b0;
    else if (is_ACT_2) act_applied_before_read_write <= 1'b1;
  end

  // Constraint: is_Read_or_Write_or_MWR -> act_applied_before_read_write

  covergroup cg_activate_before_read_write @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_Read_or_Write_or_MWR {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint act_applied_before_read_write {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_activate_before_read_write cg_inst = new();

endmodule