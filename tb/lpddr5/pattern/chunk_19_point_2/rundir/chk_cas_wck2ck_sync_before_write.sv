module chk_cas_wck2ck_sync_before_write (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] CAS,
  input logic [3:0] Write,
  input logic [0:0] WS_WR,
  input logic [3:0] current_cmd
);

  // is_Write
  logic is_Write;
  assign is_Write = (current_cmd == Write);

  // is_CAS
  logic is_CAS;
  assign is_CAS = (current_cmd == CAS);

  // is_WS_WR_CAS
  logic is_WS_WR_CAS;
  assign is_WS_WR_CAS = is_CAS && WS_WR;

  // sync_wck_before_write
  logic sync_wck_before_write;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) sync_wck_before_write <= 1'b0;
    else if (is_WS_WR_CAS) sync_wck_before_write <= 1'b1;
  end

  // Constraint: is_Write -> sync_wck_before_write

  covergroup cg_cas_wck2ck_sync_before_write @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_Write {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_consequence: coverpoint sync_wck_before_write {
        bins holds = {1};
        bins fails = {0};
      }

      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_cas_wck2ck_sync_before_write cg_inst = new();

endmodule