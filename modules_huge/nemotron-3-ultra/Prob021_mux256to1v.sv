module RefModule (
  input  logic [1023:0] in,
  input  logic [7:0]    sel,
  output logic [3:0]    out
);

  logic [3:0] mux_data [0:255];

  genvar i;
  generate
    for (i = 0; i < 256; i++) begin : gen_mux
      assign mux_data[i] = in[i*4 +: 4];
    end
  endgenerate

  assign out = mux_data[sel];

endmodule
