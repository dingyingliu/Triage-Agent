module ref_block1 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~b | ~a);

  always @(*) begin
    case ({a, b})
      2'b11: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block2 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] lft = {1'b0, q[511:1]};
  wire [511:0] rgt = {q[510:0], 1'b0};
  wire [511:0] nxt = ~((lft & q & rgt) | (~q & ~rgt));

  always @(posedge clk) begin
    q <= load ? data : nxt;
  end

endmodule

module ref_block3 (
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

module ref_block4 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block5 (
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

module ref_block6 (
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

module ref_block7 (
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
      if (g == 1) begin : bottom
        assign out_any[g] = 1'b0;
      end else begin : others
        assign out_any[g] = in[g] | in[g-1];
      end
      assign out_different[g] = in[g] ^ up_shift[g];
    end
  endgenerate

endmodule

module ref_block8 (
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
  assign pick[6] = 4'd0;
  assign pick[7] = 4'b0;

  assign out = pick[sel];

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

module ref_block11 (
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

module ref_block12 (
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

module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block2_load,
  input [510:0] block2_data_hi,
  input [511:0] block3_data,
  input block5_bump_right,
  input block6_c,
  input block6_d,
  input [74:0] block7_in_hi,
  input [1:0] block8_sel_hi,
  input [3:0] block8_data4,
  input [2:0] block8_data5_hi,
  input block9_a,
  input block9_c,
  input block9_d,
  input [6:0] block10_in_hi,
  input block12_bump_left,
  input block12_dig,
  output block12_walk_left,
  output block12_walk_right,
  output block12_aaah,
  output block12_digging
);

  wire block1_out_assign;
  wire block1_out_alwaysblock;
  wire [511:0] block2_q;
  wire [511:0] block3_q;
  wire [3:0] block4_q;
  wire block5_walk_left;
  wire block5_walk_right;
  wire [24:0] block6_out;
  wire [99:0] block7_out_both;
  wire [99:0] block7_out_any;
  wire [99:0] block7_out_different;
  wire [3:0] block8_out;
  wire block9_out;
  wire [2:0] block10_pos;
  wire block11_out;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .out_assign(block1_out_assign),
    .out_alwaysblock(block1_out_alwaysblock)
  );

  ref_block2 u2 (
    .clk(clk),
    .load(block2_load),
    .data({block2_data_hi, block1_out_assign}),
    .q(block2_q)
  );

  ref_block3 u3 (
    .clk(clk),
    .load(block1_out_alwaysblock),
    .data(block3_data),
    .q(block3_q)
  );

  ref_block4 u4 (
    .clk(clk),
    .reset(reset),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .areset(reset),
    .bump_left(block2_q[0]),
    .bump_right(block5_bump_right),
    .walk_left(block5_walk_left),
    .walk_right(block5_walk_right)
  );

  ref_block6 u6 (
    .a(block4_q[0]),
    .b(block3_q[0]),
    .c(block6_c),
    .d(block6_d),
    .e(block5_walk_left),
    .out(block6_out)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_out}),
    .out_both(block7_out_both),
    .out_any(block7_out_any),
    .out_different(block7_out_different)
  );

  ref_block8 u8 (
    .sel({block8_sel_hi, block5_walk_right}),
    .data0(block7_out_different[3:0]),
    .data1(block7_out_any[3:0]),
    .data2(block7_out_both[3:0]),
    .data3(block7_out_different[3:0]),
    .data4(block8_data4),
    .data5({block8_data5_hi, block5_walk_left}),
    .out(block8_out)
  );

  ref_block9 u9 (
    .a(block9_a),
    .b(block8_out[0]),
    .c(block9_c),
    .d(block9_d),
    .out(block9_out)
  );

  ref_block10 u10 (
    .in({block10_in_hi, block9_out}),
    .pos(block10_pos)
  );

  ref_block11 u11 (
    .clk(clk),
    .reset(reset),
    .in(block10_pos[0]),
    .out(block11_out)
  );

  ref_block12 u12 (
    .clk(clk),
    .areset(reset),
    .bump_left(block12_bump_left),
    .bump_right(block11_out),
    .ground(block7_out_both[0]),
    .dig(block12_dig),
    .walk_left(block12_walk_left),
    .walk_right(block12_walk_right),
    .aaah(block12_aaah),
    .digging(block12_digging)
  );

endmodule
