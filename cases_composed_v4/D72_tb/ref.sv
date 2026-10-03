module ref_block1 (
  input p1a,
  input p1b,
  input p1c,
  input p1d,
  input p1e,
  input p1f,
  output p1y,
  input p2a,
  input p2b,
  input p2c,
  input p2d,
  output p2y
);

  wire t_abc = p1a & p1b & p1c;
  wire t_def = p1d & p1e & p1f;
  wire t_ab = p2a & p2b;
  wire t_cd = p2c & p2d;

  assign p1y = ~(~t_abc & ~t_def);
  assign p2y = ~(~t_ab & ~t_cd);

endmodule

module ref_block2 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block3 (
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

  reg [6:0] r;
  assign {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = r;

  always @* begin
    case ({a, b})
      2'b00: r = 7'b0_0_0_1_1_1_0;
      2'b01: r = 7'b0_1_1_1_0_0_0;
      2'b10: r = 7'b0_1_1_1_0_0_1;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule

module ref_block4 (
  input clk,
  input [7:0] d,
  input areset,
  output [7:0] q
);

  reg [7:0] stored = 8'b00000000;

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: stored <= 8'h00;
      default: stored <= d;
    endcase
  end

  assign q = stored;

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

module ref_block7 (
  input clk,
  input x,
  output z
);

  reg xr = 1'b0;
  reg ar = 1'b0;
  reg orr = 1'b0;

  wire nxt_x  = xr ^ x;
  wire nxt_a  = x & ~ar;
  wire nxt_o  = nxt_a | ~orr;

  always @(posedge clk) begin
    xr  <= nxt_x;
    ar  <= nxt_a;
    orr <= nxt_o;
  end

  assign z = ~(xr | ar | orr);

endmodule

module RefModule (
  input clk,
  input reset,
  input block1_p1a,
  input block1_p1b,
  input block1_p1c,
  input block1_p1d,
  input block1_p1e,
  input block1_p1f,
  input block1_p2a,
  input block1_p2b,
  input block1_p2c,
  input block1_p2d,
  input [1022:0] block2_in_hi,
  input [6:0] block2_sel_hi,
  input [6:0] block4_d_hi,
  input block6_d,
  output block3_out_nand,
  output block3_out_xnor,
  output block5_out_always_comb,
  output block5_out_always_ff,
  output block6_q,
  output block7_z
);

  wire block1_p1y;
  wire block1_p2y;
  wire [3:0] block2_out;
  wire block3_out_and;
  wire block3_out_or;
  wire block3_out_xor;
  wire block3_out_nor;
  wire block3_out_anotb;
  wire [7:0] block4_q;
  wire block5_out_assign;

  ref_block1 u1 (
    .p1a(block1_p1a),
    .p1b(block1_p1b),
    .p1c(block1_p1c),
    .p1d(block1_p1d),
    .p1e(block1_p1e),
    .p1f(block1_p1f),
    .p2a(block1_p2a),
    .p2b(block1_p2b),
    .p2c(block1_p2c),
    .p2d(block1_p2d),
    .p1y(block1_p1y),
    .p2y(block1_p2y)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_p1y}),
    .sel({block2_sel_hi, block1_p2y}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a(block2_out[0]),
    .b(block1_p1y),
    .out_and(block3_out_and),
    .out_or(block3_out_or),
    .out_xor(block3_out_xor),
    .out_nand(block3_out_nand),
    .out_nor(block3_out_nor),
    .out_xnor(block3_out_xnor),
    .out_anotb(block3_out_anotb)
  );

  ref_block4 u4 (
    .clk(clk),
    .areset(reset),
    .d({block4_d_hi, block3_out_or}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .a(block3_out_anotb),
    .b(block3_out_and),
    .out_assign(block5_out_assign),
    .out_always_comb(block5_out_always_comb),
    .out_always_ff(block5_out_always_ff)
  );

  ref_block6 u6 (
    .a(block3_out_xor),
    .b(block5_out_assign),
    .c(block3_out_nor),
    .d(block6_d),
    .q(block6_q)
  );

  ref_block7 u7 (
    .clk(clk),
    .x(block4_q[0]),
    .z(block7_z)
  );

endmodule
