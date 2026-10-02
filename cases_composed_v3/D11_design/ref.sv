
module ref_block1 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block2 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block3 (
  input [15:0] a,
  input [15:0] b,
  input [15:0] c,
  input [15:0] d,
  input [15:0] e,
  input [15:0] f,
  input [15:0] g,
  input [15:0] h,
  input [15:0] i,
  input [3:0] sel,
  output logic [15:0] out
);

  always @(*) begin
    out = '1;
    case (sel)
      4'h0: out = a;
      4'h1: out = b;
      4'h2: out = c;
      4'h3: out = d;
      4'h4: out = e;
      4'h5: out = f;
      4'h6: out = g;
      4'h7: out = h;
      4'h8: out = i;
    endcase
  end

endmodule



module ref_block4 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block5 (
  input x3,
  input x2,
  input x1,
  output f
);

  assign f = ( ~x3 & x2 & ~x1 ) |
        ( ~x3 & x2 & x1 ) |
        ( x3 & ~x2 & x1 ) |
        ( x3 & x2 & x1 ) ;

endmodule



module ref_block6 (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire w1, w2;
  assign w1 = a&b;
  assign w2 = c&d;
  assign out = w1|w2;
  assign out_n = ~out;

endmodule



module ref_block7 (
  input [7:0] code,
  output reg [3:0] out,
  output reg valid
);

  // uhh.. make a case statement: maps scancode to 0-9, but accidentally
  // infer a latch? and have one of the entries be wrong? (duplicate
  // case, using different base!)

  always @(*) begin
    out = 0;
    valid = 1;
    case (code)
      8'h45: out = 0;
      8'h16: out = 1;
      8'h1e: out = 2;
      8'h26: out = 3;
      8'h25: out = 4;
      8'h2e: out = 5;
      8'h36: out = 6;
      8'h3d: out = 7;
      8'h3e: out = 8;
      8'h46: out = 9;
      default: valid = 0;
    endcase
  end

endmodule



module ref_block8 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block9 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block1_c,
  input block1_d,
  input [98:0] block2_in_hi,
  input [14:0] block3_a_hi,
  input [14:0] block3_b_hi,
  input [14:0] block3_c_hi,
  input [15:0] block3_d,
  input [14:0] block3_e_hi,
  input [15:0] block3_f,
  input [14:0] block3_g_hi,
  input [14:0] block3_h_hi,
  input [14:0] block3_i_hi,
  input [2:0] block3_sel_hi,
  input [1007:0] block4_in_hi,
  input [7:0] block4_sel,
  input block6_c,
  input block6_d,
  input [6:0] block7_code_hi,
  input [3:0] block8_a_hi,
  input [7:0] block8_b,
  input [2:0] block9_in_hi,
  output block6_out_n,
  output [7:0] block8_s,
  output block8_overflow,
  output block9_out_and,
  output block9_out_or,
  output block9_out_xor
);

  wire block1_q;
  wire block2_out_xor;
  wire [15:0] block3_out;
  wire [3:0] block4_out;
  wire block5_f;
  wire block6_out;
  wire [3:0] block7_out;
  wire block7_valid;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .q(block1_q)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_q}),
    .out_and(),
    .out_or(),
    .out_xor(block2_out_xor)
  );

  ref_block3 u3 (
    .a({block3_a_hi, block2_out_xor}),
    .b({block3_b_hi, block2_out_xor}),
    .c({block3_c_hi, block1_q}),
    .d(block3_d),
    .e({block3_e_hi, block1_q}),
    .f(block3_f),
    .g({block3_g_hi, block2_out_xor}),
    .h({block3_h_hi, block2_out_xor}),
    .i({block3_i_hi, block2_out_xor}),
    .sel({block3_sel_hi, block2_out_xor}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out}),
    .sel(block4_sel),
    .out(block4_out)
  );

  ref_block5 u5 (
    .x3(block4_out[0]),
    .x2(block1_q),
    .x1(block1_q),
    .f(block5_f)
  );

  ref_block6 u6 (
    .a(block5_f),
    .b(block3_out[0]),
    .c(block6_c),
    .d(block6_d),
    .out(block6_out),
    .out_n(block6_out_n)
  );

  ref_block7 u7 (
    .code({block7_code_hi, block6_out}),
    .out(block7_out),
    .valid(block7_valid)
  );

  ref_block8 u8 (
    .a({block8_a_hi, block7_out}),
    .b(block8_b),
    .s(block8_s),
    .overflow(block8_overflow)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block7_valid}),
    .out_and(block9_out_and),
    .out_or(block9_out_or),
    .out_xor(block9_out_xor)
  );

endmodule
