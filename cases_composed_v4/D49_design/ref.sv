
module ref_block1 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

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
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block4 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block5 (
  input a,
  input b,
  output out_and,
  output out_or,
  output out_xor,
  output out_nand,
  output out_nor,
  output out_xnor,
  output out_anotb
);

  assign out_and = a&b;
  assign out_or = a|b;
  assign out_xor = a^b;
  assign out_nand = ~(a&b);
  assign out_nor = ~(a|b);
  assign out_xnor = a^~b;
  assign out_anotb = a & ~b;

endmodule



module ref_block6 (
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
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block10 (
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



module ref_block11 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block12 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule


module RefModule (
  input clk,
  input reset,
  input [2:0] block1_in,
  input [13:0] block2_a_hi,
  input [13:0] block2_b_hi,
  input [15:0] block2_c,
  input [15:0] block2_d,
  input [13:0] block2_e_hi,
  input [13:0] block2_f_hi,
  input [15:0] block2_g,
  input [13:0] block2_h_hi,
  input [15:0] block2_i,
  input [3:0] block2_sel,
  input [15:0] block3_in_hi,
  input [6:0] block6_in_hi,
  input block7_ground,
  input block7_dig,
  input [6:0] block9_in_hi,
  input block11_in2,
  input [6:0] block12_in_hi,
  output block5_out_nand,
  output block5_out_xnor,
  output block5_out_anotb,
  output block7_walk_left,
  output [7:0] block12_out
);

  wire [1:0] block1_out;
  wire [15:0] block2_out;
  wire [31:0] block3_out;
  wire block4_z;
  wire block5_out_and;
  wire block5_out_or;
  wire block5_out_xor;
  wire block5_out_nor;
  wire block6_done;
  wire block7_walk_right;
  wire block7_aaah;
  wire block7_digging;
  wire block8_q;
  wire [31:0] block9_out;
  wire [15:0] block10_q;
  wire block11_out;

  ref_block1 u1 (
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a({block2_a_hi, block1_out}),
    .b({block2_b_hi, block1_out}),
    .c(block2_c),
    .d(block2_d),
    .e({block2_e_hi, block1_out}),
    .f({block2_f_hi, block1_out}),
    .g(block2_g),
    .h({block2_h_hi, block1_out}),
    .i(block2_i),
    .sel(block2_sel),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .x(block3_out[0]),
    .y(block1_out[0]),
    .z(block4_z)
  );

  ref_block5 u5 (
    .a(block4_z),
    .b(block2_out[0]),
    .out_and(block5_out_and),
    .out_or(block5_out_or),
    .out_xor(block5_out_xor),
    .out_nand(block5_out_nand),
    .out_nor(block5_out_nor),
    .out_xnor(block5_out_xnor),
    .out_anotb(block5_out_anotb)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .in({block6_in_hi, block5_out_nor}),
    .done(block6_done)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_out_or),
    .bump_right(block5_out_and),
    .ground(block7_ground),
    .dig(block7_dig),
    .walk_left(block7_walk_left),
    .walk_right(block7_walk_right),
    .aaah(block7_aaah),
    .digging(block7_digging)
  );

  ref_block8 u8 (
    .a(block7_digging),
    .b(block7_aaah),
    .c(block6_done),
    .d(block5_out_xor),
    .q(block8_q)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_q}),
    .out(block9_out)
  );

  ref_block10 u10 (
    .a(block9_out[2:0]),
    .q(block10_q)
  );

  ref_block11 u11 (
    .in1(block10_q[0]),
    .in2(block11_in2),
    .in3(block7_walk_right),
    .out(block11_out)
  );

  ref_block12 u12 (
    .in({block12_in_hi, block11_out}),
    .out(block12_out)
  );

endmodule
