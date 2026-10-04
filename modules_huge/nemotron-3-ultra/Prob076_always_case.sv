module RefModule (
  input  logic [2:0] sel,
  input  logic [3:0] data0,
  input  logic [3:0] data1,
  input  logic [3:0] data2,
  input  logic [3:0] data3,
  input  logic [3:0] data4,
  input  logic [3:0] data5,
  output logic [3:0] out
);

  logic [3:0] mux_data [0:5];

  assign mux_data[0] = data0;
  assign mux_data[1] = data1;
  assign mux_data[2] = data2;
  assign mux_data[3] = data3;
  assign mux_data[4] = data4;
  assign mux_data[5] = data5;

  always_comb begin
    if (sel < 3'd6)
      out = mux_data[sel];
    else
      out = 4'd0;
  end

endmodule
