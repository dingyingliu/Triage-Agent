
module ref_block1 (
  input [3:0] x,
  output logic f
);

  always_comb begin
    case (x)
      4'h0: f = 1;
      4'h1: f = 1;
      4'h2: f = 0;
      4'h3: f = 0;
      4'h4: f = 1;
      4'h5: f = 1;
      4'h6: f = 1;
      4'h7: f = 0;
      4'h8: f = 0;
      4'h9: f = 0;
      4'ha: f = 0;
      4'hb: f = 0;
      4'hc: f = 1;
      4'hd: f = 0;
      4'he: f = 1;
      4'hf: f = 1;
    endcase
  end

endmodule



module ref_block2 (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  reg c;
  always @(posedge clk)
    c <= a&b | a&c | b&c;

  assign q = a^b^c;
  assign state = c;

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
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block5 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block6 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter A=0, B=1, C=2, D=3;

  always_comb begin
    case (state)
      A: next_state = in ? B : A;
      B: next_state = in ? B : C;
      C: next_state = in ? D : A;
      D: next_state = in ? B : C;
    endcase
  end

  assign out = (state==D);

endmodule



module ref_block7 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block8 (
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



module ref_block9 (
  input [99:0] in,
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
  input [3:0] block1_x,
  input block2_b,
  input [15:0] block3_a,
  input [15:0] block3_b,
  input [14:0] block3_c_hi,
  input [14:0] block3_d_hi,
  input [14:0] block3_e_hi,
  input [14:0] block3_f_hi,
  input [15:0] block3_g,
  input [14:0] block3_h_hi,
  input [14:0] block3_i_hi,
  input [3:0] block3_sel,
  input block4_x,
  input [1:0] block5_in_hi,
  input [1:0] block6_state,
  input block7_d,
  input block8_a,
  input [98:0] block9_in_hi,
  output block8_out_assign,
  output block8_out_always_comb,
  output block9_out_xor
);

  wire block1_f;
  wire block2_q;
  wire block2_state;
  wire [15:0] block3_out;
  wire block4_z;
  wire [1:0] block5_out;
  wire [1:0] block6_next_state;
  wire block6_out;
  wire [24:0] block7_out;
  wire block8_out_always_ff;

  ref_block1 u1 (
    .x(block1_x),
    .f(block1_f)
  );

  ref_block2 u2 (
    .clk(clk),
    .a(block1_f),
    .b(block2_b),
    .q(block2_q),
    .state(block2_state)
  );

  ref_block3 u3 (
    .a(block3_a),
    .b(block3_b),
    .c({block3_c_hi, block2_state}),
    .d({block3_d_hi, block2_q}),
    .e({block3_e_hi, block2_state}),
    .f({block3_f_hi, block2_state}),
    .g(block3_g),
    .h({block3_h_hi, block1_f}),
    .i({block3_i_hi, block2_q}),
    .sel(block3_sel),
    .out(block3_out)
  );

  ref_block4 u4 (
    .x(block4_x),
    .y(block3_out[0]),
    .z(block4_z)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block4_z}),
    .out(block5_out)
  );

  ref_block6 u6 (
    .in(block5_out[0]),
    .state(block6_state),
    .next_state(block6_next_state),
    .out(block6_out)
  );

  ref_block7 u7 (
    .a(block6_next_state[0]),
    .b(block6_out),
    .c(block2_state),
    .d(block7_d),
    .e(block1_f),
    .out(block7_out)
  );

  ref_block8 u8 (
    .clk(clk),
    .a(block8_a),
    .b(block7_out[0]),
    .out_assign(block8_out_assign),
    .out_always_comb(block8_out_always_comb),
    .out_always_ff(block8_out_always_ff)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_out_always_ff}),
    .out_and(),
    .out_or(),
    .out_xor(block9_out_xor)
  );

endmodule
