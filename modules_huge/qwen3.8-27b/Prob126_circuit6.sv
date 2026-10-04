module RefModule (
  input [2:0] a,
  output [15:0] q
);

  assign q = a[2] ? (a[1] ? (a[0] ? 16'h2F19 : 16'hC526)
                          : (a[0] ? 16'h64CE : 16'h2066))
                  : (a[1] ? (a[0] ? 16'h5A0E : 16'h27D4)
                          : (a[0] ? 16'hAEE0 : 16'h1232));

endmodule
