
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
  input reset,
  output reg [3:0] q
);

  always @(posedge clk)
    if (reset)
      q <= 0;
    else
      q <= q+1;

endmodule



module ref_block3 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block4 (
  input x3,
  input x2,
  input x1,
  output f
);

  assign f = ( ~x3 & x2 & ~x1 ) |
        ( ~x3 & x2 & x1 ) |
        ( x3 & ~x2 & x1 ) |
        ( x3 & x2 & x1 ) ;

endmodule



module ref_block5 (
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



module ref_block6 (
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
  input block3_d,
  input block4_x3,
  input block4_x1,
  input [2:0] block5_x_hi,
  input block6_bump_left,
  input block6_bump_right,
  output block6_walk_left,
  output block6_walk_right,
  output block6_aaah
);

  wire [3:0] block1_out;
  wire [3:0] block2_q;
  wire block3_out;
  wire block4_f;
  wire block5_f;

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
    .reset(reset),
    .q(block2_q)
  );

  ref_block3 u3 (
    .a(block1_out[0]),
    .b(block2_q[0]),
    .c(block2_q[0]),
    .d(block3_d),
    .out(block3_out)
  );

  ref_block4 u4 (
    .x3(block4_x3),
    .x2(block3_out),
    .x1(block4_x1),
    .f(block4_f)
  );

  ref_block5 u5 (
    .x({block5_x_hi, block4_f}),
    .f(block5_f)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block6_bump_left),
    .bump_right(block6_bump_right),
    .ground(block5_f),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right),
    .aaah(block6_aaah)
  );

endmodule
