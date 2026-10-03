module ref_block1 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] lft = {1'b0, q[511:1]};
  wire [511:0] rgt = {q[510:0], 1'b0};
  wire [511:0] nxt = ~((lft & q & rgt) | (~rgt & ~q));

  always @(posedge clk) begin
    q <= load ? data : nxt;
  end

endmodule

module ref_block2 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block3 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block4 (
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

module ref_block5 (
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
    nd = ground;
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

module ref_block6 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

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
      if (g == 0) begin : bottom
        assign out_any[g] = 1'b0;
      end else begin : others
        assign out_any[g] = in[g] | in[g-1];
      end
      assign out_different[g] = in[g] ^ up_shift[g];
    end
  endgenerate

endmodule

module RefModule (
  input clk,
  input reset,
  input block1_load,
  input [511:0] block1_data,
  input [1:0] block2_B,
  input [1023:0] block3_in,
  input [6:0] block3_sel_hi,
  input [11:0] block4_a_hi,
  input [11:0] block4_b_hi,
  input [14:0] block4_d_hi,
  input [15:0] block4_f,
  input [15:0] block4_g,
  input [14:0] block4_i_hi,
  input [3:0] block4_sel,
  input block5_bump_left,
  input block5_ground,
  input [95:0] block7_in_hi,
  output block5_walk_left,
  output block5_walk_right,
  output block5_aaah,
  output block5_digging,
  output [99:0] block7_out_both,
  output [99:0] block7_out_any,
  output [99:0] block7_out_different
);

  wire [511:0] block1_q;
  wire block2_z;
  wire [3:0] block3_out;
  wire [15:0] block4_out;
  wire [3:0] block6_q;

  ref_block1 u1 (
    .clk(clk),
    .load(block1_load),
    .data(block1_data),
    .q(block1_q)
  );

  ref_block2 u2 (
    .A(block1_q[1:0]),
    .B(block2_B),
    .z(block2_z)
  );

  ref_block3 u3 (
    .in(block3_in),
    .sel({block3_sel_hi, block2_z}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .a({block4_a_hi, block3_out}),
    .b({block4_b_hi, block3_out}),
    .c(block1_q[15:0]),
    .d({block4_d_hi, block2_z}),
    .e(block1_q[15:0]),
    .f(block4_f),
    .g(block4_g),
    .h(block1_q[15:0]),
    .i({block4_i_hi, block2_z}),
    .sel(block4_sel),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_bump_left),
    .bump_right(block4_out[0]),
    .ground(block5_ground),
    .dig(block1_q[0]),
    .walk_left(block5_walk_left),
    .walk_right(block5_walk_right),
    .aaah(block5_aaah),
    .digging(block5_digging)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .q(block6_q)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_q}),
    .out_both(block7_out_both),
    .out_any(block7_out_any),
    .out_different(block7_out_different)
  );

endmodule
