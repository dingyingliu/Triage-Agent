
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



module ref_block3 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block4 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block5 (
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



module ref_block7 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block8 (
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


module RefModule (
  input clk,
  input reset,
  input block1_in,
  input [14:0] block2_a_hi,
  input [15:0] block2_b,
  input [14:0] block2_c_hi,
  input [15:0] block2_d,
  input [14:0] block2_e_hi,
  input [14:0] block2_f_hi,
  input [15:0] block2_g,
  input [14:0] block2_h_hi,
  input [14:0] block2_i_hi,
  input [3:0] block2_sel,
  input [83:0] block3_in_hi,
  input block6_ground,
  output block6_walk_left,
  output block6_walk_right,
  output block8_out
);

  wire block1_out;
  wire [15:0] block2_out;
  wire [99:0] block3_out;
  wire [31:0] block4_out;
  wire block5_q;
  wire block5_state;
  wire block6_aaah;
  wire block6_digging;
  wire block7_z;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a({block2_a_hi, block1_out}),
    .b(block2_b),
    .c({block2_c_hi, block1_out}),
    .d(block2_d),
    .e({block2_e_hi, block1_out}),
    .f({block2_f_hi, block1_out}),
    .g(block2_g),
    .h({block2_h_hi, block1_out}),
    .i({block2_i_hi, block1_out}),
    .sel(block2_sel),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in(block3_out[31:0]),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .a(block4_out[0]),
    .b(block3_out[0]),
    .q(block5_q),
    .state(block5_state)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_q),
    .bump_right(block5_state),
    .ground(block6_ground),
    .dig(block4_out[0]),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right),
    .aaah(block6_aaah),
    .digging(block6_digging)
  );

  ref_block7 u7 (
    .x(block6_aaah),
    .y(block6_digging),
    .z(block7_z)
  );

  ref_block8 u8 (
    .clk(clk),
    .reset(reset),
    .in(block7_z),
    .out(block8_out)
  );

endmodule
