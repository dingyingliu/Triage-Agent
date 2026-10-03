module ref_block1 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block2 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  assign out_or_bitwise = ~(~a & ~b);
  assign out_or_logical = (|a) | (|b);
  assign out_not[2:0] = ~a;
  assign out_not[5:3] = ~b;

endmodule

module ref_block3 (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  reg mem;
  wire nxt;

  assign nxt = (a & b) | (mem & (a | b));

  always @(posedge clk) begin
    mem <= nxt;
  end

  assign q = a ^ b ^ mem;
  assign state = mem;

endmodule

module ref_block4 (
  input [2:0] sel,
  input [3:0] data0,
  input [3:0] data1,
  input [3:0] data2,
  input [3:0] data3,
  input [3:0] data4,
  input [3:0] data5,
  output [3:0] out
);

  wire [3:0] pick [0:7];
  assign pick[0] = data0;
  assign pick[1] = data1;
  assign pick[2] = data2;
  assign pick[3] = data3;
  assign pick[4] = data4;
  assign pick[5] = data5;
  assign pick[6] = 4'b0;
  assign pick[7] = 4'h0;

  assign out = pick[sel];

endmodule

module ref_block5 (
  input [7:0] code,
  output [3:0] out,
  output valid
);

  reg [4:0] res;

  assign {valid, out} = res;

  always @(*) begin
    case (code)
      8'h16:   res = 5'b1_0001;
      8'h1e:   res = 5'b1_0010;
      8'h26:   res = 5'b1_0011;
      8'h25:   res = 5'b1_0100;
      8'h2e:   res = 5'b1_0101;
      8'h36:   res = 5'b1_0110;
      8'h3d:   res = 5'b1_0111;
      8'h3e:   res = 5'b1_1000;
      8'h46:   res = 5'b1_1001;
      default: res = 5'b0_0000;
    endcase
  end

endmodule

module ref_block6 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire [3:0] vec = {a, b, c, d};
  reg res;

  always @* begin
    case (vec)
      4'b0000, 4'b0011, 4'b0101, 4'b0110,
      4'h9, 4'b1010, 4'b1100, 4'b1111: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign q = ~res;

endmodule

module ref_block7 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block8 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~b | ~a);

  always @(*) begin
    case ({a, b})
      2'b11: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module RefModule (
  input clk,
  input reset,
  input [7:0] block1_in,
  input [2:0] block2_a,
  input block3_a,
  input [2:0] block4_sel,
  input [3:0] block4_data0,
  input [2:0] block4_data1_hi,
  input [2:0] block4_data2_hi,
  input [2:0] block4_data3_hi,
  input block4_data4_hi,
  input block4_data5_hi,
  input [3:0] block5_code_hi,
  input block6_c,
  input block7_in1,
  input block7_in2,
  input block8_a,
  output block8_out_assign,
  output block8_out_alwaysblock
);

  wire [31:0] block1_out;
  wire [2:0] block2_out_or_bitwise;
  wire block2_out_or_logical;
  wire [5:0] block2_out_not;
  wire block3_q;
  wire block3_state;
  wire [3:0] block4_out;
  wire [3:0] block5_out;
  wire block5_valid;
  wire block6_q;
  wire block7_out;

  ref_block1 u1 (
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a(block2_a),
    .b(block1_out[2:0]),
    .out_or_bitwise(block2_out_or_bitwise),
    .out_or_logical(block2_out_or_logical),
    .out_not(block2_out_not)
  );

  ref_block3 u3 (
    .clk(clk),
    .a(block3_a),
    .b(block2_out_not[0]),
    .q(block3_q),
    .state(block3_state)
  );

  ref_block4 u4 (
    .sel(block4_sel),
    .data0(block4_data0),
    .data1({block4_data1_hi, block3_q}),
    .data2({block4_data2_hi, block2_out_or_logical}),
    .data3({block4_data3_hi, block3_state}),
    .data4({block4_data4_hi, block2_out_or_bitwise}),
    .data5({block4_data5_hi, block2_out_or_bitwise}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .code({block5_code_hi, block4_out}),
    .out(block5_out),
    .valid(block5_valid)
  );

  ref_block6 u6 (
    .a(block5_out[0]),
    .b(block5_valid),
    .c(block6_c),
    .d(block3_q),
    .q(block6_q)
  );

  ref_block7 u7 (
    .in1(block7_in1),
    .in2(block7_in2),
    .in3(block6_q),
    .out(block7_out)
  );

  ref_block8 u8 (
    .a(block8_a),
    .b(block7_out),
    .out_assign(block8_out_assign),
    .out_alwaysblock(block8_out_alwaysblock)
  );

endmodule
