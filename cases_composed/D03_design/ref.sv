
module ref_block1 (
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



module ref_block4 (
  input [99:0] in,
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



module ref_block7 (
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



module ref_block8 (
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


module RefModule (
  input clk,
  input reset,
  input block1_in,
  input [6:0] block3_d_hi,
  input [91:0] block4_in_hi,
  input block5_a,
  input block6_ground,
  input [6:0] block7_in_hi,
  input [510:0] block8_data_hi,
  output block6_aaah,
  output block7_done,
  output [511:0] block8_q
);

  wire block1_out;
  wire block2_z;
  wire [7:0] block3_q;
  wire block4_out_xor;
  wire block5_q;
  wire block6_walk_left;
  wire block6_walk_right;
  wire block6_digging;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .x(block1_out),
    .z(block2_z)
  );

  ref_block3 u3 (
    .clk(clk),
    .reset(reset),
    .d({block3_d_hi, block2_z}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_q}),
    .out_and(),
    .out_or(),
    .out_xor(block4_out_xor)
  );

  ref_block5 u5 (
    .a(block5_a),
    .b(block4_out_xor),
    .c(block4_out_xor),
    .d(block3_q[0]),
    .q(block5_q)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_q),
    .bump_right(block2_z),
    .ground(block6_ground),
    .dig(block2_z),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right),
    .aaah(block6_aaah),
    .digging(block6_digging)
  );

  ref_block7 u7 (
    .clk(clk),
    .reset(reset),
    .in({block7_in_hi, block6_digging}),
    .done(block7_done)
  );

  ref_block8 u8 (
    .clk(clk),
    .load(block6_walk_right),
    .data({block8_data_hi, block6_walk_left}),
    .q(block8_q)
  );

endmodule
