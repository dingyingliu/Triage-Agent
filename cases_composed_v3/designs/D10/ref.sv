
module ref_block1 (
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



module ref_block2 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule



module ref_block3 (
  input p1a,
  input p1b,
  input p1c,
  input p1d,
  input p1e,
  input p1f,
  output p1y,
  input p2a,
  input p2b,
  input p2c,
  input p2d,
  output p2y
);

  assign p1y = &{p1a, p1b, p1c} | &{p1d, p1e, p1f};
  assign p2y = &{p2a, p2b} | &{p2c, p2d};

endmodule



module ref_block4 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block5 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  always @(posedge clk) begin
    if (load)
      q <= data;
    else begin
      q <=
      ~((q[$bits(q)-1:1] & q[$bits(q)-1:0] & {q[$bits(q)-2:0], 1'b0}) |
      (~q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) |
      (q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) )
      ;
    end
  end

endmodule



module ref_block6 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block7 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block8 (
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
  input block1_in,
  input block2_a,
  input block3_p1c,
  input block3_p2a,
  input block3_p2b,
  input block3_p2d,
  input [510:0] block5_data_hi,
  input block7_c,
  input block8_state_hi,
  output [1:0] block8_next_state,
  output block8_out
);

  wire block1_out;
  wire block2_q;
  wire block3_p1y;
  wire block3_p2y;
  wire block4_Q;
  wire [511:0] block5_q;
  wire [1:0] block6_out;
  wire block7_out;

  ref_block1 u1 (
    .clk(clk),
    .reset(reset),
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a(block2_a),
    .b(block1_out),
    .c(block1_out),
    .d(block1_out),
    .q(block2_q)
  );

  ref_block3 u3 (
    .p1a(block2_q),
    .p1b(block2_q),
    .p1c(block3_p1c),
    .p1d(block2_q),
    .p1e(block1_out),
    .p1f(block2_q),
    .p2a(block3_p2a),
    .p2b(block3_p2b),
    .p2c(block2_q),
    .p2d(block3_p2d),
    .p1y(block3_p1y),
    .p2y(block3_p2y)
  );

  ref_block4 u4 (
    .clk(clk),
    .j(block3_p2y),
    .k(block3_p1y),
    .Q(block4_Q)
  );

  ref_block5 u5 (
    .clk(clk),
    .load(block4_Q),
    .data({block5_data_hi, block1_out}),
    .q(block5_q)
  );

  ref_block6 u6 (
    .in(block5_q[2:0]),
    .out(block6_out)
  );

  ref_block7 u7 (
    .a(block6_out[0]),
    .b(block2_q),
    .c(block7_c),
    .out(block7_out)
  );

  ref_block8 u8 (
    .in(block7_out),
    .state({block8_state_hi, block1_out}),
    .next_state(block8_next_state),
    .out(block8_out)
  );

endmodule
