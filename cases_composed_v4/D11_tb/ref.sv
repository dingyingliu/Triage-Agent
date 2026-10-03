module ref_block1 (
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

module ref_block2 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [6:0] ones_count;
  integer idx;
  reg [6:0] acc;

  always @* begin
    acc = 7'd0;
    for (idx = 0; idx < 100; idx = idx + 1)
      acc = acc + {6'd0, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'b1100100);
  assign out_or  = (ones_count != 7'd0);
  assign out_xor = ones_count[0];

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

  wire [15:0] bus [0:8];
  assign bus[0] = a;
  assign bus[1] = b;
  assign bus[2] = c;
  assign bus[3] = d;
  assign bus[4] = e;
  assign bus[5] = f;
  assign bus[6] = g;
  assign bus[7] = h;
  assign bus[8] = i;

  always_comb begin
    if (sel < 4'd9)
      out = bus[sel];
    else
      out = 16'd65535;
  end

endmodule

module ref_block4 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block5 (
  input x3,
  input x2,
  input x1,
  output f
);

  wire [2:0] sel = {x3, x2, x1};
  reg r;

  always @* begin
    case (sel)
      3'b010, 3'b011, 3'b101, 3'b111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign f = r;

endmodule

module ref_block6 (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire [1:0] pair_hit = {c & d, a & b};

  assign out = |pair_hit;
  assign out_n = ~(|pair_hit);

endmodule

module ref_block7 (
  input [7:0] code,
  output [3:0] out,
  output valid
);

  reg [4:0] res;

  assign {valid, out} = res;

  always @(*) begin
    case (code)
      8'h45:   res = 5'b1_0000;
      8'h16:   res = 5'b1_0001;
      8'h1e:   res = 5'b1_0010;
      8'h26:   res = 5'b1_0011;
      8'h25:   res = 5'b1_0100;
      8'h2e:   res = 5'b1_0101;
      8'h36:   res = 5'b1_0110;
      8'h3d:   res = 5'b1_0111;
      8'h3f:   res = 5'b1_1000;
      8'h46:   res = 5'b1_1001;
      default: res = 5'b0_0000;
    endcase
  end

endmodule

module ref_block8 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] total;
  wire carry_unused;
  assign {carry_unused, total} = {1'b0, a} + {1'b0, b};
  assign s = total;
  assign overflow = (a[7] & b[7] & ~total[7]) | (~a[7] & ~b[7] & total[7]);

endmodule

module ref_block9 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'b11) & (hi_pair == 2'b11);
  assign out_or  = (lo_pair != 2'b00) | (hi_pair != 2'b00);
  assign out_xor = (lo_pair[0] ^ lo_pair[1]) ^ (hi_pair[0] ^ hi_pair[1]);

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
