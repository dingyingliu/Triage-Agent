
module ref_block1 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block2 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block3 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block4 (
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



module ref_block5 (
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
  input [99:0] block1_in,
  input [98:0] block2_in_hi,
  input [6:0] block5_in_hi,
  input block6_bump_left,
  output [31:0] block3_out,
  output block5_done,
  output block6_walk_left,
  output block6_walk_right
);

  wire block1_out_xor;
  wire [99:0] block2_out_both;
  wire [99:0] block2_out_any;
  wire [99:0] block2_out_different;
  wire block4_f;

  ref_block1 u1 (
    .in(block1_in),
    .out_and(),
    .out_or(),
    .out_xor(block1_out_xor)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_out_xor}),
    .out_both(block2_out_both),
    .out_any(block2_out_any),
    .out_different(block2_out_different)
  );

  ref_block3 u3 (
    .in(block2_out_both[31:0]),
    .out(block3_out)
  );

  ref_block4 u4 (
    .x(block2_out_different[3:0]),
    .f(block4_f)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .in({block5_in_hi, block4_f}),
    .done(block5_done)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block6_bump_left),
    .bump_right(block2_out_any[0]),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right)
  );

endmodule
