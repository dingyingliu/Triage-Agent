module RefModule (
  input [15:0] scancode,
  output left,
  output down,
  output right,
  output up
);

  wire [3:0] decoded = (scancode == 16'he06b) ? 4'b0100 :
                       (scancode == 16'he072) ? 4'b0010 :
                       (scancode == 16'he074) ? 4'b0001 :
                       (scancode == 16'he075) ? 4'b1000 : 4'b0000;

  assign left  = decoded[2];
  assign down  = decoded[1];
  assign right = decoded[0];
  assign up    = decoded[3];

endmodule
