
module ref_block1 (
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



module ref_block2 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block3 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output reg [7:0] min
);

  always_comb begin
    min = a;
    if (min > b) min = b;
    if (min > c) min = c;
    if (min > d) min = d;
  end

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
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  assign fan = (mode ? too_cold : too_hot) | fan_on;
  assign heater = (mode & too_cold);
  assign aircon = (~mode & too_hot);

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_bump_left,
  input block1_bump_right,
  input block1_ground,
  input block1_dig,
  input [1023:0] block2_in,
  input [6:0] block2_sel_hi,
  input [6:0] block3_a_hi,
  input [6:0] block3_b_hi,
  input [7:0] block3_c,
  input [7:0] block3_d,
  input block4_train_taken,
  input [27:0] block4_train_history_hi,
  input block5_a,
  input block6_too_cold,
  input block6_fan_on,
  output block6_heater,
  output block6_aircon,
  output block6_fan
);

  wire block1_walk_left;
  wire block1_walk_right;
  wire block1_aaah;
  wire block1_digging;
  wire [3:0] block2_out;
  wire [7:0] block3_min;
  wire [31:0] block4_predict_history;
  wire block5_out;
  wire block5_out_n;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .bump_left(block1_bump_left),
    .bump_right(block1_bump_right),
    .ground(block1_ground),
    .dig(block1_dig),
    .walk_left(block1_walk_left),
    .walk_right(block1_walk_right),
    .aaah(block1_aaah),
    .digging(block1_digging)
  );

  ref_block2 u2 (
    .in(block2_in),
    .sel({block2_sel_hi, block1_walk_right}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a({block3_a_hi, block1_aaah}),
    .b({block3_b_hi, block1_walk_left}),
    .c(block3_c),
    .d(block3_d),
    .min(block3_min)
  );

  ref_block4 u4 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block2_out[0]),
    .predict_taken(block1_digging),
    .train_mispredicted(block3_min[0]),
    .train_taken(block4_train_taken),
    .train_history({block4_train_history_hi, block2_out}),
    .predict_history(block4_predict_history)
  );

  ref_block5 u5 (
    .a(block1_dig),
    .b(block4_predict_history[0]),
    .c(block1_digging),
    .d(block1_digging),
    .out(block5_out),
    .out_n(block5_out_n)
  );

  ref_block6 u6 (
    .mode(block5_out_n),
    .too_cold(block6_too_cold),
    .too_hot(block5_out),
    .fan_on(block6_fan_on),
    .heater(block6_heater),
    .aircon(block6_aircon),
    .fan(block6_fan)
  );

endmodule
