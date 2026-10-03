
module ref_block1 (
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



module ref_block2 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  always @(negedge clk)
    if (reset)
      q <= 8'h34;
    else
      q <= d;

endmodule



module ref_block3 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block4 (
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



module ref_block5 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block6 (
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



module ref_block7 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  output walk_left,
  output walk_right,
  output aaah
);

  parameter WL=0, WR=1, FALLL=2, FALLR=3;
  reg [1:0] state;
  reg [1:0] next;

  always_comb begin
    case (state)
      WL: next = ground ? (bump_left ? WR : WL) : FALLL;
      WR: next = ground ? (bump_right ? WL: WR) : FALLR;
      FALLL: next = ground ? WL : FALLL;
      FALLR: next = ground ? WR : FALLR;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= WL;
      else state <= next;
  end

  assign walk_left = (state==WL);
  assign walk_right = (state==WR);
  assign aaah = (state == FALLL) || (state == FALLR);

endmodule



module ref_block8 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block9 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule


module RefModule (
  input clk,
  input reset,
  input [2:0] block1_sel,
  input [3:0] block1_data0,
  input [3:0] block1_data1,
  input [3:0] block1_data2,
  input [3:0] block1_data3,
  input [3:0] block1_data4,
  input [3:0] block1_data5,
  input [3:0] block2_d_hi,
  input [91:0] block3_in_hi,
  input [7:0] block4_c,
  input [7:0] block4_d,
  input [1:0] block6_in_hi,
  input block7_bump_right,
  input block8_in2,
  input [6:0] block9_in_hi,
  output block8_out,
  output [31:0] block9_out
);

  wire [3:0] block1_out;
  wire [7:0] block2_q;
  wire [99:0] block3_out_both;
  wire [99:0] block3_out_any;
  wire [99:0] block3_out_different;
  wire [7:0] block4_min;
  wire [1:0] block5_out;
  wire [1:0] block6_pos;
  wire block7_walk_left;
  wire block7_walk_right;
  wire block7_aaah;

  ref_block1 u1 (
    .sel(block1_sel),
    .data0(block1_data0),
    .data1(block1_data1),
    .data2(block1_data2),
    .data3(block1_data3),
    .data4(block1_data4),
    .data5(block1_data5),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .reset(reset),
    .d({block2_d_hi, block1_out}),
    .q(block2_q)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_q}),
    .out_both(block3_out_both),
    .out_any(block3_out_any),
    .out_different(block3_out_different)
  );

  ref_block4 u4 (
    .a(block3_out_any[7:0]),
    .b(block3_out_both[7:0]),
    .c(block4_c),
    .d(block4_d),
    .min(block4_min)
  );

  ref_block5 u5 (
    .in(block3_out_different[2:0]),
    .out(block5_out)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_out}),
    .pos(block6_pos)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .bump_left(block4_min[0]),
    .bump_right(block7_bump_right),
    .ground(block6_pos[0]),
    .walk_left(block7_walk_left),
    .walk_right(block7_walk_right),
    .aaah(block7_aaah)
  );

  ref_block8 u8 (
    .in1(block7_aaah),
    .in2(block8_in2),
    .in3(block7_walk_left),
    .out(block8_out)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block7_walk_right}),
    .out(block9_out)
  );

endmodule
