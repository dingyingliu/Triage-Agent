
module ref_block1 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block2 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block3 (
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



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block1_c,
  input block1_d,
  input [98:0] block2_in_hi,
  input [1:0] block4_a_hi,
  input [6:0] block6_in_hi,
  output [1:0] block5_next_state,
  output [7:0] block6_out
);

  wire block1_out;
  wire block2_out_xor;
  wire [3:0] block3_q;
  wire [15:0] block4_q;
  wire block5_out;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .out(block1_out)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_out}),
    .out_and(),
    .out_or(),
    .out_xor(block2_out_xor)
  );

  ref_block3 u3 (
    .clk(clk),
    .reset(reset),
    .q(block3_q)
  );

  ref_block4 u4 (
    .a({block4_a_hi, block2_out_xor}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .in(block4_q[0]),
    .state(block3_q[1:0]),
    .next_state(block5_next_state),
    .out(block5_out)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_out}),
    .out(block6_out)
  );

endmodule
