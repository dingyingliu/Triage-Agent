module RefModule (
  input clk,
  input in,
  input reset,
  output out
);

  localparam [3:0] S_A = 4'b0001,
                   S_B = 4'b0010,
                   S_C = 4'b0100,
                   S_D = 4'b1000;

  reg [3:0] current_st = S_A;

  always_ff @(posedge clk) begin
    if (reset) begin
      current_st <= S_A;
    end else begin
      case (current_st)
        S_A: current_st <= in ? S_B : S_A;
        S_B: current_st <= in ? S_B : S_C;
        S_C: current_st <= in ? S_D : S_A;
        S_D: current_st <= in ? S_B : S_C;
        default: current_st <= S_A;
      endcase
    end
  end

  assign out = current_st[3];

endmodule
