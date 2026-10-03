
module ref_block1 (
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



module ref_block2 (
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
  input [7:0] d,
  input areset,
  output reg [7:0] q
);

  always @(posedge clk, posedge areset)
    if (areset)
      q <= 0;
    else
      q <= d;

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
  input in,
  input reset,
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

  always @(posedge clk) begin
    if (reset) state <= A;
      else state <= next;
  end

  assign out = (state==D);

endmodule



module ref_block7 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule


module RefModule (
  input clk,
  input reset,
  input [7:0] block1_d,
  input [7:0] block2_b,
  input [246:0] block3_in_hi,
  input block5_a,
  input [6:0] block7_in_hi,
  output block5_out_assign,
  output block6_out,
  output [31:0] block7_out
);

  wire [7:0] block1_q;
  wire [7:0] block2_min;
  wire [7:0] block3_out;
  wire [7:0] block4_q;
  wire block5_out_always_comb;
  wire block5_out_always_ff;

  ref_block1 u1 (
    .clk(clk),
    .reset(reset),
    .d(block1_d),
    .q(block1_q)
  );

  ref_block2 u2 (
    .a(block1_q),
    .b(block2_b),
    .c(block1_q),
    .d(block1_q),
    .min(block2_min)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_min}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .clk(clk),
    .areset(reset),
    .d(block3_out),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .a(block5_a),
    .b(block4_q[0]),
    .out_assign(block5_out_assign),
    .out_always_comb(block5_out_always_comb),
    .out_always_ff(block5_out_always_ff)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .in(block5_out_always_ff),
    .out(block6_out)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block5_out_always_comb}),
    .out(block7_out)
  );

endmodule
