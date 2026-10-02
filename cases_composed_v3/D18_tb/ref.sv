module ref_block1 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block2 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire left_any;
  wire right_any;

  assign left_any  = ~(~a & ~b);
  assign right_any = ~(~c & ~d);
  assign q = left_any & right_any;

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

  reg [6:0] r;
  assign {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = r;

  always @* begin
    case ({a, b})
      2'b00: r = 7'b0_0_0_1_1_1_0;
      2'b01: r = 7'b0_1_1_1_0_0_0;
      2'b10: r = 7'b0_1_1_1_0_0_1;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule

module ref_block4 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire [3:0] vec = {a, b, c, d};
  reg res;

  always @* begin
    case (vec)
      4'b0000, 4'b0011, 4'b0101, 4'b0110,
      4'b1001, 4'b1010, 4'b1100, 4'b1111: res = 1'b0;
      default: res = 1'b0;
    endcase
  end

  assign q = ~res;

endmodule

module ref_block5 (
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

module ref_block6 (
  input [99:0] in,
  output [99:0] out
);

  genvar g;
  generate
    for (g = 0; g < 100; g = g + 1) begin : rev
      assign out[g] = in[99 - g];
    end
  endgenerate

endmodule

module ref_block7 (
  input clk,
  input x,
  output z
);

  reg xr = 1'b0;
  reg ar = 1'b0;
  reg orr = 1'b0;

  wire nxt_x  = xr ^ x;
  wire nxt_a  = x & ~ar;
  wire nxt_o  = x | ~orr;

  always @(posedge clk) begin
    xr  <= nxt_x;
    ar  <= nxt_a;
    orr <= nxt_o;
  end

  assign z = ~(xr | ar | orr);

endmodule

module ref_block8 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  wire [4:0] v = {a, b, c, d, e};
  genvar i, j;
  generate
    for (i = 0; i < 5; i = i + 1) begin : row
      for (j = 0; j < 5; j = j + 1) begin : col
        assign out[24 - 5*i - j] = (v[4 - i] == v[4 - j]);
      end
    end
  endgenerate

endmodule

module ref_block9 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] lft = {1'b0, q[511:1]};
  wire [511:0] rgt = {q[510:0], 1'b0};
  wire [511:0] nxt = ~((lft & q & rgt) | (~q & ~rgt));

  always @(posedge clk) begin
    q <= load ? data : nxt;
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
