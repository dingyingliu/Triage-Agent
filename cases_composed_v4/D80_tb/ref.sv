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
  assign out_xor = ones_count[1];

endmodule

module ref_block3 (
  input clk,
  input in,
  input areset,
  output out
);

  reg [1:0] cur;
  wire [1:0] nxt;

  assign nxt = {cur, in} == 3'b000 ? 2'd0 :
               {cur, in} == 3'b001 ? 2'd1 :
               {cur, in} == 3'b010 ? 2'd2 :
               {cur, in} == 3'b011 ? 2'd1 :
               {cur, in} == 3'b100 ? 2'd0 :
               {cur, in} == 3'b101 ? 2'd3 :
               {cur, in} == 3'b110 ? 2'd2 :
                                     2'd1;

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= 2'd0;
    else
      cur <= nxt;
  end

  assign out = &cur;

endmodule

module ref_block4 (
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

module ref_block5 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (a > b) ? b : a;
  wire [7:0] lo_cd = (d < c) ? d : c;
  assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;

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
  assign aaah = (mode == 2'b01);
  assign digging = (mode == 2'd2);

endmodule

module ref_block7 (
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
      3'd4: nxt = 2'd0;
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

module RefModule (
  input clk,
  input reset,
  input [2:0] block1_in,
  input [97:0] block2_in_hi,
  input [6:0] block5_a_hi,
  input [6:0] block5_b_hi,
  input [5:0] block5_c_hi,
  input [6:0] block5_d_hi,
  input block6_bump_left,
  input block6_bump_right,
  input [6:0] block8_d_hi,
  output block6_walk_right,
  output block6_aaah,
  output block6_digging,
  output [7:0] block8_q
);

  wire [1:0] block1_out;
  wire block2_out_xor;
  wire block3_out;
  wire block4_walk_left;
  wire block4_walk_right;
  wire [7:0] block5_min;
  wire block6_walk_left;
  wire block7_out;

  ref_block1 u1 (
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_out}),
    .out_and(),
    .out_or(),
    .out_xor(block2_out_xor)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .in(block2_out_xor),
    .out(block3_out)
  );

  ref_block4 u4 (
    .clk(clk),
    .areset(reset),
    .bump_left(block3_out),
    .bump_right(block2_out_xor),
    .walk_left(block4_walk_left),
    .walk_right(block4_walk_right)
  );

  ref_block5 u5 (
    .a({block5_a_hi, block4_walk_right}),
    .b({block5_b_hi, block4_walk_left}),
    .c({block5_c_hi, block1_out}),
    .d({block5_d_hi, block4_walk_left}),
    .min(block5_min)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block6_bump_left),
    .bump_right(block6_bump_right),
    .ground(block5_min[0]),
    .dig(block2_out_xor),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right),
    .aaah(block6_aaah),
    .digging(block6_digging)
  );

  ref_block7 u7 (
    .clk(clk),
    .reset(reset),
    .in(block6_walk_left),
    .out(block7_out)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .d({block8_d_hi, block7_out}),
    .q(block8_q)
  );

endmodule
