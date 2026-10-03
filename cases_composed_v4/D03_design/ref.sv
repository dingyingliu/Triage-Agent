
module ref_block1 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block2 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block3 (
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



module ref_block7 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

endmodule



module ref_block8 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_in1,
  input block1_in2,
  input block1_in3,
  input [1:0] block2_in_hi,
  input [5:0] block3_d_hi,
  input block6_mode,
  input block6_too_cold,
  input block6_too_hot,
  input block7_A_hi,
  input block7_B_hi,
  input block8_c,
  output block5_out_always_comb,
  output block8_q
);

  wire block1_out;
  wire [1:0] block2_out;
  wire [7:0] block3_q;
  wire [7:0] block4_q;
  wire block5_out_assign;
  wire block5_out_always_ff;
  wire block6_heater;
  wire block6_aircon;
  wire block6_fan;
  wire block7_z;

  ref_block1 u1 (
    .in1(block1_in1),
    .in2(block1_in2),
    .in3(block1_in3),
    .out(block1_out)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_out}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .reset(reset),
    .d({block3_d_hi, block2_out}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .clk(clk),
    .reset(reset),
    .d(block3_q),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .a(block4_q[0]),
    .b(block2_out[0]),
    .out_assign(block5_out_assign),
    .out_always_comb(block5_out_always_comb),
    .out_always_ff(block5_out_always_ff)
  );

  ref_block6 u6 (
    .mode(block6_mode),
    .too_cold(block6_too_cold),
    .too_hot(block6_too_hot),
    .fan_on(block5_out_assign),
    .heater(block6_heater),
    .aircon(block6_aircon),
    .fan(block6_fan)
  );

  ref_block7 u7 (
    .A({block7_A_hi, block5_out_always_ff}),
    .B({block7_B_hi, block6_heater}),
    .z(block7_z)
  );

  ref_block8 u8 (
    .a(block6_aircon),
    .b(block7_z),
    .c(block8_c),
    .d(block6_fan),
    .q(block8_q)
  );

endmodule
