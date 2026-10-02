
module ref_block1 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block2 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  assign out_assign = a ^ b;
  always @(*) out_always_comb = a ^ b;
  always @(posedge clk) out_always_ff <= a ^ b;

endmodule



module ref_block3 (
  input clk,
  input [7:0] d,
  input areset,
  output reg [7:0] q
);

  always @(posedge clk, posedge areset)
    if (areset)
      q <= 0;
    else
      q <= d;

endmodule



module ref_block4 (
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



module ref_block5 (
  input clk,
  input load,
  input [1:0] ena,
  input [99:0] data,
  output reg [99:0] q
);

  always @(posedge clk) begin
    if (load)
      q <= data;
    else if (ena == 2'h1)
      q <= {q[0], q[99:1]};
    else if (ena == 2'h2)
      q <= {q[98:0], q[99]};
  end

endmodule



module ref_block6 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output reg [7:0] min
);

  always_comb begin
    min = a;
    if (min > b) min = b;
    if (min > c) min = c;
    if (min > d) min = d;
  end

endmodule



module ref_block7 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block8 (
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


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block1_c,
  input block1_d,
  input block1_e,
  input block2_a,
  input [6:0] block3_d_hi,
  input [14:0] block4_a_hi,
  input [14:0] block4_b_hi,
  input [15:0] block4_c,
  input [7:0] block4_d_hi,
  input [15:0] block4_e,
  input [14:0] block4_f_hi,
  input [15:0] block4_h,
  input [14:0] block4_i_hi,
  input [3:0] block4_sel,
  input block5_load,
  input [98:0] block5_data_hi,
  input [6:0] block6_b_hi,
  input [6:0] block6_c_hi,
  input [7:0] block6_d,
  input block7_cin,
  input block8_a,
  output block7_cout,
  output block8_out_and,
  output block8_out_or,
  output block8_out_xor,
  output block8_out_nand,
  output block8_out_nor,
  output block8_out_xnor,
  output block8_out_anotb
);

  wire [24:0] block1_out;
  wire block2_out_assign;
  wire block2_out_always_comb;
  wire block2_out_always_ff;
  wire [7:0] block3_q;
  wire [15:0] block4_out;
  wire [99:0] block5_q;
  wire [7:0] block6_min;
  wire block7_sum;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .e(block1_e),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .a(block2_a),
    .b(block1_out[0]),
    .out_assign(block2_out_assign),
    .out_always_comb(block2_out_always_comb),
    .out_always_ff(block2_out_always_ff)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .d({block3_d_hi, block2_out_assign}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .a({block4_a_hi, block2_out_always_ff}),
    .b({block4_b_hi, block2_out_always_comb}),
    .c(block4_c),
    .d({block4_d_hi, block3_q}),
    .e(block4_e),
    .f({block4_f_hi, block2_out_always_ff}),
    .g(block1_out[15:0]),
    .h(block4_h),
    .i({block4_i_hi, block2_out_always_ff}),
    .sel(block4_sel),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .load(block5_load),
    .ena(block4_out[1:0]),
    .data({block5_data_hi, block2_out_assign}),
    .q(block5_q)
  );

  ref_block6 u6 (
    .a(block5_q[7:0]),
    .b({block6_b_hi, block2_out_always_ff}),
    .c({block6_c_hi, block2_out_always_comb}),
    .d(block6_d),
    .min(block6_min)
  );

  ref_block7 u7 (
    .a(block6_min[0]),
    .b(block2_out_assign),
    .cin(block7_cin),
    .cout(block7_cout),
    .sum(block7_sum)
  );

  ref_block8 u8 (
    .a(block8_a),
    .b(block7_sum),
    .out_and(block8_out_and),
    .out_or(block8_out_or),
    .out_xor(block8_out_xor),
    .out_nand(block8_out_nand),
    .out_nor(block8_out_nor),
    .out_xnor(block8_out_xnor),
    .out_anotb(block8_out_anotb)
  );

endmodule
