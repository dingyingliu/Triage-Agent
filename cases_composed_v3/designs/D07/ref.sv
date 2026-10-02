
module ref_block1 (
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



module ref_block2 (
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



module ref_block3 (
  input [7:0] in,
  output reg [2:0] pos
);

  always @(*) begin
    casez (in)
      default : pos = 2'h0;
      8'bzzzzzzz1: pos = 3'h0;
      8'bzzzzzz1z: pos = 3'h1;
      8'bzzzzz1zz: pos = 3'h2;
      8'bzzzz1zzz: pos = 3'h3;
      8'bzzz1zzzz: pos = 3'h4;
      8'bzz1zzzzz: pos = 3'h5;
      8'bz1zzzzzz: pos = 3'h6;
      8'b1zzzzzzz: pos = 3'h7;
    endcase
  end

endmodule



module ref_block4 (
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



module ref_block5 (
  input [3:0] in,
  output reg [1:0] pos
);

  always @(*) begin
    case (in)
      4'h0: pos = 2'h0;
      4'h1: pos = 2'h0;
      4'h2: pos = 2'h1;
      4'h3: pos = 2'h0;
      4'h4: pos = 2'h2;
      4'h5: pos = 2'h0;
      4'h6: pos = 2'h1;
      4'h7: pos = 2'h0;
      4'h8: pos = 2'h3;
      4'h9: pos = 2'h0;
      4'ha: pos = 2'h1;
      4'hb: pos = 2'h0;
      4'hc: pos = 2'h2;
      4'hd: pos = 2'h0;
      4'he: pos = 2'h1;
      4'hf: pos = 2'h0;
      default: pos = 2'b0;
    endcase
  end

endmodule



module ref_block6 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block7 (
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



module ref_block8 (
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
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block11 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block12 (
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


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block2_too_hot,
  input [6:0] block3_in_hi,
  input [6:0] block4_in_hi,
  input [2:0] block5_in_hi,
  input block6_c,
  input block6_d,
  input [6:0] block7_d_hi,
  input block8_b,
  input block10_a,
  input block11_c,
  input [1:0] block12_a_hi,
  output [1:0] block5_pos,
  output block8_out_always_ff,
  output block10_sum,
  output block11_out,
  output [15:0] block12_q
);

  wire block1_out_and;
  wire block1_out_or;
  wire block1_out_xor;
  wire block1_out_nand;
  wire block1_out_nor;
  wire block1_out_xnor;
  wire block1_out_anotb;
  wire block2_heater;
  wire block2_aircon;
  wire block2_fan;
  wire [2:0] block3_pos;
  wire block4_done;
  wire block6_out;
  wire [7:0] block7_q;
  wire block8_out_assign;
  wire block8_out_always_comb;
  wire block9_f;
  wire block10_cout;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .out_and(block1_out_and),
    .out_or(block1_out_or),
    .out_xor(block1_out_xor),
    .out_nand(block1_out_nand),
    .out_nor(block1_out_nor),
    .out_xnor(block1_out_xnor),
    .out_anotb(block1_out_anotb)
  );

  ref_block2 u2 (
    .mode(block1_out_xnor),
    .too_cold(block1_out_and),
    .too_hot(block2_too_hot),
    .fan_on(block1_out_xor),
    .heater(block2_heater),
    .aircon(block2_aircon),
    .fan(block2_fan)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block1_out_anotb}),
    .pos(block3_pos)
  );

  ref_block4 u4 (
    .clk(clk),
    .reset(reset),
    .in({block4_in_hi, block2_aircon}),
    .done(block4_done)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block2_fan}),
    .pos(block5_pos)
  );

  ref_block6 u6 (
    .a(block1_out_or),
    .b(block3_pos[0]),
    .c(block6_c),
    .d(block6_d),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .reset(reset),
    .d({block7_d_hi, block2_heater}),
    .q(block7_q)
  );

  ref_block8 u8 (
    .clk(clk),
    .a(block1_out_nand),
    .b(block8_b),
    .out_assign(block8_out_assign),
    .out_always_comb(block8_out_always_comb),
    .out_always_ff(block8_out_always_ff)
  );

  ref_block9 u9 (
    .x3(block4_done),
    .x2(block1_out_nor),
    .x1(block6_out),
    .f(block9_f)
  );

  ref_block10 u10 (
    .a(block10_a),
    .b(block7_q[0]),
    .cin(block8_out_assign),
    .cout(block10_cout),
    .sum(block10_sum)
  );

  ref_block11 u11 (
    .a(block8_out_always_comb),
    .b(block9_f),
    .c(block11_c),
    .out(block11_out)
  );

  ref_block12 u12 (
    .a({block12_a_hi, block10_cout}),
    .q(block12_q)
  );

endmodule
