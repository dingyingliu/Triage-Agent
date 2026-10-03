
module ref_block1 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block2 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block3 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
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
  input block1_j,
  input block1_k,
  input [6:0] block2_in_hi,
  input [222:0] block3_in_hi,
  input [6:0] block5_code_hi,
  input [2:0] block6_in_hi,
  output block4_walk_right,
  output [3:0] block5_out,
  output block6_out_and,
  output block6_out_or,
  output block6_out_xor
);

  wire block1_Q;
  wire [31:0] block2_out;
  wire [7:0] block3_out;
  wire block4_walk_left;
  wire block5_valid;

  ref_block1 u1 (
    .clk(clk),
    .j(block1_j),
    .k(block1_k),
    .Q(block1_Q)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_Q}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .clk(clk),
    .areset(reset),
    .bump_left(block3_out[0]),
    .bump_right(block1_Q),
    .walk_left(block4_walk_left),
    .walk_right(block4_walk_right)
  );

  ref_block5 u5 (
    .code({block5_code_hi, block4_walk_left}),
    .out(block5_out),
    .valid(block5_valid)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_valid}),
    .out_and(block6_out_and),
    .out_or(block6_out_or),
    .out_xor(block6_out_xor)
  );

endmodule
