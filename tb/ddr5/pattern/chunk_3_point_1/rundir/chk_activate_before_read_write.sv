module chk_activate_before_read_write (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] ACT,
  input logic [3:0] RDA,
  input logic [3:0] WR,
  input logic [2:0] BG,
  input logic [1:0] BA,
  input logic [3:0] current_cmd
);

  // is_ACT
  logic is_ACT;
  assign is_ACT = (current_cmd == ACT);

  // is_RDA_or_WR
  logic is_RDA_or_WR;
  assign is_RDA_or_WR = (current_cmd == RDA) || (current_cmd == WR);

  // bank_activated
  logic bank_activated;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) bank_activated <= 1'b0;
    else if (is_ACT) bank_activated <= 1'b1;
  end

  // prev_BG
  logic [2:0] prev_BG;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_BG <= '0;
    else if (is_ACT) prev_BG <= BG;
  end

  // prev_BA
  logic [1:0] prev_BA;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_BA <= '0;
    else if (is_ACT) prev_BA <= BA;
  end

  // same_BG
  logic same_BG;
  assign same_BG = (BG == prev_BG);

  // same_BA
  logic same_BA;
  assign same_BA = (BA == prev_BA);

  // Constraint: is_RDA_or_WR && same_BG && same_BA -> bank_activated

  covergroup cg_activate_before_read_write @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint (is_RDA_or_WR && same_BG && same_BA) {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint bank_activated {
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