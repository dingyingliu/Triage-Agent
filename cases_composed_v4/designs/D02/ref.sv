
module ref_block1 (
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



module ref_block2 (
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



module ref_block3 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block7 (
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


module RefModule (
  input clk,
  input reset,
  input [15:0] block1_a,
  input [15:0] block1_b,
  input [15:0] block1_c,
  input [15:0] block1_d,
  input [15:0] block1_e,
  input [15:0] block1_f,
  input [15:0] block1_g,
  input [15:0] block1_h,
  input [15:0] block1_i,
  input [3:0] block1_sel,
  input block2_ground,
  input block3_x,
  input [30:0] block4_train_history_hi,
  input block5_c,
  input [253:0] block6_in_hi,
  input block7_a,
  output block5_out_n,
  output block7_q,
  output block7_state
);

  wire [15:0] block1_out;
  wire block2_walk_left;
  wire block2_walk_right;
  wire block2_aaah;
  wire block3_z;
  wire [31:0] block4_predict_history;
  wire block5_out;
  wire [7:0] block6_out;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .e(block1_e),
    .f(block1_f),
    .g(block1_g),
    .h(block1_h),
    .i(block1_i),
    .sel(block1_sel),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .areset(reset),
    .bump_left(block1_out[0]),
    .bump_right(block1_out[0]),
    .ground(block2_ground),
    .walk_left(block2_walk_left),
    .walk_right(block2_walk_right),
    .aaah(block2_aaah)
  );

  ref_block3 u3 (
    .x(block3_x),
    .y(block2_aaah),
    .z(block3_z)
  );

  ref_block4 u4 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block2_walk_right),
    .predict_taken(block2_walk_left),
    .train_mispredicted(block3_z),
    .train_taken(block2_walk_right),
    .train_history({block4_train_history_hi, block2_walk_left}),
    .predict_history(block4_predict_history)
  );

  ref_block5 u5 (
    .a(block4_predict_history[0]),
    .b(block2_walk_left),
    .c(block5_c),
    .d(block1_out[0]),
    .out(block5_out),
    .out_n(block5_out_n)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_out}),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .a(block7_a),
    .b(block6_out[0]),
    .q(block7_q),
    .state(block7_state)
  );

endmodule
