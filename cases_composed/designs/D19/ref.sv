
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
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule



module ref_block3 (
  input clk,
  input in,
  input areset,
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

  always @(posedge clk, posedge areset) begin
    if (areset) state <= A;
      else state <= next;
  end

  assign out = (state==D);

endmodule



module ref_block4 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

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
      q <= q[$bits(q)-1:1] ^ {q[$bits(q)-2:0], 1'b0} ;
    end
  end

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



module ref_block7 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block8 (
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



module ref_block9 (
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



module ref_block10 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  input dig,
  output walk_left,
  output walk_right,
  output aaah,
  output digging
);

  parameter WL=0, WR=1, FALLL=2, FALLR=3, DIGL=4, DIGR=5, DEAD=6;
  reg [2:0] state;
  reg [2:0] next;

  reg [4:0] fall_counter;

  always_comb begin
    case (state)
      WL: if (!ground) next = FALLL;
        else if (dig) next = DIGL;
        else if (bump_left) next = WR;
        else next = WL;
      WR:
        if (!ground) next = FALLR;
        else if (dig) next = DIGR;
        else if (bump_right) next = WL;
        else next = WR;
      FALLL: next = ground ? (fall_counter >= 20 ? DEAD : WL) : FALLL;
      FALLR: next = ground ? (fall_counter >= 20 ? DEAD : WR) : FALLR;
      DIGL: next = ground ? DIGL : FALLL;
      DIGR: next = ground ? DIGR : FALLR;
      DEAD: next = DEAD;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= WL;
      else state <= next;
  end

  always @(posedge clk) begin
    if (state == FALLL || state == FALLR) begin
      if (fall_counter < 20)
        fall_counter <= fall_counter + 1'b1;
    end
    else
      fall_counter <= 0;
  end

  assign walk_left = (state==WL);
  assign walk_right = (state==WR);
  assign aaah = (state == FALLL) || (state == FALLR);
  assign digging = (state == DIGL) || (state == DIGR);

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block4_in1,
  input [510:0] block5_data_hi,
  input [6:0] block7_in_hi,
  input block9_p1a,
  input block9_p1b,
  input block9_p1c,
  input block9_p1d,
  input block9_p1e,
  input block9_p2a,
  input block9_p2b,
  input block9_p2c,
  input block10_ground,
  output block10_walk_left,
  output block10_walk_right,
  output block10_aaah,
  output block10_digging
);

  wire block1_q;
  wire block1_state;
  wire block2_q;
  wire block3_out;
  wire block4_out;
  wire [511:0] block5_q;
  wire [1:0] block6_next_state;
  wire block6_out;
  wire [7:0] block7_out;
  wire block8_z;
  wire block9_p1y;
  wire block9_p2y;

  ref_block1 u1 (
    .clk(clk),
    .a(block1_a),
    .b(block1_b),
    .q(block1_q),
    .state(block1_state)
  );

  ref_block2 u2 (
    .a(block1_q),
    .b(block1_state),
    .c(block1_state),
    .d(block1_state),
    .q(block2_q)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .in(block2_q),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in1(block4_in1),
    .in2(block3_out),
    .in3(block3_out),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .load(block4_out),
    .data({block5_data_hi, block3_out}),
    .q(block5_q)
  );

  ref_block6 u6 (
    .in(block5_q[0]),
    .state(block5_q[1:0]),
    .next_state(block6_next_state),
    .out(block6_out)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_out}),
    .out(block7_out)
  );

  ref_block8 u8 (
    .clk(clk),
    .x(block6_next_state[0]),
    .z(block8_z)
  );

  ref_block9 u9 (
    .p1a(block9_p1a),
    .p1b(block9_p1b),
    .p1c(block9_p1c),
    .p1d(block9_p1d),
    .p1e(block9_p1e),
    .p1f(block8_z),
    .p2a(block9_p2a),
    .p2b(block9_p2b),
    .p2c(block9_p2c),
    .p2d(block7_out[0]),
    .p1y(block9_p1y),
    .p2y(block9_p2y)
  );

  ref_block10 u10 (
    .clk(clk),
    .areset(reset),
    .bump_left(block9_p1y),
    .bump_right(block9_p2y),
    .ground(block10_ground),
    .dig(block6_out),
    .walk_left(block10_walk_left),
    .walk_right(block10_walk_right),
    .aaah(block10_aaah),
    .digging(block10_digging)
  );

endmodule
