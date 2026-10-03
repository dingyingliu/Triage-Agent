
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



module ref_block3 (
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



module ref_block4 (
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



module ref_block5 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block6 (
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



module ref_block7 (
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


module RefModule (
  input clk,
  input reset,
  input block1_mode,
  input block1_too_cold,
  input block1_too_hot,
  input block1_fan_on,
  input [6:0] block2_in_hi,
  input block3_a,
  input [6:0] block4_d_hi,
  input block5_d,
  input block6_c,
  input block6_d,
  input [6:0] block7_in_hi,
  output block6_out_n,
  output [2:0] block7_pos
);

  wire block1_heater;
  wire block1_aircon;
  wire block1_fan;
  wire block2_done;
  wire block3_out;
  wire [7:0] block4_q;
  wire [24:0] block5_out;
  wire block6_out;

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
    .clk(clk),
    .reset(reset),
    .in({block2_in_hi, block1_aircon}),
    .done(block2_done)
  );

  ref_block3 u3 (
    .a(block3_a),
    .b(block1_fan),
    .c(block1_heater),
    .d(block2_done),
    .out(block3_out)
  );

  ref_block4 u4 (
    .clk(clk),
    .reset(reset),
    .d({block4_d_hi, block3_out}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .a(block4_q[0]),
    .b(block1_aircon),
    .c(block1_heater),
    .d(block5_d),
    .e(block3_out),
    .out(block5_out)
  );

  ref_block6 u6 (
    .a(block5_out[0]),
    .b(block4_q[0]),
    .c(block6_c),
    .d(block6_d),
    .out(block6_out),
    .out_n(block6_out_n)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_out}),
    .pos(block7_pos)
  );

endmodule
