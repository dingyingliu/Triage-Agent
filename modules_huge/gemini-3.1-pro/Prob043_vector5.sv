module RefModule (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  wire [4:0] v = {a, b, c, d, e};

  assign out = {
    {5{v[4]}} ^~ v,
    {5{v[3]}} ^~ v,
    {5{v[2]}} ^~ v,
    {5{v[1]}} ^~ v,
    {5{v[0]}} ^~ v
  };

endmodule
