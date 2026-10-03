module ref_block1 (
  input clk,
  input x,
  output z
);

  reg xr = 1'b0;
  reg ar = 1'b0;
  reg orr = 1'b0;

  wire nxt_x  = x ^ xr;
  wire nxt_a  = x & ~ar;
  wire nxt_o  = x | ~orr;

  always @(posedge clk) begin
    xr  <= nxt_x;
    ar  <= nxt_a;
    orr <= nxt_o;
  end

  assign z = ~(xr | ar | orr);

endmodule

module ref_block2 (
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

module ref_block3 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block4 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] shr = {1'b0, q[511:1]};
  wire [511:0] shl = {q[510:0], 1'b0};
  wire [511:0] nxt = shr ^ shl;

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      default: q <= nxt;
    endcase
  end

endmodule

module ref_block5 (
  input clk,
  input [7:0] d,
  input areset,
  output [7:0] q
);

  reg [7:0] stored = 8'h00;

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: stored <= 8'd0;
      default: stored <= d;
    endcase
  end

  assign q = stored;

endmodule

module ref_block6 (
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

module ref_block7 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~a | ~b);

  always @(*) begin
    case ({a, b})
      2'b11: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block8 (
  input [7:0] code,
  output [3:0] out,
  output valid
);

  reg [4:0] res;

  assign {valid, out} = res;

  always @(*) begin
    case (code)
      8'h45:   res = 5'b1_0000;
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

module ref_block9 (
  input x3,
  input x2,
  input x1,
  output f
);

  wire [2:0] sel = {x3, x2, x1};
  reg r;

  always @* begin
    case (sel)
      3'b010, 3'b011, 3'b101, 3'b111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign f = r;

endmodule

module ref_block10 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] lft = {1'b0, q[511:1]};
  wire [511:0] rgt = {q[510:0], 1'b0};
  wire [511:0] nxt = ~((lft & data & rgt) | (~q & ~rgt));

  always @(posedge clk) begin
    q <= load ? data : nxt;
  end

endmodule

module ref_block11 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'd0};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module RefModule (
  input clk,
  input reset,
  input block1_x,
  input block2_p1c,
  input block2_p1e,
  input block2_p1f,
  input [2:0] block3_x_hi,
  input [510:0] block4_data_hi,
  input [2:0] block6_a,
  input block7_a,
  input [4:0] block8_code_hi,
  input [510:0] block10_data_hi,
  input [1023:0] block11_in,
  output block7_out_alwaysblock,
  output [3:0] block11_out
);

  wire block1_z;
  wire block2_p1y;
  wire block2_p2y;
  wire block3_f;
  wire [511:0] block4_q;
  wire [7:0] block5_q;
  wire [2:0] block6_out_or_bitwise;
  wire block6_out_or_logical;
  wire [5:0] block6_out_not;
  wire block7_out_assign;
  wire [3:0] block8_out;
  wire block8_valid;
  wire block9_f;
  wire [511:0] block10_q;

  ref_block1 u1 (
    .clk(clk),
    .x(block1_x),
    .z(block1_z)
  );

  ref_block2 u2 (
    .p1a(block1_z),
    .p1b(block1_z),
    .p1c(block2_p1c),
    .p1d(block1_z),
    .p1e(block2_p1e),
    .p1f(block2_p1f),
    .p2a(block1_z),
    .p2b(block1_z),
    .p2c(block1_z),
    .p2d(block1_z),
    .p1y(block2_p1y),
    .p2y(block2_p2y)
  );

  ref_block3 u3 (
    .x({block3_x_hi, block2_p1y}),
    .f(block3_f)
  );

  ref_block4 u4 (
    .clk(clk),
    .load(block2_p2y),
    .data({block4_data_hi, block3_f}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .areset(reset),
    .d(block4_q[7:0]),
    .q(block5_q)
  );

  ref_block6 u6 (
    .a(block6_a),
    .b(block5_q[2:0]),
    .out_or_bitwise(block6_out_or_bitwise),
    .out_or_logical(block6_out_or_logical),
    .out_not(block6_out_not)
  );

  ref_block7 u7 (
    .a(block7_a),
    .b(block6_out_or_logical),
    .out_assign(block7_out_assign),
    .out_alwaysblock(block7_out_alwaysblock)
  );

  ref_block8 u8 (
    .code({block8_code_hi, block6_out_or_bitwise}),
    .out(block8_out),
    .valid(block8_valid)
  );

  ref_block9 u9 (
    .x3(block8_out[0]),
    .x2(block8_valid),
    .x1(block7_out_assign),
    .f(block9_f)
  );

  ref_block10 u10 (
    .clk(clk),
    .load(block6_out_not[0]),
    .data({block10_data_hi, block9_f}),
    .q(block10_q)
  );

  ref_block11 u11 (
    .in(block11_in),
    .sel(block10_q[7:0]),
    .out(block11_out)
  );

endmodule
