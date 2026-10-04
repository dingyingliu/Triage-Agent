module RefModule (
  input  [1023:0] in,
  input  [7:0]    sel,
  output [3:0]    out
);

  logic [3:0] mux_result;
  integer     i;

  always_comb begin
    mux_result = 4'b0;
    for (i = 0; i < 256; i = i + 1) begin
      if (sel == i) begin
        mux_result = in[i*4 +: 4];
      end
    end
  end

  assign out = mux_result;

endmodule
