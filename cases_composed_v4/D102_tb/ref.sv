module ref_block1 (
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
    if (sel < 4'd10)
      out = bus[sel];
    else
      out = 16'hFFFF;
  end

endmodule

module ref_block2 (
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

  logic dir = 1'b0;
  logic [1:0] mode = 2'd0;

  logic nd;
  logic [1:0] nm;

  always_comb begin
    nd = dir;
    nm = mode;
    case (mode)
      2'd0: begin
        if (!ground) nm = 2'd1;
        else if (dig) nm = 2'd2;
        else if (dir ? bump_right : bump_left) begin
          nd = ~dir;
        end
      end
      2'd1: begin
        if (ground) nm = 2'd0;
      end
      default: begin
        if (!ground) nm = 2'd1;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      mode <= 2'd0;
    end else begin
      dir <= nd;
      mode <= nm;
    end
  end

  assign walk_left = (mode == 2'd0) & ~dir;
  assign walk_right = (mode == 2'd0) & dir;
  assign aaah = (mode == 2'd1);
  assign digging = (mode == 2'd2);

endmodule

module ref_block3 (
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

module ref_block4 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] total;
  wire carry_unused;
  assign {carry_unused, total} = {1'b0, a} + {1'b0, b};
  assign s = total;
  assign overflow = (a[7] & b[7] & ~total[7]) | (~a[7] & ~b[7] & total[7]);

endmodule

module ref_block5 (
  input x,
  input y,
  output z
);

  reg result;

  always @* begin
    case ({x, y})
      2'd2:   result = 1'b1;
      default: result = 1'b0;
    endcase
  end

  assign z = result;

endmodule

module ref_block6 (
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

module ref_block7 (
  input [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[0] = 16'h1232;
  assign lut[1] = 16'haee0;
  assign lut[2] = 16'h27d4;
  assign lut[3] = 16'h5a0e;
  assign lut[4] = 16'h2066;
  assign lut[5] = 16'h64ce;
  assign lut[6] = 16'hc526;
  assign lut[7] = 16'h2f19;

  assign q = lut[a];

endmodule

module ref_block8 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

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

module RefModule (
  input clk,
  input reset,
  input [15:0] block1_a,
  input [15:0] block1_b,
  input [15:0] block1_c,
  input [15:0] block1_d,
  input [15:0] block1_e,
  input [15:0] block1_f,
  input [15:0] block1_g,
  input [15:0] block1_h,
  input [15:0] block1_i,
  input [3:0] block1_sel,
  input block2_dig,
  input [98:0] block3_in_hi,
  input [7:0] block4_a,
  input [6:0] block4_b_hi,
  input block5_y,
  input [1:0] block7_a_hi,
  input block9_a,
  input block9_b,
  input block9_c,
  output block2_walk_left,
  output block2_digging,
  output [7:0] block6_out,
  output [15:0] block7_q,
  output [3:0] block8_q,
  output block9_out
);

  wire [15:0] block1_out;
  wire block2_walk_right;
  wire block2_aaah;
  wire block3_out_xor;
  wire [7:0] block4_s;
  wire block4_overflow;
  wire block5_z;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .e(block1_e),
    .f(block1_f),
    .g(block1_g),
    .h(block1_h),
    .i(block1_i),
    .sel(block1_sel),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .areset(reset),
    .bump_left(block1_out[0]),
    .bump_right(block1_out[0]),
    .ground(block1_out[0]),
    .dig(block2_dig),
    .walk_left(block2_walk_left),
    .walk_right(block2_walk_right),
    .aaah(block2_aaah),
    .digging(block2_digging)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_walk_right}),
    .out_and(),
    .out_or(),
    .out_xor(block3_out_xor)
  );

  ref_block4 u4 (
    .a(block4_a),
    .b({block4_b_hi, block2_aaah}),
    .s(block4_s),
    .overflow(block4_overflow)
  );

  ref_block5 u5 (
    .x(block4_overflow),
    .y(block5_y),
    .z(block5_z)
  );

  ref_block6 u6 (
    .in(block4_s),
    .out(block6_out)
  );

  ref_block7 u7 (
    .a({block7_a_hi, block3_out_xor}),
    .q(block7_q)
  );

  ref_block8 u8 (
    .clk(clk),
    .reset(reset),
    .q(block8_q)
  );

  ref_block9 u9 (
    .a(block9_a),
    .b(block9_b),
    .c(block9_c),
    .d(block5_z),
    .out(block9_out)
  );

endmodule
