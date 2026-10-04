module RefModule (
  input [15:0] scancode,
  output left,
  output down,
  output right,
  output up
);

  wire [15:0] code = scancode;

  assign left  = (code == 16'he06b);
  assign down  = (code == 16'he072);
  assign right = (code == 16'he074);
  assign up    = (code == 16'he075);

endmodule
