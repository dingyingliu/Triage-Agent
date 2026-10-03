
module ref_block1 (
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



module ref_block2 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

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



module ref_block5 (
  input [7:0] in,
  output reg [2:0] pos
);

  always @(*) begin
    casez (in)
      default : pos = 2'h0;
      8'bzzzzzzz1: pos = 3'h0;
      8'bzzzzzz1z: pos = 3'h1;
      8'bzzzzz1zz: pos = 3'h2;
      8'bzzzz1zzz: pos = 3'h3;
      8'bzzz1zzzz: pos = 3'h4;
      8'bzz1zzzzz: pos = 3'h5;
      8'bz1zzzzzz: pos = 3'h6;
      8'b1zzzzzzz: pos = 3'h7;
    endcase
  end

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
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block8 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule


module RefModule (
  input clk,
  input reset,
  input [7:0] block1_in,
  input [253:0] block2_in_hi,
  input block4_state_hi,
  input [5:0] block5_in_hi,
  input [2:0] block6_in_hi,
  input [96:0] block7_in_hi,
  input [98:0] block8_in_hi,
  output [1:0] block6_pos,
  output [99:0] block8_out
);

  wire block1_done;
  wire [7:0] block2_out;
  wire block3_walk_left;
  wire block3_walk_right;
  wire [1:0] block4_next_state;
  wire block4_out;
  wire [2:0] block5_pos;
  wire block7_out_xor;

  ref_block1 u1 (
    .clk(clk),
    .reset(reset),
    .in(block1_in),
    .done(block1_done)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_done}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .bump_left(block2_out[0]),
    .bump_right(block2_out[0]),
    .walk_left(block3_walk_left),
    .walk_right(block3_walk_right)
  );

  ref_block4 u4 (
    .in(block3_walk_right),
    .state({block4_state_hi, block3_walk_left}),
    .next_state(block4_next_state),
    .out(block4_out)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block4_next_state}),
    .pos(block5_pos)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block4_out}),
    .pos(block6_pos)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block5_pos}),
    .out_and(),
    .out_or(),
    .out_xor(block7_out_xor)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_out_xor}),
    .out(block8_out)
  );

endmodule
