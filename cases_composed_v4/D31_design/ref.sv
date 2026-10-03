
module ref_block1 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block2 (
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



module ref_block3 (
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



module ref_block4 (
  input [2:0] sel,
  input [3:0] data0,
  input [3:0] data1,
  input [3:0] data2,
  input [3:0] data3,
  input [3:0] data4,
  input [3:0] data5,
  output reg [3:0] out
);

  always @(*) begin
    case (sel)
      3'h0: out = data0;
      3'h1: out = data1;
      3'h2: out = data2;
      3'h3: out = data3;
      3'h4: out = data4;
      3'h5: out = data5;
      default: out = 4'b0;
    endcase
  end

endmodule



module ref_block5 (
  input [7:0] code,
  output reg [3:0] out,
  output reg valid
);

  // uhh.. make a case statement: maps scancode to 0-9, but accidentally
  // infer a latch? and have one of the entries be wrong? (duplicate
  // case, using different base!)

  always @(*) begin
    out = 0;
    valid = 1;
    case (code)
      8'h45: out = 0;
      8'h16: out = 1;
      8'h1e: out = 2;
      8'h26: out = 3;
      8'h25: out = 4;
      8'h2e: out = 5;
      8'h36: out = 6;
      8'h3d: out = 7;
      8'h3e: out = 8;
      8'h46: out = 9;
      default: valid = 0;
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

  assign q = ~a^b^c^d;

endmodule



module ref_block7 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block8 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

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
