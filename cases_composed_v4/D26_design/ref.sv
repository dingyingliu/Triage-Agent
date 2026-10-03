
module ref_block1 (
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



module ref_block2 (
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
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block5 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  always @(posedge clk)
    if (reset)
      q <= 0;
    else
      q <= d;

endmodule



module ref_block6 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  parameter BYTE1=0, BYTE2=1, BYTE3=2, DONE=3;
  reg [1:0] state;
  reg [1:0] next;

  wire in3 = in[3];

  always_comb begin
    case (state)
      BYTE1: next = in3 ? BYTE2 : BYTE1;
      BYTE2: next = BYTE3;
      BYTE3: next = DONE;
      DONE: next = in3 ? BYTE2 : BYTE1;
    endcase
  end

  always @(posedge clk) begin
    if (reset) state <= BYTE1;
      else state <= next;
  end

  assign done = (state==DONE);

endmodule



module ref_block7 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block8 (
  input [3:0] in,
  output reg [1:0] pos
);

  always @(*) begin
    case (in)
      4'h0: pos = 2'h0;
      4'h1: pos = 2'h0;
      4'h2: pos = 2'h1;
      4'h3: pos = 2'h0;
      4'h4: pos = 2'h2;
      4'h5: pos = 2'h0;
      4'h6: pos = 2'h1;
      4'h7: pos = 2'h0;
      4'h8: pos = 2'h3;
      4'h9: pos = 2'h0;
      4'ha: pos = 2'h1;
      4'hb: pos = 2'h0;
      4'hc: pos = 2'h2;
      4'hd: pos = 2'h0;
      4'he: pos = 2'h1;
      4'hf: pos = 2'h0;
      default: pos = 2'b0;
    endcase
  end

endmodule



module ref_block9 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block10 (
  input [2:0] a,
  output reg [15:0] q
);

  always @(*)
    case (a)
      0: q = 4658;
      1: q = 44768;
      2: q = 10196;
      3: q = 23054;
      4: q = 8294;
      5: q = 25806;
      6: q = 50470;
      7: q = 12057;
    endcase

endmodule


module RefModule (
  input clk,
  input reset,
  input [7:0] block1_a,
  input [7:0] block1_b,
  input [7:0] block1_c,
  input [7:0] block1_d,
  input block2_a,
  input block3_p1a,
  input block3_p1b,
  input block3_p1f,
  input block3_p2c,
  input [2:0] block4_in_hi,
  input [6:0] block5_d_hi,
  input [2:0] block8_in_hi,
  input block9_a,
  input [1:0] block10_a_hi,
  output block9_sum,
  output [15:0] block10_q
);

  wire [7:0] block1_min;
  wire block2_out_and;
  wire block2_out_or;
  wire block2_out_xor;
  wire block2_out_nand;
  wire block2_out_nor;
  wire block2_out_xnor;
  wire block2_out_anotb;
  wire block3_p1y;
  wire block3_p2y;
  wire block4_out_and;
  wire block4_out_or;
  wire block4_out_xor;
  wire [7:0] block5_q;
  wire block6_done;
  wire block7_q;
  wire [1:0] block8_pos;
  wire block9_cout;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .min(block1_min)
  );

  ref_block2 u2 (
    .a(block2_a),
    .b(block1_min[0]),
    .out_and(block2_out_and),
    .out_or(block2_out_or),
    .out_xor(block2_out_xor),
    .out_nand(block2_out_nand),
    .out_nor(block2_out_nor),
    .out_xnor(block2_out_xnor),
    .out_anotb(block2_out_anotb)
  );

  ref_block3 u3 (
    .p1a(block3_p1a),
    .p1b(block3_p1b),
    .p1c(block2_out_xnor),
    .p1d(block2_out_and),
    .p1e(block2_out_anotb),
    .p1f(block3_p1f),
    .p2a(block2_out_nand),
    .p2b(block2_out_xor),
    .p2c(block3_p2c),
    .p2d(block2_out_nor),
    .p1y(block3_p1y),
    .p2y(block3_p2y)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_p1y}),
    .out_and(block4_out_and),
    .out_or(block4_out_or),
    .out_xor(block4_out_xor)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .d({block5_d_hi, block4_out_or}),
    .q(block5_q)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .in(block5_q),
    .done(block6_done)
  );

  ref_block7 u7 (
    .a(block6_done),
    .b(block4_out_xor),
    .c(block2_out_or),
    .d(block3_p2y),
    .q(block7_q)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_q}),
    .pos(block8_pos)
  );

  ref_block9 u9 (
    .a(block9_a),
    .b(block8_pos[0]),
    .cin(block4_out_and),
    .cout(block9_cout),
    .sum(block9_sum)
  );

  ref_block10 u10 (
    .a({block10_a_hi, block9_cout}),
    .q(block10_q)
  );

endmodule
