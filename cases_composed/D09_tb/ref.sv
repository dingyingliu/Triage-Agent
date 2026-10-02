
module ref_block1 (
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



module ref_block2 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block3 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

endmodule



module ref_block4 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block5 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block6 (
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



module ref_block7 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule


module RefModule (
  input clk,
  input reset,
  input [2:0] block1_sel,
  input [3:0] block1_data0,
  input [3:0] block1_data1,
  input [3:0] block1_data2,
  input [3:0] block1_data3,
  input [3:0] block1_data4,
  input [3:0] block1_data5,
  input [3:0] block2_in_hi,
  input [1:0] block3_A,
  input [98:0] block4_in_hi,
  input [30:0] block7_in_hi,
  output [99:0] block4_out_both,
  output [31:0] block5_out,
  output [31:0] block7_out
);

  wire [3:0] block1_out;
  wire [7:0] block2_out;
  wire block3_z;
  wire [99:0] block4_out_any;
  wire [99:0] block4_out_different;
  wire block6_out;

  ref_block1 u1 (
    .sel(block1_sel),
    .data0(block1_data0),
    .data1(block1_data1),
    .data2(block1_data2),
    .data3(block1_data3),
    .data4(block1_data4),
    .data5(block1_data5),
    .out(block1_out)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_out}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .A(block3_A),
    .B(block2_out[1:0]),
    .z(block3_z)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_z}),
    .out_both(block4_out_both),
    .out_any(block4_out_any),
    .out_different(block4_out_different)
  );

  ref_block5 u5 (
    .in(block4_out_any[7:0]),
    .out(block5_out)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .in(block4_out_different[0]),
    .out(block6_out)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_out}),
    .out(block7_out)
  );

endmodule
