
module ref_block1 (
  input clk,
  input in,
  input reset,
  output out
);

  parameter A=0, B=1, C=2, D=3;
  reg [1:0] state;
  reg [1:0] next;

  always_comb begin
    case (state)
      A: next = in ? B : A;
      B: next = in ? B : C;
      C: next = in ? D : A;
      D: next = in ? B : C;
    endcase
  end

  always @(posedge clk) begin
    if (reset) state <= A;
      else state <= next;
  end

  assign out = (state==D);

endmodule



module ref_block2 (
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



module ref_block3 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule



module ref_block4 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  always @(posedge clk) begin
    if (load)
      q <= data;
    else begin
      q <= q[$bits(q)-1:1] ^ {q[$bits(q)-2:0], 1'b0} ;
    end
  end

endmodule



module ref_block5 (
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



module ref_block6 (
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



module ref_block7 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block8 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter A=0, B=1, C=2, D=3;

  always_comb begin
    case (state)
      A: next_state = in ? B : A;
      B: next_state = in ? B : C;
      C: next_state = in ? D : A;
      D: next_state = in ? B : C;
    endcase
  end

  assign out = (state==D);

endmodule



module ref_block9 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block10 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block11 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_in,
  input [1:0] block2_sel_hi,
  input [3:0] block2_data0,
  input [2:0] block2_data1_hi,
  input [3:0] block2_data2,
  input [2:0] block2_data3_hi,
  input [2:0] block2_data4_hi,
  input [2:0] block2_data5_hi,
  input block3_a,
  input block3_b,
  input block3_c,
  input [511:0] block4_data,
  input [6:0] block7_a_hi,
  input [6:0] block7_b_hi,
  input block8_state_hi,
  input [5:0] block9_in_hi,
  input block10_a,
  output block6_out_anotb,
  output [7:0] block7_s,
  output block11_out
);

  wire block1_out;
  wire [3:0] block2_out;
  wire block3_q;
  wire [511:0] block4_q;
  wire [15:0] block5_q;
  wire block6_out_and;
  wire block6_out_or;
  wire block6_out_xor;
  wire block6_out_nand;
  wire block6_out_nor;
  wire block6_out_xnor;
  wire block7_overflow;
  wire [1:0] block8_next_state;
  wire block8_out;
  wire [31:0] block9_out;
  wire block10_out;

  ref_block1 u1 (
    .clk(clk),
    .reset(reset),
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .sel({block2_sel_hi, block1_out}),
    .data0(block2_data0),
    .data1({block2_data1_hi, block1_out}),
    .data2(block2_data2),
    .data3({block2_data3_hi, block1_out}),
    .data4({block2_data4_hi, block1_out}),
    .data5({block2_data5_hi, block1_out}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a(block3_a),
    .b(block3_b),
    .c(block3_c),
    .d(block2_out[0]),
    .q(block3_q)
  );

  ref_block4 u4 (
    .clk(clk),
    .load(block3_q),
    .data(block4_data),
    .q(block4_q)
  );

  ref_block5 u5 (
    .a(block4_q[2:0]),
    .q(block5_q)
  );

  ref_block6 u6 (
    .a(block5_q[0]),
    .b(block3_q),
    .out_and(block6_out_and),
    .out_or(block6_out_or),
    .out_xor(block6_out_xor),
    .out_nand(block6_out_nand),
    .out_nor(block6_out_nor),
    .out_xnor(block6_out_xnor),
    .out_anotb(block6_out_anotb)
  );

  ref_block7 u7 (
    .a({block7_a_hi, block6_out_nor}),
    .b({block7_b_hi, block6_out_or}),
    .s(block7_s),
    .overflow(block7_overflow)
  );

  ref_block8 u8 (
    .in(block6_out_xor),
    .state({block8_state_hi, block6_out_nand}),
    .next_state(block8_next_state),
    .out(block8_out)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_next_state}),
    .out(block9_out)
  );

  ref_block10 u10 (
    .a(block10_a),
    .b(block6_out_xnor),
    .c(block8_out),
    .d(block6_out_and),
    .out(block10_out)
  );

  ref_block11 u11 (
    .in1(block6_out_nor),
    .in2(block9_out[0]),
    .in3(block7_overflow),
    .out(block11_out)
  );

endmodule
