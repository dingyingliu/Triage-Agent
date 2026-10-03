
module ref_block1 (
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



module ref_block2 (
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



module ref_block3 (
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



module ref_block4 (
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



module ref_block5 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block6 (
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



module ref_block7 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block8 (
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
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block11 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule


module RefModule (
  input clk,
  input reset,
  input [3:0] block1_x,
  input block2_x3,
  input block2_x2,
  input block3_a,
  input [98:0] block5_in_hi,
  input block6_predict_valid,
  input block6_train_mispredicted,
  input [30:0] block6_train_history_hi,
  input block7_c,
  input block8_bump_left,
  input block8_dig,
  input [6:0] block10_in_hi,
  input [246:0] block11_in_hi,
  output block8_walk_right,
  output block8_aaah,
  output block9_z,
  output [7:0] block11_out
);

  wire block1_f;
  wire block2_f;
  wire block3_out_assign;
  wire block3_out_always_comb;
  wire block3_out_always_ff;
  wire block4_out;
  wire [99:0] block5_out;
  wire [31:0] block6_predict_history;
  wire block7_out;
  wire block8_walk_left;
  wire block8_digging;
  wire [7:0] block10_out;

  ref_block1 u1 (
    .x(block1_x),
    .f(block1_f)
  );

  ref_block2 u2 (
    .x3(block2_x3),
    .x2(block2_x2),
    .x1(block1_f),
    .f(block2_f)
  );

  ref_block3 u3 (
    .clk(clk),
    .a(block3_a),
    .b(block2_f),
    .out_assign(block3_out_assign),
    .out_always_comb(block3_out_always_comb),
    .out_always_ff(block3_out_always_ff)
  );

  ref_block4 u4 (
    .clk(clk),
    .areset(reset),
    .in(block3_out_assign),
    .out(block4_out)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block3_out_always_ff}),
    .out(block5_out)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block6_predict_valid),
    .predict_taken(block5_out[0]),
    .train_mispredicted(block6_train_mispredicted),
    .train_taken(block4_out),
    .train_history({block6_train_history_hi, block3_out_always_comb}),
    .predict_history(block6_predict_history)
  );

  ref_block7 u7 (
    .a(block6_predict_history[0]),
    .b(block1_f),
    .c(block7_c),
    .d(block4_out),
    .out(block7_out)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .bump_left(block8_bump_left),
    .bump_right(block7_out),
    .ground(block7_out),
    .dig(block8_dig),
    .walk_left(block8_walk_left),
    .walk_right(block8_walk_right),
    .aaah(block8_aaah),
    .digging(block8_digging)
  );

  ref_block9 u9 (
    .clk(clk),
    .x(block8_walk_left),
    .z(block9_z)
  );

  ref_block10 u10 (
    .in({block10_in_hi, block8_digging}),
    .out(block10_out)
  );

  ref_block11 u11 (
    .in({block11_in_hi, block10_out}),
    .out(block11_out)
  );

endmodule
