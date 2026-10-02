
module ref_block1 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block2 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block3 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  assign out_or_bitwise = a | b;
  assign out_or_logical = a || b;
  assign out_not = {~b,~a};

endmodule



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block7 (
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



module ref_block9 (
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
  input [31:0] block1_in,
  input block2_b,
  input block2_d,
  input [1:0] block3_a_hi,
  input block4_d,
  input block5_too_hot,
  input [6:0] block6_in_hi,
  input block8_ground,
  input [253:0] block9_in_hi,
  output block8_walk_left,
  output block8_walk_right,
  output block8_digging,
  output [7:0] block9_out
);

  wire [31:0] block1_out;
  wire block2_q;
  wire [2:0] block3_out_or_bitwise;
  wire block3_out_or_logical;
  wire [5:0] block3_out_not;
  wire block4_out;
  wire block5_heater;
  wire block5_aircon;
  wire block5_fan;
  wire [31:0] block6_out;
  wire [7:0] block7_q;
  wire block8_aaah;

  ref_block1 u1 (
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a(block1_out[0]),
    .b(block2_b),
    .c(block1_out[0]),
    .d(block2_d),
    .q(block2_q)
  );

  ref_block3 u3 (
    .a({block3_a_hi, block2_q}),
    .b(block1_out[2:0]),
    .out_or_bitwise(block3_out_or_bitwise),
    .out_or_logical(block3_out_or_logical),
    .out_not(block3_out_not)
  );

  ref_block4 u4 (
    .a(block3_out_or_bitwise[0]),
    .b(block3_out_or_logical),
    .c(block3_out_not[0]),
    .d(block4_d),
    .out(block4_out)
  );

  ref_block5 u5 (
    .mode(block4_out),
    .too_cold(block2_q),
    .too_hot(block5_too_hot),
    .fan_on(block4_out),
    .heater(block5_heater),
    .aircon(block5_aircon),
    .fan(block5_fan)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_fan}),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .reset(reset),
    .d(block6_out[7:0]),
    .q(block7_q)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_aircon),
    .bump_right(block7_q[0]),
    .ground(block8_ground),
    .dig(block5_heater),
    .walk_left(block8_walk_left),
    .walk_right(block8_walk_right),
    .aaah(block8_aaah),
    .digging(block8_digging)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_aaah}),
    .out(block9_out)
  );

endmodule
