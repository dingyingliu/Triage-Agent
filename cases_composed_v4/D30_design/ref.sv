
module ref_block1 (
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



module ref_block2 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

endmodule



module ref_block3 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block4 (
  input [15:0] a,
  input [15:0] b,
  input [15:0] c,
  input [15:0] d,
  input [15:0] e,
  input [15:0] f,
  input [15:0] g,
  input [15:0] h,
  input [15:0] i,
  input [3:0] sel,
  output logic [15:0] out
);

  always @(*) begin
    out = '1;
    case (sel)
      4'h0: out = a;
      4'h1: out = b;
      4'h2: out = c;
      4'h3: out = d;
      4'h4: out = e;
      4'h5: out = f;
      4'h6: out = g;
      4'h7: out = h;
      4'h8: out = i;
    endcase
  end

endmodule



module ref_block5 (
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



module ref_block6 (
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


module RefModule (
  input clk,
  input reset,
  input block1_load,
  input [511:0] block1_data,
  input [1:0] block2_B,
  input [1023:0] block3_in,
  input [6:0] block3_sel_hi,
  input [11:0] block4_a_hi,
  input [11:0] block4_b_hi,
  input [14:0] block4_d_hi,
  input [15:0] block4_f,
  input [15:0] block4_g,
  input [14:0] block4_i_hi,
  input [3:0] block4_sel,
  input block5_bump_left,
  input block5_ground,
  input [95:0] block7_in_hi,
  output block5_walk_left,
  output block5_walk_right,
  output block5_aaah,
  output block5_digging,
  output [99:0] block7_out_both,
  output [99:0] block7_out_any,
  output [99:0] block7_out_different
);

  wire [511:0] block1_q;
  wire block2_z;
  wire [3:0] block3_out;
  wire [15:0] block4_out;
  wire [3:0] block6_q;

  ref_block1 u1 (
    .clk(clk),
    .load(block1_load),
    .data(block1_data),
    .q(block1_q)
  );

  ref_block2 u2 (
    .A(block1_q[1:0]),
    .B(block2_B),
    .z(block2_z)
  );

  ref_block3 u3 (
    .in(block3_in),
    .sel({block3_sel_hi, block2_z}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .a({block4_a_hi, block3_out}),
    .b({block4_b_hi, block3_out}),
    .c(block1_q[15:0]),
    .d({block4_d_hi, block2_z}),
    .e(block1_q[15:0]),
    .f(block4_f),
    .g(block4_g),
    .h(block1_q[15:0]),
    .i({block4_i_hi, block2_z}),
    .sel(block4_sel),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_bump_left),
    .bump_right(block4_out[0]),
    .ground(block5_ground),
    .dig(block1_q[0]),
    .walk_left(block5_walk_left),
    .walk_right(block5_walk_right),
    .aaah(block5_aaah),
    .digging(block5_digging)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .q(block6_q)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_q}),
    .out_both(block7_out_both),
    .out_any(block7_out_any),
    .out_different(block7_out_different)
  );

endmodule
