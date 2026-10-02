
module ref_block1 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block2 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block3 (
  input p1a,
  input p1b,
  input p1c,
  input p1d,
  input p1e,
  input p1f,
  output p1y,
  input p2a,
  input p2b,
  input p2c,
  input p2d,
  output p2y
);

  assign p1y = &{p1a, p1b, p1c} | &{p1d, p1e, p1f};
  assign p2y = &{p2a, p2b} | &{p2c, p2d};

endmodule



module ref_block4 (
  input a,
  input b,
  output out_and,
  output out_or,
  output out_xor,
  output out_nand,
  output out_nor,
  output out_xnor,
  output out_anotb
);

  assign out_and = a&b;
  assign out_or = a|b;
  assign out_xor = a^b;
  assign out_nand = ~(a&b);
  assign out_nor = ~(a|b);
  assign out_xnor = a^~b;
  assign out_anotb = a & ~b;

endmodule



module ref_block5 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block6 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block7 (
  input a,
  input b,
  input c,
  input d,
  output reg out
);

  always @(*) begin
    case({a,b,c,d})
      4'h0: out = 0;
      4'h1: out = 1;
      4'h3: out = 0;
      4'h2: out = 1;
      4'h4: out = 1;
      4'h5: out = 0;
      4'h7: out = 1;
      4'h6: out = 0;
      4'hc: out = 0;
      4'hd: out = 1;
      4'hf: out = 0;
      4'he: out = 1;
      4'h8: out = 1;
      4'h9: out = 0;
      4'hb: out = 1;
      4'ha: out = 0;
    endcase
  end

endmodule



module ref_block8 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block1_c,
  input block3_p1b,
  input block3_p1f,
  input block3_p2a,
  input block3_p2c,
  input block5_c,
  input [1:0] block6_in_hi,
  input block7_b,
  input block8_a,
  input block8_c,
  output block5_out,
  output block8_q
);

  wire block1_out;
  wire block2_out;
  wire block3_p1y;
  wire block3_p2y;
  wire block4_out_and;
  wire block4_out_or;
  wire block4_out_xor;
  wire block4_out_nand;
  wire block4_out_nor;
  wire block4_out_xnor;
  wire block4_out_anotb;
  wire [1:0] block6_out;
  wire block7_out;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .out(block1_out)
  );

  ref_block2 u2 (
    .in1(block1_out),
    .in2(block1_out),
    .in3(block1_out),
    .out(block2_out)
  );

  ref_block3 u3 (
    .p1a(block2_out),
    .p1b(block3_p1b),
    .p1c(block2_out),
    .p1d(block1_out),
    .p1e(block2_out),
    .p1f(block3_p1f),
    .p2a(block3_p2a),
    .p2b(block2_out),
    .p2c(block3_p2c),
    .p2d(block2_out),
    .p1y(block3_p1y),
    .p2y(block3_p2y)
  );

  ref_block4 u4 (
    .a(block3_p2y),
    .b(block3_p1y),
    .out_and(block4_out_and),
    .out_or(block4_out_or),
    .out_xor(block4_out_xor),
    .out_nand(block4_out_nand),
    .out_nor(block4_out_nor),
    .out_xnor(block4_out_xnor),
    .out_anotb(block4_out_anotb)
  );

  ref_block5 u5 (
    .a(block4_out_and),
    .b(block4_out_xnor),
    .c(block5_c),
    .d(block4_out_nand),
    .out(block5_out)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block4_out_nor}),
    .out(block6_out)
  );

  ref_block7 u7 (
    .a(block4_out_xor),
    .b(block7_b),
    .c(block4_out_anotb),
    .d(block4_out_or),
    .out(block7_out)
  );

  ref_block8 u8 (
    .a(block8_a),
    .b(block7_out),
    .c(block3_p2c),
    .d(block6_out[0]),
    .q(block8_q)
  );

endmodule
