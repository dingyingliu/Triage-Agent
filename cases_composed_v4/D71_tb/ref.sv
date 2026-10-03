module ref_block1 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [6:0] ones_count;
  integer idx;
  reg [6:0] acc;

  always @* begin
    acc = 7'd0;
    for (idx = 0; idx < 100; idx = idx + 1)
      acc = acc + {6'b000000, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'd100);
  assign out_or  = (ones_count != 7'd0);
  assign out_xor = ones_count[0];

endmodule

module ref_block2 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  wire [99:0] up_shift = {in[0], in[99:1]};

  genvar g;
  generate
    for (g = 0; g < 100; g = g + 1) begin : per_bit
      if (g == 99) begin : top
        assign out_both[g] = 1'b0;
      end else begin : rest
        assign out_both[g] = in[g] & in[g+1];
      end
      if (g == 0) begin : bottom
        assign out_any[g] = 1'b0;
      end else begin : others
        assign out_any[g] = in[g] | in[g-1];
      end
      assign out_different[g] = in[g] ^ up_shift[g];
    end
  endgenerate

endmodule

module ref_block3 (
  input [31:0] in,
  output [31:0] out
);

  wire [7:0] b0 = in[7:0];
  wire [7:0] b1 = in[15:8];
  wire [7:0] b2 = in[23:16];
  wire [7:0] b3 = in[31:24];

  assign out[31:24] = b0;
  assign out[23:16] = b1;
  assign out[15:8]  = b2;
  assign out[7:0]   = b3;

endmodule

module ref_block4 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block5 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  reg [3:0] oh;

  wire start = in[3];

  wire [3:0] nxt = {
    oh[2],
    oh[1],
    (oh[0] | oh[3]) & start,
    ((oh[0] | oh[3]) & ~start)
  };

  always @(posedge clk) begin
    if (reset) oh <= 4'h1;
    else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
  end

  assign done = nxt[3];

endmodule

module ref_block6 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  reg facing_right;

  wire flip = facing_right ? bump_right : bump_left;

  always @(posedge clk or posedge areset) begin
    if (areset)
      facing_right <= 1'b0;
    else
      facing_right <= facing_right ^ flip;
  end

  assign walk_right = facing_right;
  assign walk_left = ~facing_right;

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
