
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
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block5 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block6 (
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


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block1_c,
  input block1_d,
  input block1_e,
  input [3:0] block2_data1,
  input [3:0] block2_data2,
  input [3:0] block3_d_hi,
  input [23:0] block4_in_hi,
  output block5_out,
  output [3:0] block6_q
);

  wire [24:0] block1_out;
  wire [3:0] block2_out;
  wire [7:0] block3_q;
  wire [31:0] block4_out;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .e(block1_e),
    .out(block1_out)
  );

  ref_block2 u2 (
    .sel(block1_out[2:0]),
    .data0(block1_out[3:0]),
    .data1(block2_data1),
    .data2(block2_data2),
    .data3(block1_out[3:0]),
    .data4(block1_out[3:0]),
    .data5(block1_out[3:0]),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .reset(reset),
    .d({block3_d_hi, block2_out}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_q}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .in1(block4_out[0]),
    .in2(block2_out[0]),
    .in3(block4_out[0]),
    .out(block5_out)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .q(block6_q)
  );

endmodule
