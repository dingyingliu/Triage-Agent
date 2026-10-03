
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
  input in,
  input areset,
  output out
);

  parameter A=0, B=1, C=2, D=3;
  reg [1:0] state;
  reg [1:0] next;

  always_comb begin
  case (state)
    A: next = in ? B : A;
    B: next = in ? B : C;
    C: next = in ? D : A;
    D: next = in ? B : C;
  endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= A;
      else state <= next;
  end

  assign out = (state==D);

endmodule



module ref_block3 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block4 (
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



module ref_block5 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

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



module ref_block7 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

endmodule


module RefModule (
  input clk,
  input reset,
  input [99:0] block1_in,
  input [6:0] block5_in_hi,
  input block7_A_hi,
  input [1:0] block7_B,
  output block6_walk_left,
  output block7_z
);

  wire [99:0] block1_out_both;
  wire [99:0] block1_out_any;
  wire [99:0] block1_out_different;
  wire block2_out;
  wire [7:0] block3_out;
  wire block4_out;
  wire [31:0] block5_out;
  wire block6_walk_right;

  ref_block1 u1 (
    .in(block1_in),
    .out_both(block1_out_both),
    .out_any(block1_out_any),
    .out_different(block1_out_different)
  );

  ref_block2 u2 (
    .clk(clk),
    .areset(reset),
    .in(block1_out_both[0]),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in(block1_out_any[7:0]),
    .out(block3_out)
  );

  ref_block4 u4 (
    .a(block2_out),
    .b(block3_out[0]),
    .c(block1_out_different[0]),
    .d(block3_out[0]),
    .out(block4_out)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block4_out}),
    .out(block5_out)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_out[0]),
    .bump_right(block4_out),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right)
  );

  ref_block7 u7 (
    .A({block7_A_hi, block6_walk_right}),
    .B(block7_B),
    .z(block7_z)
  );

endmodule
