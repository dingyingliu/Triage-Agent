module ref_block1 (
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
  assign pick[7] = 4'b0;

  assign out = pick[sel];

endmodule

module ref_block2 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] nxt = reset ? 8'd52 : d;

  always @(negedge clk) begin
    q <= nxt;
  end

endmodule

module ref_block3 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  wire [99:0] up_shift = {in[0], in[99:1]};

  genvar g;
  generate
    for (g = 0; g < 100; g = g + 1) begin : per_bit
      if (g == 99) begin : top
        assign out_both[g] = 1'b0;
      end else begin : rest
        assign out_both[g] = in[g] & in[g+1];
      end
      if (g == 0) begin : bottom
        assign out_any[g] = 1'b0;
      end else begin : others
        assign out_any[g] = in[g] | in[g-1];
      end
      assign out_different[g] = in[g] ^ up_shift[g];
    end
  endgenerate

endmodule

module ref_block4 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (b < a) ? b : a;
  wire [7:0] lo_cd = (d < c) ? d : c;
  assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;

endmodule

module ref_block5 (
  input [2:0] in,
  output [1:0] out
);

  reg [1:0] result;

  always @* begin
    case (in)
      3'b000: result = 2'd0;
      3'b001: result = 2'd1;
      3'b010: result = 2'd1;
      3'b100: result = 2'd1;
      3'b011: result = 2'd2;
      3'b101: result = 2'd2;
      3'b110: result = 2'd2;
      default: result = 2'd3;
    endcase
  end

  assign out = result;

endmodule

module ref_block6 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block7 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  output walk_left,
  output walk_right,
  output aaah
);

  reg dir;
  reg fall;

  always @(posedge clk, posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      fall <= 1'b0;
    end else begin
      fall <= ~ground;
      if (ground && !fall) begin
        if (dir == 1'b0 && bump_left) dir <= 1'b1;
        else if (dir == 1'b1 && bump_right) dir <= 1'b0;
      end
    end
  end

  assign walk_left = ~fall & ~dir;
  assign walk_right = dir & ~fall;
  assign aaah = fall;

endmodule

module ref_block8 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block9 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[6] ? 24'hFFFFFF : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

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
  input [3:0] block2_d_hi,
  input [91:0] block3_in_hi,
  input [7:0] block4_c,
  input [7:0] block4_d,
  input [1:0] block6_in_hi,
  input block7_bump_right,
  input block8_in2,
  input [6:0] block9_in_hi,
  output block8_out,
  output [31:0] block9_out
);

  wire [3:0] block1_out;
  wire [7:0] block2_q;
  wire [99:0] block3_out_both;
  wire [99:0] block3_out_any;
  wire [99:0] block3_out_different;
  wire [7:0] block4_min;
  wire [1:0] block5_out;
  wire [1:0] block6_pos;
  wire block7_walk_left;
  wire block7_walk_right;
  wire block7_aaah;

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
    .clk(clk),
    .reset(reset),
    .d({block2_d_hi, block1_out}),
    .q(block2_q)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_q}),
    .out_both(block3_out_both),
    .out_any(block3_out_any),
    .out_different(block3_out_different)
  );

  ref_block4 u4 (
    .a(block3_out_any[7:0]),
    .b(block3_out_both[7:0]),
    .c(block4_c),
    .d(block4_d),
    .min(block4_min)
  );

  ref_block5 u5 (
    .in(block3_out_different[2:0]),
    .out(block5_out)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_out}),
    .pos(block6_pos)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .bump_left(block4_min[0]),
    .bump_right(block7_bump_right),
    .ground(block6_pos[0]),
    .walk_left(block7_walk_left),
    .walk_right(block7_walk_right),
    .aaah(block7_aaah)
  );

  ref_block8 u8 (
    .in1(block7_aaah),
    .in2(block8_in2),
    .in3(block7_walk_left),
    .out(block8_out)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block7_walk_right}),
    .out(block9_out)
  );

endmodule
