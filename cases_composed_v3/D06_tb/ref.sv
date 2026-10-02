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
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire axb = a ^ b;

  assign sum  = axb ^ cin;
  assign cout = (a & b) | (axb & cin);

endmodule

module ref_block3 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] lft = {1'b0, q[511:1]};
  wire [511:0] rgt = {q[510:0], 1'b0};
  wire [511:0] nxt = ~((lft & q & rgt) & (~q & ~rgt));

  always @(posedge clk) begin
    q <= load ? data : nxt;
  end

endmodule

module ref_block4 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  wire [4:0] v = {a, b, c, d, e};
  genvar i, j;
  generate
    for (i = 0; i < 5; i = i + 1) begin : row
      for (j = 0; j < 5; j = j + 1) begin : col
        assign out[24 - 5*i - j] = (v[4 - i] == v[4 - j]);
      end
    end
  endgenerate

endmodule

module ref_block5 (
  input [7:0] in,
  output [7:0] out
);

  genvar idx;
  generate
    for (idx = 0; idx < 8; idx = idx + 1) begin : rev_gen
      assign out[7-idx] = in[idx];
    end
  endgenerate

endmodule

module ref_block6 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  input dig,
  output walk_left,
  output walk_right,
  output aaah,
  output digging
);

  localparam [2:0] SL=3'd0, SR=3'd1, FL=3'd2, FR=3'd3, DL=3'd4, DR=3'd5, DD=3'd6;

  reg [2:0] cur = SL;
  reg [2:0] nxt;
  reg [4:0] cnt = 5'd0;

  wire falling = (cur == FL) || (cur == FR);
  wire long_fall = (cnt >= 5'd20);

  always @* begin
    nxt = cur;
    case (cur)
      SL: nxt = !ground ? FL : dig ? DL : bump_left ? SR : SL;
      SR: nxt = !ground ? FR : dig ? DR : bump_right ? SL : SR;
      FL: if (ground) nxt = long_fall ? DD : SL;
      FR: if (ground) nxt = long_fall ? DD : SR;
      DL: if (!ground) nxt = FL;
      DR: if (!ground) nxt = FR;
      default: nxt = DD;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) cur <= SL;
    else cur <= nxt;
  end

  always @(posedge clk) begin
    if (falling) begin
      if (cnt < 5'd20) cnt <= cnt + 5'd1;
    end else cnt <= 5'd0;
  end

  assign walk_left = (cur == SL);
  assign walk_right = (cur == SR);
  assign aaah = falling;
  assign digging = (cur == DL) || (cur == DR);

endmodule

module ref_block7 (
  input clk,
  input [7:0] d,
  input areset,
  output [7:0] q
);

  reg [7:0] stored = 8'h00;

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: stored <= 8'h00;
      default: stored <= d;
    endcase
  end

  assign q = stored;

endmodule

module ref_block8 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block9 (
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

module ref_block10 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire [3:0] sel = {a, b, c, d};
  reg r;

  always @* begin
    case (sel)
      4'b0000: r = 1'b1;
      4'b0001: r = 1'b1;
      4'b0010: r = 1'b1;
      4'b0011: r = 1'b1;
      4'b0100: r = 1'b1;
      4'b0101: r = 1'b0;
      4'b0110: r = 1'b1;
      4'b0111: r = 1'b1;
      4'b1000: r = 1'b1;
      4'b1001: r = 1'b1;
      4'b1010: r = 1'b1;
      4'b1011: r = 1'b0;
      4'b1100: r = 1'b0;
      4'b1101: r = 1'b0;
      4'b1110: r = 1'b0;
      4'b1111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign out = (~c & ~b) | (~d & ~a) | (a & c & d) | (b & c & d);

endmodule

module ref_block11 (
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

module RefModule (
  input clk,
  input reset,
  input [7:0] block1_in,
  input block3_load,
  input [510:0] block3_data_hi,
  input block4_b,
  input block4_c,
  input block4_e,
  input block6_bump_right,
  input block6_dig,
  input [6:0] block7_d_hi,
  input [1023:0] block8_in,
  input [98:0] block9_in_hi,
  input block10_a,
  input block10_b,
  input block10_c,
  input [6:0] block11_b_hi,
  input [7:0] block11_d,
  output block6_walk_left,
  output [3:0] block8_out,
  output block10_out,
  output [7:0] block11_min
);

  wire [31:0] block1_out;
  wire block2_cout;
  wire block2_sum;
  wire [511:0] block3_q;
  wire [24:0] block4_out;
  wire [7:0] block5_out;
  wire block6_walk_right;
  wire block6_aaah;
  wire block6_digging;
  wire [7:0] block7_q;
  wire [99:0] block9_out_both;
  wire [99:0] block9_out_any;
  wire [99:0] block9_out_different;

  ref_block1 u1 (
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a(block1_out[0]),
    .b(block1_out[0]),
    .cin(block1_out[0]),
    .cout(block2_cout),
    .sum(block2_sum)
  );

  ref_block3 u3 (
    .clk(clk),
    .load(block3_load),
    .data({block3_data_hi, block2_cout}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .a(block2_sum),
    .b(block4_b),
    .c(block4_c),
    .d(block3_q[0]),
    .e(block4_e),
    .out(block4_out)
  );

  ref_block5 u5 (
    .in(block4_out[7:0]),
    .out(block5_out)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_out[0]),
    .bump_right(block6_bump_right),
    .ground(block2_sum),
    .dig(block6_dig),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right),
    .aaah(block6_aaah),
    .digging(block6_digging)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .d({block7_d_hi, block6_walk_right}),
    .q(block7_q)
  );

  ref_block8 u8 (
    .in(block8_in),
    .sel(block7_q),
    .out(block8_out)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block6_aaah}),
    .out_both(block9_out_both),
    .out_any(block9_out_any),
    .out_different(block9_out_different)
  );

  ref_block10 u10 (
    .a(block10_a),
    .b(block10_b),
    .c(block10_c),
    .d(block9_out_both[0]),
    .out(block10_out)
  );

  ref_block11 u11 (
    .a(block9_out_any[7:0]),
    .b({block11_b_hi, block6_digging}),
    .c(block9_out_different[7:0]),
    .d(block11_d),
    .min(block11_min)
  );

endmodule
