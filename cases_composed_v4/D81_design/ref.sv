
module ref_block1 (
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



module ref_block2 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block3 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block4 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block5 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block6 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block7 (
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



module ref_block8 (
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


module RefModule (
  input clk,
  input reset,
  input block1_mode,
  input block1_too_cold,
  input block1_too_hot,
  input block1_fan_on,
  input [30:0] block2_in_hi,
  input [1023:0] block4_in,
  input [6:0] block4_sel_hi,
  input [95:0] block5_in_hi,
  input [98:0] block6_in_hi,
  input block8_predict_valid,
  input block8_train_mispredicted,
  input [30:0] block8_train_history_hi,
  input block9_d,
  output block9_out,
  output block9_out_n
);

  wire block1_heater;
  wire block1_aircon;
  wire block1_fan;
  wire [31:0] block2_out;
  wire block3_q;
  wire [3:0] block4_out;
  wire block5_out_xor;
  wire [99:0] block6_out;
  wire block7_out_assign;
  wire block7_out_always_comb;
  wire block7_out_always_ff;
  wire [31:0] block8_predict_history;

  ref_block1 u1 (
    .mode(block1_mode),
    .too_cold(block1_too_cold),
    .too_hot(block1_too_hot),
    .fan_on(block1_fan_on),
    .heater(block1_heater),
    .aircon(block1_aircon),
    .fan(block1_fan)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_fan}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a(block1_heater),
    .b(block1_aircon),
    .c(block2_out[0]),
    .d(block1_fan),
    .q(block3_q)
  );

  ref_block4 u4 (
    .in(block4_in),
    .sel({block4_sel_hi, block3_q}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block4_out}),
    .out_and(),
    .out_or(),
    .out_xor(block5_out_xor)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_out_xor}),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .a(block6_out[0]),
    .b(block2_out[0]),
    .out_assign(block7_out_assign),
    .out_always_comb(block7_out_always_comb),
    .out_always_ff(block7_out_always_ff)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block8_predict_valid),
    .predict_taken(block7_out_always_ff),
    .train_mispredicted(block8_train_mispredicted),
    .train_taken(block7_out_always_comb),
    .train_history({block8_train_history_hi, block7_out_assign}),
    .predict_history(block8_predict_history)
  );

  ref_block9 u9 (
    .a(block8_predict_history[0]),
    .b(block7_out_assign),
    .c(block1_heater),
    .d(block9_d),
    .out(block9_out),
    .out_n(block9_out_n)
  );

endmodule
