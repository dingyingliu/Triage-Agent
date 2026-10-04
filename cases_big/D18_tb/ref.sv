module ref_block1 (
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

module ref_block2 (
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

module ref_block3 (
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
      3'b011: next_state = 2'd1;
      3'b100: next_state = 2'd0;
      3'b101: next_state = 2'd3;
      3'b110: next_state = 2'd2;
      3'b111: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module ref_block4 (
  input clk,
  input areset,
  input predict_valid,
  input predict_taken,
  output logic [31:0] predict_history,

  input train_mispredicted,
  input train_taken,
  input [31:0] train_history
);

  logic [31:0] nxt;

  always_comb begin
    case ({train_mispredicted, predict_valid})
      2'b10, 2'b11: nxt = {train_history[30:0], train_taken};
      2'b01:        nxt = {predict_history[30:0], predict_taken};
      default:      nxt = predict_history;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset)
      predict_history = 32'h00000000;
    else
      predict_history <= nxt;
  end

endmodule

module ref_block5 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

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
          nd = ~dig;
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

module ref_block7 (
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

module ref_block8 (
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

module ref_block9 (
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

module ref_block10 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block11 (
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

module ref_block12 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] nxt = d & {8{~reset}};

  initial q = 8'bx;

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block13 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block14 (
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

module ref_block15 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block16 (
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

module ref_block17 (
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

module ref_block18 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block19 (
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

module ref_block20 (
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

module ref_block21 (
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

module ref_block22 (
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

module ref_block23 (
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

module ref_block24 (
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

module ref_block25 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire axb = a ^ b;

  assign sum  = axb ^ cin;
  assign cout = (a & b) | (axb & cin);

endmodule

module ref_block26 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'b00: Q <= Q;
      2'b01: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block27 (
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

module ref_block28 (
  input a,
  input b,
  input c,
  output out
);

  wire [2:0] packed_in = {a, b, c};
  reg res;

  always @* begin
    case (packed_in)
      3'b000: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign out = res;

endmodule

module ref_block29 (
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

module ref_block30 (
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

module ref_block31 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block32 (
  input [99:0] in,
  output [99:0] out
);

  genvar g;
  generate
    for (g = 0; g < 100; g = g + 1) begin : rev
      assign out[g] = in[99 - g];
    end
  endgenerate

endmodule

module ref_block33 (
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

module ref_block34 (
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

module ref_block35 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire [3:0] sel = {a, b, c, d};
  reg r;

  always @* begin
    case (sel)
      4'b0000: r = 1'b1;
      4'b0001: r = 1'b1;
      4'b0010: r = 1'b1;
      4'b0011: r = 1'b1;
      4'b0100: r = 1'b1;
      4'b0101: r = 1'b0;
      4'b0110: r = 1'b1;
      4'b0111: r = 1'b1;
      4'b1000: r = 1'b1;
      4'b1001: r = 1'b1;
      4'b1010: r = 1'b1;
      4'b1011: r = 1'b0;
      4'b1100: r = 1'b0;
      4'b1101: r = 1'b0;
      4'b1110: r = 1'b0;
      4'b1111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign out = (~c & ~b) | (~d & ~a) | (a & c & d) | (b & c & d);

endmodule

module ref_block36 (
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

module RefModule (
  input clk,
  input reset,
  input [2:0] block1_a,
  input [2:0] block1_b,
  input [508:0] block2_data_hi,
  input [31:0] block4_train_history,
  input block6_ground,
  input [6:0] block7_in_hi,
  input [7:0] block8_a,
  input [6:0] block8_b_hi,
  input [1:0] block9_a_hi,
  input block10_in1,
  input block10_in2,
  input block15_a,
  input block15_c,
  input [6:0] block19_a_hi,
  input [7:0] block19_b,
  input [6:0] block19_c_hi,
  input [6:0] block19_d_hi,
  input block20_b,
  input block21_a,
  input block21_b,
  input block21_c,
  input [6:0] block22_d_hi,
  input block25_b,
  input [1:0] block29_in_hi,
  input [5:0] block30_in_hi,
  input [1020:0] block31_in_hi,
  input [6:0] block31_sel_hi,
  input [95:0] block32_in_hi,
  input block33_bump_left,
  input block34_b,
  input block35_c,
  output block33_aaah,
  output block34_out_and,
  output block34_out_xor,
  output block34_out_nor,
  output block34_out_anotb,
  output block36_walk_left,
  output block36_walk_right,
  output block36_aaah
);

  wire [2:0] block1_out_or_bitwise;
  wire block1_out_or_logical;
  wire [5:0] block1_out_not;
  wire [511:0] block2_q;
  wire [1:0] block3_next_state;
  wire block3_out;
  wire [31:0] block4_predict_history;
  wire block5_f;
  wire block6_walk_left;
  wire block6_walk_right;
  wire block6_aaah;
  wire block6_digging;
  wire block7_done;
  wire [7:0] block8_s;
  wire block8_overflow;
  wire [15:0] block9_q;
  wire block10_out;
  wire [7:0] block11_out;
  wire [7:0] block12_q;
  wire [1:0] block13_pos;
  wire block14_z;
  wire block15_out;
  wire block16_out_assign;
  wire block16_out_always_comb;
  wire block16_out_always_ff;
  wire block17_z;
  wire [3:0] block18_q;
  wire [7:0] block19_min;
  wire block20_q;
  wire block21_out;
  wire block21_out_n;
  wire [7:0] block22_q;
  wire [7:0] block23_q;
  wire block24_out;
  wire block25_cout;
  wire block25_sum;
  wire block26_Q;
  wire block27_f;
  wire block28_out;
  wire [1:0] block29_out;
  wire [2:0] block30_pos;
  wire [3:0] block31_out;
  wire [99:0] block32_out;
  wire block33_walk_left;
  wire block33_walk_right;
  wire block33_digging;
  wire block34_out_or;
  wire block34_out_nand;
  wire block34_out_xnor;
  wire block35_out;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .out_or_bitwise(block1_out_or_bitwise),
    .out_or_logical(block1_out_or_logical),
    .out_not(block1_out_not)
  );

  ref_block2 u2 (
    .clk(clk),
    .load(block1_out_or_logical),
    .data({block2_data_hi, block1_out_or_bitwise}),
    .q(block2_q)
  );

  ref_block3 u3 (
    .in(block1_out_not[0]),
    .state(block2_q[1:0]),
    .next_state(block3_next_state),
    .out(block3_out)
  );

  ref_block4 u4 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block3_next_state[0]),
    .predict_taken(block3_out),
    .train_mispredicted(block1_out_or_bitwise[0]),
    .train_taken(block3_out),
    .train_history(block4_train_history),
    .predict_history(block4_predict_history)
  );

  ref_block5 u5 (
    .x(block4_predict_history[3:0]),
    .f(block5_f)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_f),
    .bump_right(block5_f),
    .ground(block6_ground),
    .dig(block1_out_or_bitwise[0]),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right),
    .aaah(block6_aaah),
    .digging(block6_digging)
  );

  ref_block7 u7 (
    .clk(clk),
    .reset(reset),
    .in({block7_in_hi, block6_aaah}),
    .done(block7_done)
  );

  ref_block8 u8 (
    .a(block8_a),
    .b({block8_b_hi, block6_walk_right}),
    .s(block8_s),
    .overflow(block8_overflow)
  );

  ref_block9 u9 (
    .a({block9_a_hi, block6_digging}),
    .q(block9_q)
  );

  ref_block10 u10 (
    .in1(block10_in1),
    .in2(block10_in2),
    .in3(block9_q[0]),
    .out(block10_out)
  );

  ref_block11 u11 (
    .in(block8_s),
    .out(block11_out)
  );

  ref_block12 u12 (
    .clk(clk),
    .reset(reset),
    .d(block11_out),
    .q(block12_q)
  );

  ref_block13 u13 (
    .in(block12_q[3:0]),
    .pos(block13_pos)
  );

  ref_block14 u14 (
    .clk(clk),
    .x(block13_pos[0]),
    .z(block14_z)
  );

  ref_block15 u15 (
    .a(block15_a),
    .b(block8_overflow),
    .c(block15_c),
    .d(block14_z),
    .out(block15_out)
  );

  ref_block16 u16 (
    .clk(clk),
    .a(block10_out),
    .b(block6_walk_left),
    .out_assign(block16_out_assign),
    .out_always_comb(block16_out_always_comb),
    .out_always_ff(block16_out_always_ff)
  );

  ref_block17 u17 (
    .x(block7_done),
    .y(block15_out),
    .z(block17_z)
  );

  ref_block18 u18 (
    .clk(clk),
    .reset(reset),
    .q(block18_q)
  );

  ref_block19 u19 (
    .a({block19_a_hi, block16_out_assign}),
    .b(block19_b),
    .c({block19_c_hi, block16_out_always_ff}),
    .d({block19_d_hi, block16_out_always_comb}),
    .min(block19_min)
  );

  ref_block20 u20 (
    .a(block18_q[0]),
    .b(block20_b),
    .c(block19_min[0]),
    .d(block17_z),
    .q(block20_q)
  );

  ref_block21 u21 (
    .a(block21_a),
    .b(block21_b),
    .c(block21_c),
    .d(block20_q),
    .out(block21_out),
    .out_n(block21_out_n)
  );

  ref_block22 u22 (
    .clk(clk),
    .areset(reset),
    .d({block22_d_hi, block21_out}),
    .q(block22_q)
  );

  ref_block23 u23 (
    .clk(clk),
    .reset(reset),
    .d(block22_q),
    .q(block23_q)
  );

  ref_block24 u24 (
    .clk(clk),
    .reset(reset),
    .in(block23_q[0]),
    .out(block24_out)
  );

  ref_block25 u25 (
    .a(block21_out_n),
    .b(block25_b),
    .cin(block24_out),
    .cout(block25_cout),
    .sum(block25_sum)
  );

  ref_block26 u26 (
    .clk(clk),
    .j(block25_cout),
    .k(block25_sum),
    .Q(block26_Q)
  );

  ref_block27 u27 (
    .x3(block26_Q),
    .x2(block6_walk_left),
    .x1(block6_aaah),
    .f(block27_f)
  );

  ref_block28 u28 (
    .a(block27_f),
    .b(block24_out),
    .c(block1_out_not[0]),
    .out(block28_out)
  );

  ref_block29 u29 (
    .in({block29_in_hi, block28_out}),
    .out(block29_out)
  );

  ref_block30 u30 (
    .in({block30_in_hi, block29_out}),
    .pos(block30_pos)
  );

  ref_block31 u31 (
    .in({block31_in_hi, block30_pos}),
    .sel({block31_sel_hi, block28_out}),
    .out(block31_out)
  );

  ref_block32 u32 (
    .in({block32_in_hi, block31_out}),
    .out(block32_out)
  );

  ref_block33 u33 (
    .clk(clk),
    .areset(reset),
    .bump_left(block33_bump_left),
    .bump_right(block32_out[0]),
    .ground(block16_out_always_ff),
    .dig(block16_out_assign),
    .walk_left(block33_walk_left),
    .walk_right(block33_walk_right),
    .aaah(block33_aaah),
    .digging(block33_digging)
  );

  ref_block34 u34 (
    .a(block33_walk_right),
    .b(block34_b),
    .out_and(block34_out_and),
    .out_or(block34_out_or),
    .out_xor(block34_out_xor),
    .out_nand(block34_out_nand),
    .out_nor(block34_out_nor),
    .out_xnor(block34_out_xnor),
    .out_anotb(block34_out_anotb)
  );

  ref_block35 u35 (
    .a(block33_walk_left),
    .b(block34_out_nand),
    .c(block35_c),
    .d(block34_out_xnor),
    .out(block35_out)
  );

  ref_block36 u36 (
    .clk(clk),
    .areset(reset),
    .bump_left(block34_out_or),
    .bump_right(block35_out),
    .ground(block33_digging),
    .walk_left(block36_walk_left),
    .walk_right(block36_walk_right),
    .aaah(block36_aaah)
  );

endmodule
