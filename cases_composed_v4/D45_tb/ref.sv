module ref_block1 (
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

module ref_block2 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] nxt = reset ? 8'b00110100 : d;

  always @(negedge clk) begin
    q <= nxt;
  end

endmodule

module ref_block3 (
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

module ref_block4 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter A=0, B=1, C=2, D=3;

  always @* begin
    case ({state, in})
      3'b000: next_state = 2'd0;
      3'b001: next_state = 2'd1;
      3'b010: next_state = 2'd2;
      3'b011: next_state = 2'd2;
      3'b100: next_state = 2'd0;
      3'b101: next_state = 2'd3;
      3'b110: next_state = 2'd2;
      3'b111: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module ref_block5 (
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

module ref_block6 (
  input x3,
  input x2,
  input x1,
  output f
);

  wire [2:0] sel = {x3, x2, x1};
  reg r;

  always @* begin
    case (sel)
      3'd2, 3'b011, 3'b101, 3'b111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign f = r;

endmodule

module ref_block7 (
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

module ref_block8 (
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
  assign digging = (mode == 2'b10);

endmodule

module RefModule (
  input clk,
  input reset,
  input [99:0] block1_in,
  input block3_b,
  input block3_c,
  input block3_d,
  input block5_b,
  input block6_x2,
  input block7_b,
  output block8_walk_left,
  output block8_walk_right,
  output block8_aaah,
  output block8_digging
);

  wire [99:0] block1_out_both;
  wire [99:0] block1_out_any;
  wire [99:0] block1_out_different;
  wire [7:0] block2_q;
  wire [24:0] block3_out;
  wire [1:0] block4_next_state;
  wire block4_out;
  wire block5_out_assign;
  wire block5_out_alwaysblock;
  wire block6_f;
  wire block7_q;
  wire block7_state;

  ref_block1 u1 (
    .in(block1_in),
    .out_both(block1_out_both),
    .out_any(block1_out_any),
    .out_different(block1_out_different)
  );

  ref_block2 u2 (
    .clk(clk),
    .reset(reset),
    .d(block1_out_both[7:0]),
    .q(block2_q)
  );

  ref_block3 u3 (
    .a(block1_out_any[0]),
    .b(block3_b),
    .c(block3_c),
    .d(block3_d),
    .e(block1_out_different[0]),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in(block2_q[0]),
    .state(block3_out[1:0]),
    .next_state(block4_next_state),
    .out(block4_out)
  );

  ref_block5 u5 (
    .a(block4_out),
    .b(block5_b),
    .out_assign(block5_out_assign),
    .out_alwaysblock(block5_out_alwaysblock)
  );

  ref_block6 u6 (
    .x3(block4_next_state[0]),
    .x2(block6_x2),
    .x1(block5_out_alwaysblock),
    .f(block6_f)
  );

  ref_block7 u7 (
    .clk(clk),
    .a(block6_f),
    .b(block7_b),
    .q(block7_q),
    .state(block7_state)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .bump_left(block7_state),
    .bump_right(block7_q),
    .ground(block5_out_assign),
    .dig(block4_next_state[0]),
    .walk_left(block8_walk_left),
    .walk_right(block8_walk_right),
    .aaah(block8_aaah),
    .digging(block8_digging)
  );

endmodule
