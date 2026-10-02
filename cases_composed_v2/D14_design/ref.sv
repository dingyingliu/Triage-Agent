
module ref_block1 (
  input clk,
  input areset,
  input predict_valid,
  input predict_taken,
  output logic [31:0] predict_history,

  input train_mispredicted,
  input train_taken,
  input [31:0] train_history
);

  always@(posedge clk, posedge areset)
    if (areset) begin
      predict_history = 0;
        end  else begin
      if (train_mispredicted)
        predict_history <= {train_history, train_taken};
      else if (predict_valid)
        predict_history <= {predict_history, predict_taken};
    end

endmodule



module ref_block2 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block3 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  always @(posedge clk)
    if (reset)
      q <= 0;
    else
      q <= d;

endmodule



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

endmodule



module ref_block7 (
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



module ref_block8 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block9 (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire w1, w2;
  assign w1 = a&b;
  assign w2 = c&d;
  assign out = w1|w2;
  assign out_n = ~out;

endmodule



module ref_block10 (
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



module ref_block11 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block12 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_predict_valid,
  input block1_predict_taken,
  input block1_train_mispredicted,
  input block1_train_taken,
  input [31:0] block1_train_history,
  input block2_c,
  input [6:0] block3_d_hi,
  input [503:0] block5_data_hi,
  input block7_bump_right,
  input [2:0] block8_in_hi,
  input block9_d,
  input [2:0] block10_x_hi,
  input [6:0] block11_a_hi,
  input [7:0] block11_b,
  input block12_k,
  output block8_out_xor,
  output block9_out,
  output [7:0] block11_s,
  output block11_overflow,
  output block12_Q
);

  wire [31:0] block1_predict_history;
  wire block2_out;
  wire [7:0] block3_q;
  wire [15:0] block4_q;
  wire [511:0] block5_q;
  wire block6_out_assign;
  wire block6_out_alwaysblock;
  wire block7_walk_left;
  wire block7_walk_right;
  wire block7_aaah;
  wire block8_out_and;
  wire block8_out_or;
  wire block9_out_n;
  wire block10_f;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block1_predict_valid),
    .predict_taken(block1_predict_taken),
    .train_mispredicted(block1_train_mispredicted),
    .train_taken(block1_train_taken),
    .train_history(block1_train_history),
    .predict_history(block1_predict_history)
  );

  ref_block2 u2 (
    .a(block1_predict_history[0]),
    .b(block1_predict_history[0]),
    .c(block2_c),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .reset(reset),
    .d({block3_d_hi, block2_out}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .a(block3_q[2:0]),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .load(block4_q[0]),
    .data({block5_data_hi, block3_q}),
    .q(block5_q)
  );

  ref_block6 u6 (
    .a(block5_q[0]),
    .b(block1_predict_history[0]),
    .out_assign(block6_out_assign),
    .out_alwaysblock(block6_out_alwaysblock)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .bump_left(block6_out_assign),
    .bump_right(block7_bump_right),
    .ground(block6_out_alwaysblock),
    .walk_left(block7_walk_left),
    .walk_right(block7_walk_right),
    .aaah(block7_aaah)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_aaah}),
    .out_and(block8_out_and),
    .out_or(block8_out_or),
    .out_xor(block8_out_xor)
  );

  ref_block9 u9 (
    .a(block8_out_and),
    .b(block7_walk_right),
    .c(block8_out_or),
    .d(block9_d),
    .out(block9_out),
    .out_n(block9_out_n)
  );

  ref_block10 u10 (
    .x({block10_x_hi, block7_walk_left}),
    .f(block10_f)
  );

  ref_block11 u11 (
    .a({block11_a_hi, block10_f}),
    .b(block11_b),
    .s(block11_s),
    .overflow(block11_overflow)
  );

  ref_block12 u12 (
    .clk(clk),
    .j(block9_out_n),
    .k(block12_k),
    .Q(block12_Q)
  );

endmodule
