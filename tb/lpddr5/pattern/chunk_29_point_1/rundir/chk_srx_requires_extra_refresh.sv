module chk_srx_requires_extra_refresh (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] SRX,
  input logic [3:0] SRE,
  input logic [3:0] REF_Per_Bank_All_Banks,
  input logic [3:0] current_cmd
);

  // is_SRE
  logic is_SRE;
  assign is_SRE = (current_cmd == SRE);

  // is_SRX
  logic is_SRX;
  assign is_SRX = (current_cmd == SRX);

  // is_refresh
  logic is_refresh;
  assign is_refresh = (current_cmd == REF_Per_Bank_All_Banks);

  // extra_refresh_after_srx
  logic extra_refresh_after_srx;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) extra_refresh_after_srx <= 1'b0;
    else if (is_SRX || is_refresh) extra_refresh_after_srx <= is_refresh ? 1 : 0;
  end

  // Constraint: is_SRE -> extra_refresh_after_srx

  covergroup cg_srx_requires_extra_refresh @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_SRE {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint extra_refresh_after_srx {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_srx_requires_extra_refresh cg_inst = new();

endmodule