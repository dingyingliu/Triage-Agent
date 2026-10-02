module RefModule (
  input [15:0] scancode,
  output reg left,
  output reg down,
  output reg right,
  output reg up
);

  wire is_prefix = (scancode[15:8] == 8'he0);

  assign left  = is_prefix & (scancode[7:0] == 8'h6b);
  assign down  = is_prefix & (scancode[7:0] == 8'h72);
  assign right = is_prefix & (scancode[7:0] == 8'h74);
  assign up    = is_prefix & (scancode[7:0] == 8'h75);

endmodule
