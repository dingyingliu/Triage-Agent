
module ref_block1 (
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



module ref_block2 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block3 (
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



module ref_block4 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule



module ref_block5 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  assign out_or_bitwise = a | b;
  assign out_or_logical = a || b;
  assign out_not = {~b,~a};

endmodule



module ref_block6 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block7 (
  input clk,
  input x,
  output z
);

  reg [2:0] s = 0;

  always @(posedge clk) begin
    s <= { s[2] ^ x, ~s[1] & x, ~s[0] | x };
  end

  assign z = ~|s;

endmodule



module ref_block8 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block9 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  always @(posedge clk) begin
    if (load)
      q <= data;
    else begin
      q <=
      ~((q[$bits(q)-1:1] & q[$bits(q)-1:0] & {q[$bits(q)-2:0], 1'b0}) |
      (~q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) |
      (q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) )
      ;
    end
  end

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block1_c,
  input block1_d,
  input block2_b,
  input block2_d,
  input block4_a,
  input [2:0] block5_a,
  input [1:0] block5_b_hi,
  input [98:0] block6_in_hi,
  input block8_a,
  input block8_b,
  input block8_c,
  input block8_d,
  input [510:0] block9_data_hi,
  output block3_out_nor,
  output [5:0] block5_out_not,
  output [99:0] block6_out,
  output block7_z,
  output [24:0] block8_out,
  output [511:0] block9_q
);

  wire block1_out;
  wire block2_q;
  wire block3_out_and;
  wire block3_out_or;
  wire block3_out_xor;
  wire block3_out_nand;
  wire block3_out_xnor;
  wire block3_out_anotb;
  wire block4_q;
  wire [2:0] block5_out_or_bitwise;
  wire block5_out_or_logical;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a(block1_out),
    .b(block2_b),
    .c(block1_out),
    .d(block2_d),
    .q(block2_q)
  );

  ref_block3 u3 (
    .a(block2_q),
    .b(block1_out),
    .out_and(block3_out_and),
    .out_or(block3_out_or),
    .out_xor(block3_out_xor),
    .out_nand(block3_out_nand),
    .out_nor(block3_out_nor),
    .out_xnor(block3_out_xnor),
    .out_anotb(block3_out_anotb)
  );

  ref_block4 u4 (
    .a(block4_a),
    .b(block3_out_xor),
    .c(block3_out_nand),
    .d(block3_out_or),
    .q(block4_q)
  );

  ref_block5 u5 (
    .a(block5_a),
    .b({block5_b_hi, block3_out_anotb}),
    .out_or_bitwise(block5_out_or_bitwise),
    .out_or_logical(block5_out_or_logical),
    .out_not(block5_out_not)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block3_out_and}),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .x(block3_out_xnor),
    .z(block7_z)
  );

  ref_block8 u8 (
    .a(block8_a),
    .b(block8_b),
    .c(block8_c),
    .d(block8_d),
    .e(block5_out_or_bitwise[0]),
    .out(block8_out)
  );

  ref_block9 u9 (
    .clk(clk),
    .load(block5_out_or_logical),
    .data({block9_data_hi, block4_q}),
    .q(block9_q)
  );

endmodule
