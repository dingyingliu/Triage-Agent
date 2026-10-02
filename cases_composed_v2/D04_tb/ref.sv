
module ref_block1 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block2 (
  input clk,
  input load,
  input [1:0] ena,
  input [99:0] data,
  output reg [99:0] q
);

  always @(posedge clk) begin
    if (load)
      q <= data;
    else if (ena == 2'h1)
      q <= {q[0], q[99:1]};
    else if (ena == 2'h2)
      q <= {q[98:0], q[99]};
  end

endmodule



module ref_block3 (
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



module ref_block4 (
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



module ref_block5 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block6 (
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
  input p1a,
  input p1b,
  input p1c,
  input p1d,
  input p1e,
  input p1f,
  output p1y,
  input p2a,
  input p2b,
  input p2c,
  input p2d,
  output p2y
);

  assign p1y = &{p1a, p1b, p1c} | &{p1d, p1e, p1f};
  assign p2y = &{p2a, p2b} | &{p2c, p2d};

endmodule



module ref_block9 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block1_c,
  input block1_d,
  input block1_e,
  input [99:0] block2_data,
  input block4_fan_on,
  input [1:0] block5_in_hi,
  input [2:0] block6_in_hi,
  input [5:0] block7_d_hi,
  input block8_p1c,
  input block8_p2a,
  input block9_A_hi,
  input [1:0] block9_B,
  output block8_p2y,
  output block9_z
);

  wire [24:0] block1_out;
  wire [99:0] block2_q;
  wire [3:0] block3_q;
  wire block4_heater;
  wire block4_aircon;
  wire block4_fan;
  wire [1:0] block5_out;
  wire [1:0] block6_pos;
  wire [7:0] block7_q;
  wire block8_p1y;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .e(block1_e),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .load(block1_out[0]),
    .ena(block1_out[1:0]),
    .data(block2_data),
    .q(block2_q)
  );

  ref_block3 u3 (
    .clk(clk),
    .reset(reset),
    .q(block3_q)
  );

  ref_block4 u4 (
    .mode(block2_q[0]),
    .too_cold(block3_q[0]),
    .too_hot(block1_out[0]),
    .fan_on(block4_fan_on),
    .heater(block4_heater),
    .aircon(block4_aircon),
    .fan(block4_fan)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block4_aircon}),
    .out(block5_out)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block4_fan}),
    .pos(block6_pos)
  );

  ref_block7 u7 (
    .clk(clk),
    .reset(reset),
    .d({block7_d_hi, block5_out}),
    .q(block7_q)
  );

  ref_block8 u8 (
    .p1a(block6_pos[0]),
    .p1b(block7_q[0]),
    .p1c(block8_p2a),
    .p1d(block4_heater),
    .p1e(block1_out[0]),
    .p1f(block7_q[0]),
    .p2a(block8_p2a),
    .p2b(block2_q[0]),
    .p2c(block4_aircon),
    .p2d(block4_aircon),
    .p1y(block8_p1y),
    .p2y(block8_p2y)
  );

  ref_block9 u9 (
    .A({block9_A_hi, block8_p1y}),
    .B(block9_B),
    .z(block9_z)
  );

endmodule
