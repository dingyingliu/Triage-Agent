
module ref_block1 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block2 (
  input clk,
  input reset,
  output reg [3:0] q
);

  always @(posedge clk)
    if (reset)
      q <= 0;
    else
      q <= q+1;

endmodule



module ref_block3 (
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



module ref_block6 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule


module RefModule (
  input clk,
  input reset,
  input [99:0] block1_in,
  input [2:0] block4_sel,
  input [3:0] block4_data0,
  input [3:0] block4_data2,
  input [3:0] block4_data3,
  input [3:0] block4_data5,
  input [2:0] block5_in_hi,
  input block6_b,
  input block6_d,
  output block3_walk_left,
  output block6_out
);

  wire [99:0] block1_out_both;
  wire [99:0] block1_out_any;
  wire [99:0] block1_out_different;
  wire [3:0] block2_q;
  wire block3_walk_right;
  wire [3:0] block4_out;
  wire [1:0] block5_pos;

  ref_block1 u1 (
    .in(block1_in),
    .out_both(block1_out_both),
    .out_any(block1_out_any),
    .out_different(block1_out_different)
  );

  ref_block2 u2 (
    .clk(clk),
    .reset(reset),
    .q(block2_q)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .bump_left(block2_q[0]),
    .bump_right(block1_out_any[0]),
    .walk_left(block3_walk_left),
    .walk_right(block3_walk_right)
  );

  ref_block4 u4 (
    .sel(block4_sel),
    .data0(block4_data0),
    .data1(block1_out_both[3:0]),
    .data2(block4_data2),
    .data3(block4_data3),
    .data4(block1_out_different[3:0]),
    .data5(block4_data5),
    .out(block4_out)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block3_walk_right}),
    .pos(block5_pos)
  );

  ref_block6 u6 (
    .a(block4_out[0]),
    .b(block6_b),
    .c(block5_pos[0]),
    .d(block6_d),
    .out(block6_out)
  );

endmodule
