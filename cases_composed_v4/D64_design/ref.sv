
module ref_block1 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

endmodule



module ref_block2 (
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



module ref_block3 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block4 (
  input [2:0] sel,
  input [3:0] data0,
  input [3:0] data1,
  input [3:0] data2,
  input [3:0] data3,
  input [3:0] data4,
  input [3:0] data5,
  output reg [3:0] out
);

  always @(*) begin
    case (sel)
      3'h0: out = data0;
      3'h1: out = data1;
      3'h2: out = data2;
      3'h3: out = data3;
      3'h4: out = data4;
      3'h5: out = data5;
      default: out = 4'b0;
    endcase
  end

endmodule



module ref_block5 (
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



module ref_block6 (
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


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input [14:0] block2_a_hi,
  input [14:0] block2_b_hi,
  input [14:0] block2_c_hi,
  input [14:0] block2_d_hi,
  input [14:0] block2_e_hi,
  input [14:0] block2_f_hi,
  input [14:0] block2_g_hi,
  input [14:0] block2_h_hi,
  input [15:0] block2_i,
  input [2:0] block2_sel_hi,
  input [83:0] block3_in_hi,
  input [3:0] block4_data2,
  input [3:0] block4_data5,
  output block5_out_always_comb,
  output block6_walk_left,
  output block6_walk_right
);

  wire block1_out_assign;
  wire block1_out_alwaysblock;
  wire [15:0] block2_out;
  wire [99:0] block3_out;
  wire [3:0] block4_out;
  wire block5_out_assign;
  wire block5_out_always_ff;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .out_assign(block1_out_assign),
    .out_alwaysblock(block1_out_alwaysblock)
  );

  ref_block2 u2 (
    .a({block2_a_hi, block1_out_assign}),
    .b({block2_b_hi, block1_out_alwaysblock}),
    .c({block2_c_hi, block1_out_alwaysblock}),
    .d({block2_d_hi, block1_out_assign}),
    .e({block2_e_hi, block1_out_assign}),
    .f({block2_f_hi, block1_out_alwaysblock}),
    .g({block2_g_hi, block1_out_alwaysblock}),
    .h({block2_h_hi, block1_out_alwaysblock}),
    .i(block2_i),
    .sel({block2_sel_hi, block1_out_alwaysblock}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .sel(block3_out[2:0]),
    .data0(block3_out[3:0]),
    .data1(block2_out[3:0]),
    .data2(block4_data2),
    .data3(block2_out[3:0]),
    .data4(block2_out[3:0]),
    .data5(block4_data5),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .a(block4_out[0]),
    .b(block1_out_alwaysblock),
    .out_assign(block5_out_assign),
    .out_always_comb(block5_out_always_comb),
    .out_always_ff(block5_out_always_ff)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_out_assign),
    .bump_right(block5_out_always_ff),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right)
  );

endmodule
