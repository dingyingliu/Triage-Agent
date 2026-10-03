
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
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block3 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block4 (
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



module ref_block5 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block6 (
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



module ref_block7 (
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



module ref_block8 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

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
  input [3:0] block2_in_hi,
  input [91:0] block3_in_hi,
  input block4_in,
  input block4_state_hi,
  input [5:0] block5_a_hi,
  input [7:0] block5_b,
  input block7_ground,
  input [98:0] block8_in_hi,
  output block5_overflow,
  output block7_walk_left,
  output block7_aaah,
  output block7_digging,
  output [99:0] block8_out
);

  wire [3:0] block1_out;
  wire [7:0] block2_out;
  wire block3_out_xor;
  wire [1:0] block4_next_state;
  wire block4_out;
  wire [7:0] block5_s;
  wire block6_out_assign;
  wire block6_out_always_comb;
  wire block6_out_always_ff;
  wire block7_walk_right;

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
    .in({block2_in_hi, block1_out}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out}),
    .out_and(),
    .out_or(),
    .out_xor(block3_out_xor)
  );

  ref_block4 u4 (
    .in(block4_in),
    .state({block4_state_hi, block3_out_xor}),
    .next_state(block4_next_state),
    .out(block4_out)
  );

  ref_block5 u5 (
    .a({block5_a_hi, block4_next_state}),
    .b(block5_b),
    .s(block5_s),
    .overflow(block5_overflow)
  );

  ref_block6 u6 (
    .clk(clk),
    .a(block4_out),
    .b(block5_s[0]),
    .out_assign(block6_out_assign),
    .out_always_comb(block6_out_always_comb),
    .out_always_ff(block6_out_always_ff)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .bump_left(block6_out_always_ff),
    .bump_right(block6_out_always_comb),
    .ground(block7_ground),
    .dig(block6_out_assign),
    .walk_left(block7_walk_left),
    .walk_right(block7_walk_right),
    .aaah(block7_aaah),
    .digging(block7_digging)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_walk_right}),
    .out(block8_out)
  );

endmodule
