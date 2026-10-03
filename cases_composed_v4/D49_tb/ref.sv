module ref_block1 (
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
      out = 16'hFFFF;
  end

endmodule

module ref_block3 (
  input [31:0] in,
  output [31:0] out
);

  wire [7:0] b0 = in[7:0];
  wire [7:0] b1 = in[15:8];
  wire [7:0] b2 = in[23:16];
  wire [7:0] b3 = in[31:24];

  assign out[31:24] = b0;
  assign out[23:16] = b1;
  assign out[15:8]  = b2;
  assign out[7:0]   = b3;

endmodule

module ref_block4 (
  input x,
  input y,
  output z
);

  reg result;

  always @* begin
    case ({x, y})
      2'b10:   result = 1'b1;
      default: result = 1'b0;
    endcase
  end

  assign z = result;

endmodule

module ref_block5 (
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

module ref_block6 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  reg [3:0] oh;

  wire start = in[3];

  wire [3:0] nxt = {
    oh[2],
    oh[1],
    (oh[0] | oh[3]) & start,
    ((oh[0] | oh[3]) & ~start)
  };

  always @(posedge clk) begin
    if (reset) oh <= 4'h1;
    else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
  end

  assign done = oh[3];

endmodule

module ref_block7 (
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

module ref_block8 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire left_any;
  wire right_any;

  assign left_any  = ~(~a & ~b);
  assign right_any = ~(~c & ~d);
  assign q = left_any & right_any;

endmodule

module ref_block9 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block10 (
  input [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[0] = 16'h1232;
  assign lut[1] = 16'haee0;
  assign lut[2] = 16'h27d4;
  assign lut[3] = 16'h5a0e;
  assign lut[4] = 16'h2066;
  assign lut[5] = 16'h64cf;
  assign lut[6] = 16'hc526;
  assign lut[7] = 16'h2f19;

  assign q = lut[a];

endmodule

module ref_block11 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in2 ^ in1 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block12 (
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

module RefModule (
  input clk,
  input reset,
  input [2:0] block1_in,
  input [13:0] block2_a_hi,
  input [13:0] block2_b_hi,
  input [15:0] block2_c,
  input [15:0] block2_d,
  input [13:0] block2_e_hi,
  input [13:0] block2_f_hi,
  input [15:0] block2_g,
  input [13:0] block2_h_hi,
  input [15:0] block2_i,
  input [3:0] block2_sel,
  input [15:0] block3_in_hi,
  input [6:0] block6_in_hi,
  input block7_ground,
  input block7_dig,
  input [6:0] block9_in_hi,
  input block11_in2,
  input [6:0] block12_in_hi,
  output block5_out_nand,
  output block5_out_xnor,
  output block5_out_anotb,
  output block7_walk_left,
  output [7:0] block12_out
);

  wire [1:0] block1_out;
  wire [15:0] block2_out;
  wire [31:0] block3_out;
  wire block4_z;
  wire block5_out_and;
  wire block5_out_or;
  wire block5_out_xor;
  wire block5_out_nor;
  wire block6_done;
  wire block7_walk_right;
  wire block7_aaah;
  wire block7_digging;
  wire block8_q;
  wire [31:0] block9_out;
  wire [15:0] block10_q;
  wire block11_out;

  ref_block1 u1 (
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a({block2_a_hi, block1_out}),
    .b({block2_b_hi, block1_out}),
    .c(block2_c),
    .d(block2_d),
    .e({block2_e_hi, block1_out}),
    .f({block2_f_hi, block1_out}),
    .g(block2_g),
    .h({block2_h_hi, block1_out}),
    .i(block2_i),
    .sel(block2_sel),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .x(block3_out[0]),
    .y(block1_out[0]),
    .z(block4_z)
  );

  ref_block5 u5 (
    .a(block4_z),
    .b(block2_out[0]),
    .out_and(block5_out_and),
    .out_or(block5_out_or),
    .out_xor(block5_out_xor),
    .out_nand(block5_out_nand),
    .out_nor(block5_out_nor),
    .out_xnor(block5_out_xnor),
    .out_anotb(block5_out_anotb)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .in({block6_in_hi, block5_out_nor}),
    .done(block6_done)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_out_or),
    .bump_right(block5_out_and),
    .ground(block7_ground),
    .dig(block7_dig),
    .walk_left(block7_walk_left),
    .walk_right(block7_walk_right),
    .aaah(block7_aaah),
    .digging(block7_digging)
  );

  ref_block8 u8 (
    .a(block7_digging),
    .b(block7_aaah),
    .c(block6_done),
    .d(block5_out_xor),
    .q(block8_q)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_q}),
    .out(block9_out)
  );

  ref_block10 u10 (
    .a(block9_out[2:0]),
    .q(block10_q)
  );

  ref_block11 u11 (
    .in1(block10_q[0]),
    .in2(block11_in2),
    .in3(block7_walk_right),
    .out(block11_out)
  );

  ref_block12 u12 (
    .in({block12_in_hi, block11_out}),
    .out(block12_out)
  );

endmodule
