module ref_block1 (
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

module ref_block2 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block3 (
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
  assign walk_right = ~fall & dir;
  assign aaah = fall;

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
    if (reset) oh <= 4'b0001;
    else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
  end

  assign done = oh[3];

endmodule

module ref_block6 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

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

module ref_block8 (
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

module ref_block9 (
  input clk,
  input x,
  output z
);

  reg xr = 1'b0;
  reg ar = 1'b0;
  reg orr = 1'b0;

  wire nxt_x  = xr ^ x;
  wire nxt_a  = x & ~ar;
  wire nxt_o  = x | ~orr;

  always @(posedge clk) begin
    xr  <= nxt_x;
    ar  <= nxt_a;
    orr <= nxt_o;
  end

  assign z = ~(xr | ar | orr);

endmodule

module ref_block10 (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  reg mem;
  wire nxt;

  assign nxt = (a & b) | (mem & (a | b));

  always @(posedge clk) begin
    mem <= nxt;
  end

  assign q = a ^ b ^ mem;
  assign state = mem;

endmodule

module ref_block11 (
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
      dir <= 1'b1;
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

module RefModule (
  input clk,
  input reset,
  input [2:0] block1_a,
  input block3_bump_right,
  input [510:0] block4_data_hi,
  input [6:0] block5_in_hi,
  input [2:0] block6_x_hi,
  input [98:0] block7_in_hi,
  input block10_b,
  input block11_bump_left,
  output [7:0] block8_q,
  output block10_state,
  output block11_walk_left,
  output block11_walk_right,
  output block11_aaah,
  output block11_digging
);

  wire [15:0] block1_q;
  wire [1:0] block2_pos;
  wire block3_walk_left;
  wire block3_walk_right;
  wire block3_aaah;
  wire [511:0] block4_q;
  wire block5_done;
  wire block6_f;
  wire [99:0] block7_out_both;
  wire [99:0] block7_out_any;
  wire [99:0] block7_out_different;
  wire block9_z;
  wire block10_q;

  ref_block1 u1 (
    .a(block1_a),
    .q(block1_q)
  );

  ref_block2 u2 (
    .in(block1_q[3:0]),
    .pos(block2_pos)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .bump_left(block2_pos[0]),
    .bump_right(block3_bump_right),
    .ground(block2_pos[0]),
    .walk_left(block3_walk_left),
    .walk_right(block3_walk_right),
    .aaah(block3_aaah)
  );

  ref_block4 u4 (
    .clk(clk),
    .load(block3_walk_right),
    .data({block4_data_hi, block3_walk_left}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .in({block5_in_hi, block3_aaah}),
    .done(block5_done)
  );

  ref_block6 u6 (
    .x({block6_x_hi, block5_done}),
    .f(block6_f)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_f}),
    .out_both(block7_out_both),
    .out_any(block7_out_any),
    .out_different(block7_out_different)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .d(block7_out_both[7:0]),
    .q(block8_q)
  );

  ref_block9 u9 (
    .clk(clk),
    .x(block4_q[0]),
    .z(block9_z)
  );

  ref_block10 u10 (
    .clk(clk),
    .a(block9_z),
    .b(block10_b),
    .q(block10_q),
    .state(block10_state)
  );

  ref_block11 u11 (
    .clk(clk),
    .areset(reset),
    .bump_left(block11_bump_left),
    .bump_right(block7_out_any[0]),
    .ground(block7_out_different[0]),
    .dig(block10_q),
    .walk_left(block11_walk_left),
    .walk_right(block11_walk_right),
    .aaah(block11_aaah),
    .digging(block11_digging)
  );

endmodule
