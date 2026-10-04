module RefModule (
  input  logic [15:0] a,
  input  logic [15:0] b,
  input  logic [15:0] c,
  input  logic [15:0] d,
  input  logic [15:0] e,
  input  logic [15:0] f,
  input  logic [15:0] g,
  input  logic [15:0] h,
  input  logic [15:0] i,
  input  logic [3:0]  sel,
  output logic [15:0] out
);

  logic [15:0] mux_data [0:8];

  assign mux_data[0] = a;
  assign mux_data[1] = b;
  assign mux_data[2] = c;
  assign mux_data[3] = d;
  assign mux_data[4] = e;
  assign mux_data[5] = f;
  assign mux_data[6] = g;
  assign mux_data[7] = h;
  assign mux_data[8] = i;

  always_comb begin
    out = 16'hFFFF;
    if (sel <= 4'd8)
      out = mux_data[sel];
  end

endmodule
