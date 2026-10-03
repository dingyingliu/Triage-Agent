
module ref_block1 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  parameter WL=0, WR=1;
  reg state;
  reg next;

  always_comb begin
    case (state)
      WL: next = bump_left ? WR : WL;
      WR: next = bump_right ? WL: WR;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= WL;
      else state <= next;
  end

  assign walk_left = (state==WL);
  assign walk_right = (state==WR);

endmodule



module ref_block2 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  always @(negedge clk)
    if (reset)
      q <= 8'h34;
    else
      q <= d;

endmodule



module ref_block3 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block4 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block5 (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  assign fan = (mode ? too_cold : too_hot) | fan_on;
  assign heater = (mode & too_cold);
  assign aircon = (~mode & too_hot);

endmodule



module ref_block6 (
  input [7:0] in,
  output reg [2:0] pos
);

  always @(*) begin
    casez (in)
      default : pos = 2'h0;
      8'bzzzzzzz1: pos = 3'h0;
      8'bzzzzzz1z: pos = 3'h1;
      8'bzzzzz1zz: pos = 3'h2;
      8'bzzzz1zzz: pos = 3'h3;
      8'bzzz1zzzz: pos = 3'h4;
      8'bzz1zzzzz: pos = 3'h5;
      8'bz1zzzzzz: pos = 3'h6;
      8'b1zzzzzzz: pos = 3'h7;
    endcase
  end

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_bump_left,
  input block1_bump_right,
  input [6:0] block2_d_hi,
  input block3_c,
  input block5_too_cold,
  input block5_fan_on,
  input [6:0] block6_in_hi,
  output block5_aircon,
  output block5_fan,
  output [2:0] block6_pos
);

  wire block1_walk_left;
  wire block1_walk_right;
  wire [7:0] block2_q;
  wire block3_out;
  wire block4_z;
  wire block5_heater;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .bump_left(block1_bump_left),
    .bump_right(block1_bump_right),
    .walk_left(block1_walk_left),
    .walk_right(block1_walk_right)
  );

  ref_block2 u2 (
    .clk(clk),
    .reset(reset),
    .d({block2_d_hi, block1_walk_left}),
    .q(block2_q)
  );

  ref_block3 u3 (
    .a(block2_q[0]),
    .b(block1_walk_right),
    .c(block3_c),
    .out(block3_out)
  );

  ref_block4 u4 (
    .x(block3_out),
    .y(block2_q[0]),
    .z(block4_z)
  );

  ref_block5 u5 (
    .mode(block4_z),
    .too_cold(block5_too_cold),
    .too_hot(block3_out),
    .fan_on(block5_fan_on),
    .heater(block5_heater),
    .aircon(block5_aircon),
    .fan(block5_fan)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_heater}),
    .pos(block6_pos)
  );

endmodule
