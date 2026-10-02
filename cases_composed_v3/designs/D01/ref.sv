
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
  input x,
  output z
);

  reg [2:0] s = 0;

  always @(posedge clk) begin
    s <= { s[2] ^ x, ~s[1] & x, ~s[0] | x };
  end

  assign z = ~|s;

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
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block5 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block6 (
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
  input [98:0] block3_in_hi,
  input block5_d,
  input block6_state_hi,
  output [1:0] block6_next_state,
  output block6_out
);

  wire [3:0] block1_out;
  wire block2_z;
  wire [99:0] block3_out;
  wire block4_out_and;
  wire block4_out_or;
  wire block4_out_xor;
  wire block5_q;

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
    .x(block1_out[0]),
    .z(block2_z)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_z}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in(block3_out[3:0]),
    .out_and(block4_out_and),
    .out_or(block4_out_or),
    .out_xor(block4_out_xor)
  );

  ref_block5 u5 (
    .a(block4_out_or),
    .b(block4_out_xor),
    .c(block4_out_and),
    .d(block5_d),
    .q(block5_q)
  );

  ref_block6 u6 (
    .in(block5_q),
    .state({block6_state_hi, block4_out_xor}),
    .next_state(block6_next_state),
    .out(block6_out)
  );

endmodule
