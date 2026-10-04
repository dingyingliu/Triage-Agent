module RefModule (
  input  logic [2:0] in,
  output logic [1:0] out
);

  logic [1:0] sum;

  always_comb begin
    sum = 2'd0;
    sum = sum + in[0];
    sum = sum + in[1];
    sum = sum + in[2];
  end

  assign out = sum;

endmodule
