module chk_commands_between_activate_1_and_activate_2 (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] ACT_1,
  input logic [3:0] ACT_2,
  input logic [3:0] CAS,
  input logic [3:0] Write,
  input logic [3:0] MWR,
  input logic [3:0] Read,
  input logic [3:0] PRE_Per_Bank_All_Banks,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // is_between_ACT_1_and_ACT_2
  logic is_between_ACT_1_and_ACT_2;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) is_between_ACT_1_and_ACT_2 <= 1'b0;
    else if (current_cmd == ACT_1 || current_cmd == ACT_2) is_between_ACT_1_and_ACT_2 <= current_cmd == ACT_1;
  end

  // event_b
  logic event_b;
  assign event_b = !(current_cmd == CAS || current_cmd == Write || current_cmd == MWR || current_cmd == Read || current_cmd == PRE_Per_Bank_All_Banks);

  // event_a
  logic event_a;
  assign event_a = is_between_ACT_1_and_ACT_2;

  // Constraint: event_a -> !event_b

  covergroup cg_commands_between_activate_1_and_activate_2 @(posedge clk);
      option.per_instance = 1;

      cp_event_a: coverpoint event_a {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_event_b: coverpoint event_b {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_event_a, cp_event_b {
        bins only_event_a  = binsof(cp_event_a.active)   && binsof(cp_event_b.inactive);
        bins only_event_b  = binsof(cp_event_a.inactive) && binsof(cp_event_b.active);
        bins neither       = binsof(cp_event_a.inactive) && binsof(cp_event_b.inactive);
        illegal_bins both  = binsof(cp_event_a.active)   && binsof(cp_event_b.active);
      }

    endgroup
    cg_commands_between_activate_1_and_activate_2 cg_inst = new();

endmodule