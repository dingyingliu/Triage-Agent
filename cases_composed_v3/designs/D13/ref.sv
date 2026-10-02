
module ref_block1 (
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



module ref_block2 (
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



module ref_block3 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  output walk_left,
  output walk_right,
  output aaah
);

  parameter WL=0, WR=1, FALLL=2, FALLR=3;
  reg [1:0] state;
  reg [1:0] next;

  always_comb begin
    case (state)
      WL: next = ground ? (bump_left ? WR : WL) : FALLL;
      WR: next = ground ? (bump_right ? WL: WR) : FALLR;
      FALLL: next = ground ? WL : FALLL;
      FALLR: next = ground ? WR : FALLR;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= WL;
      else state <= next;
  end

  assign walk_left = (state==WL);
  assign walk_right = (state==WR);
  assign aaah = (state == FALLL) || (state == FALLR);

endmodule



module ref_block4 (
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



module ref_block7 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block8 (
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



module ref_block9 (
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



module ref_block10 (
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



module ref_block11 (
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

  parameter WL=0, WR=1, FALLL=2, FALLR=3, DIGL=4, DIGR=5;
  reg [2:0] state;
  reg [2:0] next;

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
      FALLL: next = ground ? WL : FALLL;
      FALLR: next = ground ? WR : FALLR;
      DIGL: next = ground ? DIGL : FALLL;
      DIGR: next = ground ? DIGR : FALLR;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= WL;
      else state <= next;
  end

  assign walk_left = (state==WL);
  assign walk_right = (state==WR);
  assign aaah = (state == FALLL) || (state == FALLR);
  assign digging = (state == DIGL) || (state == DIGR);

endmodule


module RefModule (
  input clk,
  input reset,
  input [2:0] block1_a,
  input block3_bump_right,
  input [510:0] block4_data_hi,
  input [6:0] block5_in_hi,
  input [2:0] block6_x_hi,
  input [98:0] block7_in_hi,
  input block10_b,
  input block11_bump_left,
  output [7:0] block8_q,
  output block10_state,
  output block11_walk_left,
  output block11_walk_right,
  output block11_aaah,
  output block11_digging
);

  wire [15:0] block1_q;
  wire [1:0] block2_pos;
  wire block3_walk_left;
  wire block3_walk_right;
  wire block3_aaah;
  wire [511:0] block4_q;
  wire block5_done;
  wire block6_f;
  wire [99:0] block7_out_both;
  wire [99:0] block7_out_any;
  wire [99:0] block7_out_different;
  wire block9_z;
  wire block10_q;

  ref_block1 u1 (
    .a(block1_a),
    .q(block1_q)
  );

  ref_block2 u2 (
    .in(block1_q[3:0]),
    .pos(block2_pos)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .bump_left(block2_pos[0]),
    .bump_right(block3_bump_right),
    .ground(block2_pos[0]),
    .walk_left(block3_walk_left),
    .walk_right(block3_walk_right),
    .aaah(block3_aaah)
  );

  ref_block4 u4 (
    .clk(clk),
    .load(block3_walk_right),
    .data({block4_data_hi, block3_walk_left}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .in({block5_in_hi, block3_aaah}),
    .done(block5_done)
  );

  ref_block6 u6 (
    .x({block6_x_hi, block5_done}),
    .f(block6_f)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_f}),
    .out_both(block7_out_both),
    .out_any(block7_out_any),
    .out_different(block7_out_different)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .d(block7_out_both[7:0]),
    .q(block8_q)
  );

  ref_block9 u9 (
    .clk(clk),
    .x(block4_q[0]),
    .z(block9_z)
  );

  ref_block10 u10 (
    .clk(clk),
    .a(block9_z),
    .b(block10_b),
    .q(block10_q),
    .state(block10_state)
  );

  ref_block11 u11 (
    .clk(clk),
    .areset(reset),
    .bump_left(block11_bump_left),
    .bump_right(block7_out_any[0]),
    .ground(block7_out_different[0]),
    .dig(block10_q),
    .walk_left(block11_walk_left),
    .walk_right(block11_walk_right),
    .aaah(block11_aaah),
    .digging(block11_digging)
  );

endmodule
