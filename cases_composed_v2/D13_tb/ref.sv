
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
      q <= q[$bits(q)-1:1] ^ {q[$bits(q)-2:0], 1'b0} ;
    end
  end

endmodule



module ref_block2 (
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
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block5 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block6 (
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



module ref_block7 (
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



module ref_block8 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block9 (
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
        else if (!(bump_left)) next = WR;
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



module ref_block11 (
  input clk,
  input load,
  input [1:0] ena,
  input [99:0] data,
  output reg [99:0] q
);

  always @(posedge clk) begin
    if (load)
      q <= data;
    else if (ena == 2'h1)
      q <= {q[0], q[99:1]};
    else if (ena == 2'h2)
      q <= {q[98:0], q[99]};
  end

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_load,
  input [511:0] block1_data,
  input block3_bump_right,
  input block3_ground,
  input [253:0] block4_in_hi,
  input block9_x1,
  input block10_bump_left,
  input block11_load,
  input block11_ena_hi,
  input [98:0] block11_data_hi,
  output block10_walk_left,
  output block10_digging,
  output [99:0] block11_q
);

  wire [511:0] block1_q;
  wire block2_out;
  wire block3_walk_left;
  wire block3_walk_right;
  wire block3_aaah;
  wire [7:0] block4_out;
  wire block5_z;
  wire [7:0] block6_q;
  wire block7_out;
  wire block8_q;
  wire block9_f;
  wire block10_walk_right;
  wire block10_aaah;

  ref_block1 u1 (
    .clk(clk),
    .load(block1_load),
    .data(block1_data),
    .q(block1_q)
  );

  ref_block2 u2 (
    .clk(clk),
    .reset(reset),
    .in(block1_q[0]),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .bump_left(block2_out),
    .bump_right(block3_bump_right),
    .ground(block3_ground),
    .walk_left(block3_walk_left),
    .walk_right(block3_walk_right),
    .aaah(block3_aaah)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_walk_left}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .x(block3_aaah),
    .y(block3_walk_right),
    .z(block5_z)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .d(block4_out),
    .q(block6_q)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .in(block5_z),
    .out(block7_out)
  );

  ref_block8 u8 (
    .a(block7_out),
    .b(block6_q[0]),
    .c(block7_out),
    .d(block7_out),
    .q(block8_q)
  );

  ref_block9 u9 (
    .x3(block8_q),
    .x2(block3_aaah),
    .x1(block9_x1),
    .f(block9_f)
  );

  ref_block10 u10 (
    .clk(clk),
    .areset(reset),
    .bump_left(block10_bump_left),
    .bump_right(block9_f),
    .ground(block3_aaah),
    .dig(block4_out[0]),
    .walk_left(block10_walk_left),
    .walk_right(block10_walk_right),
    .aaah(block10_aaah),
    .digging(block10_digging)
  );

  ref_block11 u11 (
    .clk(clk),
    .load(block11_load),
    .ena({block11_ena_hi, block10_walk_right}),
    .data({block11_data_hi, block10_aaah}),
    .q(block11_q)
  );

endmodule
