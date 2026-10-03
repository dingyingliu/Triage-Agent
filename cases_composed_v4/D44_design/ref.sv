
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
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block4 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block5 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block6 (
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



module ref_block7 (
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


module RefModule (
  input clk,
  input reset,
  input block1_mode,
  input block1_too_cold,
  input block1_too_hot,
  input block1_fan_on,
  input [6:0] block2_in_hi,
  input [253:0] block3_in_hi,
  input [2:0] block4_in_hi,
  input block5_b,
  input block5_c,
  input [510:0] block6_data_hi,
  output block2_done,
  output block4_out_and,
  output [511:0] block6_q,
  output block7_z
);

  wire block1_heater;
  wire block1_aircon;
  wire block1_fan;
  wire [7:0] block3_out;
  wire block4_out_or;
  wire block4_out_xor;
  wire block5_out;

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
    .in({block2_in_hi, block1_heater}),
    .done(block2_done)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block1_fan}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block1_aircon}),
    .out_and(block4_out_and),
    .out_or(block4_out_or),
    .out_xor(block4_out_xor)
  );

  ref_block5 u5 (
    .a(block4_out_xor),
    .b(block5_b),
    .c(block5_c),
    .out(block5_out)
  );

  ref_block6 u6 (
    .clk(clk),
    .load(block4_out_or),
    .data({block6_data_hi, block5_out}),
    .q(block6_q)
  );

  ref_block7 u7 (
    .clk(clk),
    .x(block3_out[0]),
    .z(block7_z)
  );

endmodule
