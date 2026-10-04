module RefModule (
  input  [15:0] scancode,
  output        left,
  output        down,
  output        right,
  output        up
);

  wire l_match = (scancode == 16'he06b);
  wire d_match = (scancode == 16'he072);
  wire r_match = (scancode == 16'he074);
  wire u_match = (scancode == 16'he075);

  assign left  = l_match;
  assign down  = d_match;
  assign right = r_match;
  assign up    = u_match;

endmodule
