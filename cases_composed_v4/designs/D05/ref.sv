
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
  input [7:0] code,
  output reg [3:0] out,
  output reg valid
);

  // uhh.. make a case statement: maps scancode to 0-9, but accidentally
  // infer a latch? and have one of the entries be wrong? (duplicate
  // case, using different base!)

  always @(*) begin
    out = 0;
    valid = 1;
    case (code)
      8'h45: out = 0;
      8'h16: out = 1;
      8'h1e: out = 2;
      8'h26: out = 3;
      8'h25: out = 4;
      8'h2e: out = 5;
      8'h36: out = 6;
      8'h3d: out = 7;
      8'h3e: out = 8;
      8'h46: out = 9;
      default: valid = 0;
    endcase
  end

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
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block8 (
  input a,
  input b,
  input c,
  input d,
  output reg out
);

  always @(*) begin
    case({a,b,c,d})
      4'h0: out = 0;
      4'h1: out = 1;
      4'h3: out = 0;
      4'h2: out = 1;
      4'h4: out = 1;
      4'h5: out = 0;
      4'h7: out = 1;
      4'h6: out = 0;
      4'hc: out = 0;
      4'hd: out = 1;
      4'hf: out = 0;
      4'he: out = 1;
      4'h8: out = 1;
      4'h9: out = 0;
      4'hb: out = 1;
      4'ha: out = 0;
    endcase
  end

endmodule



module ref_block9 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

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
  input block1_in,
  input [3:0] block3_code_hi,
  input [98:0] block4_in_hi,
  input [2:0] block5_x_hi,
  input [3:0] block6_in_hi,
  input [7:0] block7_a,
  input [6:0] block7_b_hi,
  input block8_a,
  input block8_c,
  input block8_d,
  input block9_j,
  input block10_bump_right,
  output block9_Q,
  output block10_walk_left,
  output block10_walk_right,
  output block10_aaah,
  output block10_digging
);

  wire block1_out;
  wire [3:0] block2_q;
  wire [3:0] block3_out;
  wire block3_valid;
  wire block4_out_xor;
  wire block5_f;
  wire block6_done;
  wire [7:0] block7_s;
  wire block7_overflow;
  wire block8_out;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .reset(reset),
    .q(block2_q)
  );

  ref_block3 u3 (
    .code({block3_code_hi, block2_q}),
    .out(block3_out),
    .valid(block3_valid)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_valid}),
    .out_and(),
    .out_or(),
    .out_xor(block4_out_xor)
  );

  ref_block5 u5 (
    .x({block5_x_hi, block4_out_xor}),
    .f(block5_f)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .in({block6_in_hi, block3_out}),
    .done(block6_done)
  );

  ref_block7 u7 (
    .a(block7_a),
    .b({block7_b_hi, block6_done}),
    .s(block7_s),
    .overflow(block7_overflow)
  );

  ref_block8 u8 (
    .a(block8_a),
    .b(block7_overflow),
    .c(block8_c),
    .d(block8_d),
    .out(block8_out)
  );

  ref_block9 u9 (
    .clk(clk),
    .j(block9_j),
    .k(block8_out),
    .Q(block9_Q)
  );

  ref_block10 u10 (
    .clk(clk),
    .areset(reset),
    .bump_left(block7_s[0]),
    .bump_right(block10_bump_right),
    .ground(block5_f),
    .dig(block1_out),
    .walk_left(block10_walk_left),
    .walk_right(block10_walk_right),
    .aaah(block10_aaah),
    .digging(block10_digging)
  );

endmodule
