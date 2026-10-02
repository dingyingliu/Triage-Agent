module RefModule (
  input [15:0] scancode,
  output left,
  output down,
  output right,
  output up
);

  wire hi_ok = (scancode[15:8] == 8'hE0);
  wire [7:0] lo = scancode[7:0];

  assign left  = hi_ok & (lo == 8'h6B);
  assign down  = hi_ok & (lo == 8'h72);
  assign right = hi_ok & (lo == 8'h74);
  assign up    = hi_ok & (lo == 8'h75);

endmodule
