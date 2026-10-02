
module ref_block1 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block2 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block3 (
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



module ref_block4 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block5 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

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



module ref_block8 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block9 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block10 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block11 (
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


module RefModule (
  input clk,
  input reset,
  input [7:0] block1_in,
  input block3_load,
  input [510:0] block3_data_hi,
  input block4_b,
  input block4_c,
  input block4_e,
  input block6_bump_right,
  input block6_dig,
  input [6:0] block7_d_hi,
  input [1023:0] block8_in,
  input [98:0] block9_in_hi,
  input block10_a,
  input block10_b,
  input block10_c,
  input [6:0] block11_b_hi,
  input [7:0] block11_d,
  output block6_walk_left,
  output [3:0] block8_out,
  output block10_out,
  output [7:0] block11_min
);

  wire [31:0] block1_out;
  wire block2_cout;
  wire block2_sum;
  wire [511:0] block3_q;
  wire [24:0] block4_out;
  wire [7:0] block5_out;
  wire block6_walk_right;
  wire block6_aaah;
  wire block6_digging;
  wire [7:0] block7_q;
  wire [99:0] block9_out_both;
  wire [99:0] block9_out_any;
  wire [99:0] block9_out_different;

  ref_block1 u1 (
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a(block1_out[0]),
    .b(block1_out[0]),
    .cin(block1_out[0]),
    .cout(block2_cout),
    .sum(block2_sum)
  );

  ref_block3 u3 (
    .clk(clk),
    .load(block3_load),
    .data({block3_data_hi, block2_cout}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .a(block2_sum),
    .b(block4_b),
    .c(block4_c),
    .d(block3_q[0]),
    .e(block4_e),
    .out(block4_out)
  );

  ref_block5 u5 (
    .in(block4_out[7:0]),
    .out(block5_out)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_out[0]),
    .bump_right(block6_bump_right),
    .ground(block2_sum),
    .dig(block6_dig),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right),
    .aaah(block6_aaah),
    .digging(block6_digging)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .d({block7_d_hi, block6_walk_right}),
    .q(block7_q)
  );

  ref_block8 u8 (
    .in(block8_in),
    .sel(block7_q),
    .out(block8_out)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block6_aaah}),
    .out_both(block9_out_both),
    .out_any(block9_out_any),
    .out_different(block9_out_different)
  );

  ref_block10 u10 (
    .a(block10_a),
    .b(block10_b),
    .c(block10_c),
    .d(block9_out_both[0]),
    .out(block10_out)
  );

  ref_block11 u11 (
    .a(block9_out_any[7:0]),
    .b({block11_b_hi, block6_digging}),
    .c(block9_out_different[7:0]),
    .d(block11_d),
    .min(block11_min)
  );

endmodule
