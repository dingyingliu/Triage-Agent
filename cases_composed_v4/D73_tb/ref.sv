module ref_block1 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (in[3] & ~in[2]));

endmodule

module ref_block2 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'b11) & (hi_pair == 2'b11);
  assign out_or  = (lo_pair != 2'b00) | (hi_pair != 2'b00);
  assign out_xor = (lo_pair[0] ^ lo_pair[1]) ^ (hi_pair[1] ^ hi_pair[0]);

endmodule

module ref_block3 (
  input a,
  input b,
  input c,
  output out
);

  wire [2:0] packed_in = {a, b, c};
  reg res;

  always @* begin
    case (packed_in)
      3'b000: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign out = res;

endmodule

module ref_block4 (
  input [2:0] in,
  output [1:0] out
);

  reg [1:0] result;

  always @* begin
    case (in)
      3'b000: result = 2'd0;
      3'b001: result = 2'd1;
      3'b010: result = 2'd1;
      3'b100: result = 2'd1;
      3'b011: result = 2'd2;
      3'b101: result = 2'd2;
      3'b110: result = 2'd2;
      default: result = 2'd3;
    endcase
  end

  assign out = result;

endmodule

module ref_block5 (
  input x,
  input y,
  output z
);

  reg result;

  always @* begin
    case ({x, y})
      2'b10:   result = 1'b1;
      default: result = 1'b0;
    endcase
  end

  assign z = result;

endmodule

module ref_block6 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  output walk_left,
  output walk_right,
  output aaah
);

  reg dir;
  reg fall;

  always @(posedge clk, posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      fall <= 1'b0;
    end else begin
      fall <= ~ground;
      if (bump_right && !fall) begin
        if (dir == 1'b0 && bump_left) dir <= 1'b1;
        else if (dir == 1'b1 && bump_right) dir <= 1'b0;
      end
    end
  end

  assign walk_left = ~fall & ~dir;
  assign walk_right = ~fall & dir;
  assign aaah = fall;

endmodule

module ref_block7 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  assign out_or_bitwise = ~(~a & ~b);
  assign out_or_logical = (|a) | (|b);
  assign out_not[2:0] = ~a;
  assign out_not[5:3] = ~b;

endmodule

module ref_block8 (
  input [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[0] = 16'h1232;
  assign lut[1] = 16'haee0;
  assign lut[2] = 16'h27d4;
  assign lut[3] = 16'h5a0e;
  assign lut[4] = 16'h2066;
  assign lut[5] = 16'h64ce;
  assign lut[6] = 16'hc526;
  assign lut[7] = 16'h2f19;

  assign q = lut[a];

endmodule

module RefModule (
  input clk,
  input reset,
  input [3:0] block1_in,
  input [1:0] block2_in_hi,
  input [1:0] block4_in_hi,
  input block5_x,
  input block6_bump_left,
  input [2:0] block7_a,
  input [1:0] block7_b_hi,
  input [1:0] block8_a_hi,
  output block6_aaah,
  output [2:0] block7_out_or_bitwise,
  output block7_out_or_logical,
  output [5:0] block7_out_not,
  output [15:0] block8_q
);

  wire [1:0] block1_pos;
  wire block2_out_and;
  wire block2_out_or;
  wire block2_out_xor;
  wire block3_out;
  wire [1:0] block4_out;
  wire block5_z;
  wire block6_walk_left;
  wire block6_walk_right;

  ref_block1 u1 (
    .in(block1_in),
    .pos(block1_pos)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_pos}),
    .out_and(block2_out_and),
    .out_or(block2_out_or),
    .out_xor(block2_out_xor)
  );

  ref_block3 u3 (
    .a(block2_out_and),
    .b(block2_out_xor),
    .c(block2_out_or),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .x(block5_x),
    .y(block4_out[0]),
    .z(block5_z)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block6_bump_left),
    .bump_right(block5_z),
    .ground(block2_out_xor),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right),
    .aaah(block6_aaah)
  );

  ref_block7 u7 (
    .a(block7_a),
    .b({block7_b_hi, block6_walk_right}),
    .out_or_bitwise(block7_out_or_bitwise),
    .out_or_logical(block7_out_or_logical),
    .out_not(block7_out_not)
  );

  ref_block8 u8 (
    .a({block8_a_hi, block6_walk_left}),
    .q(block8_q)
  );

endmodule
