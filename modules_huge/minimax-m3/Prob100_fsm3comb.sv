module RefModule (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter S0=0, S1=1, S2=2, S3=3;

  always_comb begin
    if (state == S0)
      next_state = in ? S1 : S0;
    else if (state == S1)
      next_state = in ? S1 : S2;
    else if (state == S2)
      next_state = in ? S3 : S0;
    else
      next_state = in ? S1 : S2;
  end

  assign out = (state == S3);

endmodule
