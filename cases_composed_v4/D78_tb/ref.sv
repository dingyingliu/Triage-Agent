module ref_block1 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = b ^ a ^ c ^ d;
endmodule

module ref_block2 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in2 ^ in1 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block3 (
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
        assign out_any[g] = in[g] | up_shift[g-1];
      end
      assign out_different[g] = in[g] ^ up_shift[g];
    end
  endgenerate

endmodule

module ref_block4 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] nxt = reset ? 8'h34 : d;

  always @(negedge clk) begin
    q <= nxt;
  end

endmodule

module ref_block5 (
  input [7:0] in,
  output [7:0] out
);

  genvar idx;
  generate
    for (idx = 0; idx < 8; idx = idx + 1) begin : rev_gen
      assign out[7-idx] = in[idx];
    end
  endgenerate

endmodule

module ref_block6 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block1_c,
  input block1_d,
  input block2_in2,
  input [98:0] block3_in_hi,
  output [99:0] block3_out_both,
  output [7:0] block4_q,
  output [1:0] block6_pos
);

  wire block1_out;
  wire block2_out;
  wire [99:0] block3_out_any;
  wire [99:0] block3_out_different;
  wire [7:0] block5_out;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .out(block1_out)
  );

  ref_block2 u2 (
    .in1(block1_out),
    .in2(block2_in2),
    .in3(block1_out),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out}),
    .out_both(block3_out_both),
    .out_any(block3_out_any),
    .out_different(block3_out_different)
  );

  ref_block4 u4 (
    .clk(clk),
    .reset(reset),
    .d(block3_out_any[7:0]),
    .q(block4_q)
  );

  ref_block5 u5 (
    .in(block3_out_different[7:0]),
    .out(block5_out)
  );

  ref_block6 u6 (
    .in(block5_out[3:0]),
    .pos(block6_pos)
  );

endmodule
