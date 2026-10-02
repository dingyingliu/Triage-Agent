
module ref_block1 (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  reg c;
  always @(posedge clk)
    c <= a&b | a&c | b&c;

  assign q = a^b^c;
  assign state = c;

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



module ref_block6 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  assign out_or_bitwise = a | b;
  assign out_or_logical = a || b;
  assign out_not = {~b,~a};

endmodule



module ref_block7 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block8 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  assign out_assign = a ^ b;
  always @(*) out_always_comb = a ^ b;
  always @(posedge clk) out_always_ff <= a ~^ b;

endmodule



module ref_block9 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  always @(posedge clk)
    if (reset)
      q <= 0;
    else
      q <= d;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input [6:0] block3_in_hi,
  input [2:0] block4_x_hi,
  input [2:0] block5_in_hi,
  input block6_a_hi,
  input [1:0] block6_b_hi,
  input block7_in_hi,
  input [6:0] block9_d_hi,
  output block6_out_or_logical,
  output block7_out_and,
  output block8_out_assign,
  output block8_out_always_comb,
  output block8_out_always_ff,
  output [7:0] block9_q
);

  wire block1_q;
  wire block1_state;
  wire block2_z;
  wire block3_done;
  wire block4_f;
  wire [1:0] block5_pos;
  wire [2:0] block6_out_or_bitwise;
  wire [5:0] block6_out_not;
  wire block7_out_or;
  wire block7_out_xor;

  ref_block1 u1 (
    .clk(clk),
    .a(block1_a),
    .b(block1_b),
    .q(block1_q),
    .state(block1_state)
  );

  ref_block2 u2 (
    .clk(clk),
    .x(block1_state),
    .z(block2_z)
  );

  ref_block3 u3 (
    .clk(clk),
    .reset(reset),
    .in({block3_in_hi, block2_z}),
    .done(block3_done)
  );

  ref_block4 u4 (
    .x({block4_x_hi, block1_q}),
    .f(block4_f)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block3_done}),
    .pos(block5_pos)
  );

  ref_block6 u6 (
    .a({block6_a_hi, block5_pos}),
    .b({block6_b_hi, block4_f}),
    .out_or_bitwise(block6_out_or_bitwise),
    .out_or_logical(block6_out_or_logical),
    .out_not(block6_out_not)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_out_or_bitwise}),
    .out_and(block7_out_and),
    .out_or(block7_out_or),
    .out_xor(block7_out_xor)
  );

  ref_block8 u8 (
    .clk(clk),
    .a(block6_out_not[0]),
    .b(block7_out_or),
    .out_assign(block8_out_assign),
    .out_always_comb(block8_out_always_comb),
    .out_always_ff(block8_out_always_ff)
  );

  ref_block9 u9 (
    .clk(clk),
    .reset(reset),
    .d({block9_d_hi, block7_out_xor}),
    .q(block9_q)
  );

endmodule
