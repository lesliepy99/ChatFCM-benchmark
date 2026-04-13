module chk_cas_wck2ck_sync_before_read (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] CAS,
  input logic [3:0] Read,
  input logic [0:0] WS_RD,
  input logic [3:0] current_cmd
);

  // is_Read
  logic is_Read;
  assign is_Read = (current_cmd == Read);

  // is_CAS
  logic is_CAS;
  assign is_CAS = (current_cmd == CAS);

  // is_WS_RD_CAS
  logic is_WS_RD_CAS;
  assign is_WS_RD_CAS = is_CAS && WS_RD;

  // sync_wck_before_read
  logic sync_wck_before_read;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) sync_wck_before_read <= 1'b0;
    else if (is_WS_RD_CAS) sync_wck_before_read <= 1'b1;
  end

  // Constraint: is_Read -> sync_wck_before_read

  covergroup cg_cas_wck2ck_sync_before_read @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_Read {
        bins true_case  = {1};
        bins false_case = {0};
      }

      cp_consequence: coverpoint sync_wck_before_read {
        bins holds = {1};
        bins fails = {0};
      }

      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_cas_wck2ck_sync_before_read cg_inst = new();

endmodule