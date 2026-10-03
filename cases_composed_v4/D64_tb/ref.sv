module ref_block1 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~a | ~b);

  always @(*) begin
    case ({a, b})
      2'd3: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block2 (
  input [15:0] a,
  input [15:0] b,
  input [15:0] c,
  input [15:0] d,
  input [15:0] e,
  input [15:0] f,
  input [15:0] g,
  input [15:0] h,
  input [15:0] i,
  input [3:0] sel,
  output logic [15:0] out
);

  wire [15:0] bus [0:8];
  assign bus[0] = a;
  assign bus[1] = b;
  assign bus[2] = c;
  assign bus[3] = d;
  assign bus[4] = e;
  assign bus[5] = f;
  assign bus[6] = g;
  assign bus[7] = h;
  assign bus[8] = i;

  always_comb begin
    if (sel < 4'd9)
      out = bus[sel];
    else
      out = 16'b1111111111111111;
  end

endmodule

module ref_block3 (
  input [99:0] in,
  output [99:0] out
);

  genvar g;
  generate
    for (g = 0; g < 100; g = g + 1) begin : rev
      assign out[g] = in[98 - g];
    end
  endgenerate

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
  assign pick[7] = 4'b0;

  assign out = pick[sel];

endmodule

module ref_block5 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire diff = (a | b) & ~(a & b);

  assign out_assign = diff;

  always @* begin
    case ({a, b})
      2'b01, 2'b10: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule

module ref_block6 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  reg facing_right;

  wire flip = facing_right ? bump_right : bump_left;

  always @(posedge clk or posedge areset) begin
    if (areset)
      facing_right <= 1'b0;
    else
      facing_right <= facing_right ^ flip;
  end

  assign walk_right = facing_right;
  assign walk_left = ~facing_right;

endmodule

module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input [14:0] block2_a_hi,
  input [14:0] block2_b_hi,
  input [14:0] block2_c_hi,
  input [14:0] block2_d_hi,
  input [14:0] block2_e_hi,
  input [14:0] block2_f_hi,
  input [14:0] block2_g_hi,
  input [14:0] block2_h_hi,
  input [15:0] block2_i,
  input [2:0] block2_sel_hi,
  input [83:0] block3_in_hi,
  input [3:0] block4_data2,
  input [3:0] block4_data5,
  output block5_out_always_comb,
  output block6_walk_left,
  output block6_walk_right
);

  wire block1_out_assign;
  wire block1_out_alwaysblock;
  wire [15:0] block2_out;
  wire [99:0] block3_out;
  wire [3:0] block4_out;
  wire block5_out_assign;
  wire block5_out_always_ff;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .out_assign(block1_out_assign),
    .out_alwaysblock(block1_out_alwaysblock)
  );

  ref_block2 u2 (
    .a({block2_a_hi, block1_out_assign}),
    .b({block2_b_hi, block1_out_alwaysblock}),
    .c({block2_c_hi, block1_out_alwaysblock}),
    .d({block2_d_hi, block1_out_assign}),
    .e({block2_e_hi, block1_out_assign}),
    .f({block2_f_hi, block1_out_alwaysblock}),
    .g({block2_g_hi, block1_out_alwaysblock}),
    .h({block2_h_hi, block1_out_alwaysblock}),
    .i(block2_i),
    .sel({block2_sel_hi, block1_out_alwaysblock}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .sel(block3_out[2:0]),
    .data0(block3_out[3:0]),
    .data1(block2_out[3:0]),
    .data2(block4_data2),
    .data3(block2_out[3:0]),
    .data4(block2_out[3:0]),
    .data5(block4_data5),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .a(block4_out[0]),
    .b(block1_out_alwaysblock),
    .out_assign(block5_out_assign),
    .out_always_comb(block5_out_always_comb),
    .out_always_ff(block5_out_always_ff)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_out_assign),
    .bump_right(block5_out_always_ff),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right)
  );

endmodule
