module ref_block1 (
  input clk,
  input in,
  input reset,
  output out
);

  reg [1:0] cur = 2'd0;
  reg [1:0] nxt;

  always @* begin
    case ({cur, in})
      3'b000: nxt = 2'd0;
      3'b001: nxt = 2'd1;
      3'b010: nxt = 2'd2;
      3'b011: nxt = 2'd1;
      3'b100: nxt = 2'd0;
      3'b101: nxt = 2'd3;
      3'b110: nxt = 2'd2;
      3'b111: nxt = 2'd1;
    endcase
  end

  always @(posedge clk) begin
    cur <= reset ? 2'd0 : nxt;
  end

  assign out = &cur;

endmodule

module ref_block2 (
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
      4'b1001, 4'b1010, 4'b1100, 4'b1111: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign q = ~res;

endmodule

module ref_block3 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire diff = (a | b) & ~(b & a);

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

module ref_block4 (
  input [7:0] in,
  output [2:0] pos
);

  assign pos = in[0] ? 3'd0 :
               in[1] ? 3'd1 :
               in[2] ? 3'd2 :
               in[3] ? 3'd3 :
               in[4] ? 3'd4 :
               in[5] ? 3'd5 :
               in[6] ? 3'd6 :
               in[7] ? 3'd7 : 3'd0;

endmodule

module ref_block5 (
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
      if (ground && !dir) begin
        if (dir == 1'b0 && bump_left) dir <= 1'b1;
        else if (dir == 1'b1 && bump_right) dir <= 1'b0;
      end
    end
  end

  assign walk_left = ~fall & ~dir;
  assign walk_right = ~fall & dir;
  assign aaah = fall;

endmodule

module ref_block6 (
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

module ref_block7 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block8 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [6:0] ones_count;
  integer idx;
  reg [6:0] acc;

  always @* begin
    acc = 7'd0;
    for (idx = 0; idx < 100; idx = idx + 1)
      acc = acc + {6'd0, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'd100);
  assign out_or  = (ones_count != 7'd0);
  assign out_xor = ones_count[0];

endmodule

module ref_block9 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block10 (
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
  assign pick[7] = 4'd0;

  assign out = pick[sel];

endmodule

module ref_block11 (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire [1:0] pair_hit = {c & d, a & b};

  assign out = |pair_hit;
  assign out_n = ~(|pair_hit);

endmodule

module RefModule (
  input clk,
  input reset,
  input block1_in,
  input block2_b,
  input block2_d,
  input block3_b,
  input [6:0] block4_in_hi,
  input block5_bump_left,
  input [7:0] block6_a,
  input [6:0] block6_b_hi,
  input [7:0] block6_c,
  input [6:0] block6_d_hi,
  input block7_B_hi,
  input [98:0] block8_in_hi,
  input block9_c,
  input [2:0] block10_sel,
  input [3:0] block10_data0,
  input [2:0] block10_data1_hi,
  input [2:0] block10_data2_hi,
  input [2:0] block10_data3_hi,
  input [3:0] block10_data4,
  input [2:0] block10_data5_hi,
  input block11_c,
  input block11_d,
  output block11_out,
  output block11_out_n
);

  wire block1_out;
  wire block2_q;
  wire block3_out_assign;
  wire block3_out_always_comb;
  wire block3_out_always_ff;
  wire [2:0] block4_pos;
  wire block5_walk_left;
  wire block5_walk_right;
  wire block5_aaah;
  wire [7:0] block6_min;
  wire block7_z;
  wire block8_out_xor;
  wire block9_out;
  wire [3:0] block10_out;

  ref_block1 u1 (
    .clk(clk),
    .reset(reset),
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a(block1_out),
    .b(block2_b),
    .c(block1_out),
    .d(block2_d),
    .q(block2_q)
  );

  ref_block3 u3 (
    .clk(clk),
    .a(block2_q),
    .b(block3_b),
    .out_assign(block3_out_assign),
    .out_always_comb(block3_out_always_comb),
    .out_always_ff(block3_out_always_ff)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out_always_comb}),
    .pos(block4_pos)
  );

  ref_block5 u5 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_bump_left),
    .bump_right(block3_out_always_ff),
    .ground(block4_pos[0]),
    .walk_left(block5_walk_left),
    .walk_right(block5_walk_right),
    .aaah(block5_aaah)
  );

  ref_block6 u6 (
    .a(block6_a),
    .b({block6_b_hi, block3_out_assign}),
    .c(block6_c),
    .d({block6_d_hi, block5_aaah}),
    .min(block6_min)
  );

  ref_block7 u7 (
    .A(block6_min[1:0]),
    .B({block7_B_hi, block5_walk_left}),
    .z(block7_z)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block5_walk_right}),
    .out_and(),
    .out_or(),
    .out_xor(block8_out_xor)
  );

  ref_block9 u9 (
    .a(block7_z),
    .b(block8_out_xor),
    .c(block9_c),
    .d(block1_out),
    .out(block9_out)
  );

  ref_block10 u10 (
    .sel(block10_sel),
    .data0(block10_data0),
    .data1({block10_data1_hi, block9_out}),
    .data2({block10_data2_hi, block8_out_xor}),
    .data3({block10_data3_hi, block7_z}),
    .data4(block10_data4),
    .data5({block10_data5_hi, block3_out_always_comb}),
    .out(block10_out)
  );

  ref_block11 u11 (
    .a(block10_out[0]),
    .b(block5_walk_right),
    .c(block11_c),
    .d(block11_d),
    .out(block11_out),
    .out_n(block11_out_n)
  );

endmodule
