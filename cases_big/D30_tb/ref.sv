module ref_block1 (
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

module ref_block2 (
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

module ref_block3 (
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

module ref_block4 (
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

module ref_block5 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'b11) & (hi_pair == 2'b11);
  assign out_or  = (lo_pair != 2'b00) | (hi_pair != 2'b00);
  assign out_xor = (lo_pair[0] ^ lo_pair[1]) ^ (hi_pair[0] ^ hi_pair[1]);

endmodule

module ref_block6 (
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

module ref_block7 (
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
  assign digging = (mode == 2'd2);

endmodule

module ref_block9 (
  input clk,
  input in,
  input reset,
  output out
);

  reg [1:0] cur = 2'd0;
  reg [1:0] nxt;

  always @* begin
    case ({cur, in})
      3'd0: nxt = 2'd0;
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

module ref_block10 (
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

module ref_block11 (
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

module ref_block12 (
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

module ref_block13 (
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

module ref_block14 (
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

module ref_block15 (
  input [254:0] in,
  output [7:0] out
);

  function automatic [7:0] cnt8(input [7:0] v);
    integer k;
    begin
      cnt8 = 8'd0;
      for (k = 0; k < 8; k = k + 1)
        cnt8 = cnt8 + {7'd0, v[k]};
    end
  endfunction

  wire [255:0] padded = {1'b0, in};
  wire [7:0] part [0:31];

  genvar g;
  generate
    for (g = 0; g < 32; g = g + 1) begin : gen_part
      assign part[g] = cnt8(padded[g*8 +: 8]);
    end
  endgenerate

  reg [7:0] total;
  integer j;
  always @* begin
    total = 8'd0;
    for (j = 0; j < 32; j = j + 1)
      total = total + part[j];
  end

  assign out = total;

endmodule

module ref_block16 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block17 (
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

module ref_block18 (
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

module ref_block19 (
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

module ref_block20 (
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
      4'd0: r = 1'b1;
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

module ref_block21 (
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

module ref_block22 (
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

module ref_block23 (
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
      2'b00, 2'b10: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule

module ref_block24 (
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

module ref_block25 (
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

module ref_block26 (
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

module ref_block27 (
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

module ref_block28 (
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

module RefModule (
  input clk,
  input reset,
  input [7:0] block1_d,
  input [6:0] block3_d_hi,
  input block4_a,
  input [2:0] block5_in_hi,
  input block6_a,
  input [14:0] block7_a_hi,
  input [15:0] block7_b,
  input [14:0] block7_c_hi,
  input [14:0] block7_d_hi,
  input [14:0] block7_e_hi,
  input [14:0] block7_f_hi,
  input [14:0] block7_g_hi,
  input [14:0] block7_h_hi,
  input [15:0] block7_i,
  input [2:0] block7_sel_hi,
  input block8_ground,
  input block10_ground,
  input [1:0] block11_in_hi,
  input [30:0] block13_in_hi,
  input [222:0] block15_in_hi,
  input block16_in2,
  input block16_in3,
  input block17_a,
  input block17_b,
  input [511:0] block18_data,
  input block19_a,
  input [6:0] block21_d_hi,
  input block23_b,
  input block24_p1a,
  input block24_p1d,
  input block24_p1e,
  input block24_p1f,
  input block24_p2c,
  input [6:0] block25_in_hi,
  input [98:0] block26_in_hi,
  input [96:0] block27_in_hi,
  input block28_bump_left,
  output [99:0] block27_out_both,
  output [99:0] block27_out_any,
  output [99:0] block27_out_different,
  output block28_walk_left,
  output block28_walk_right
);

  wire [7:0] block1_q;
  wire block2_out;
  wire [7:0] block3_q;
  wire block4_q;
  wire block4_state;
  wire block5_out_and;
  wire block5_out_or;
  wire block5_out_xor;
  wire block6_out;
  wire block6_out_n;
  wire [15:0] block7_out;
  wire block8_walk_left;
  wire block8_walk_right;
  wire block8_aaah;
  wire block8_digging;
  wire block9_out;
  wire block10_walk_left;
  wire block10_walk_right;
  wire block10_aaah;
  wire block10_digging;
  wire [1:0] block11_out;
  wire block12_z;
  wire [31:0] block13_out;
  wire block14_Q;
  wire [7:0] block15_out;
  wire block16_out;
  wire block17_cout;
  wire block17_sum;
  wire [511:0] block18_q;
  wire block19_out_assign;
  wire block19_out_alwaysblock;
  wire block20_out;
  wire [7:0] block21_q;
  wire [7:0] block22_out;
  wire block23_out_assign;
  wire block23_out_always_comb;
  wire block23_out_always_ff;
  wire block24_p1y;
  wire block24_p2y;
  wire [2:0] block25_pos;
  wire [99:0] block26_out;

  ref_block1 u1 (
    .clk(clk),
    .reset(reset),
    .d(block1_d),
    .q(block1_q)
  );

  ref_block2 u2 (
    .clk(clk),
    .areset(reset),
    .in(block1_q[0]),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .reset(reset),
    .d({block3_d_hi, block2_out}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .clk(clk),
    .a(block4_a),
    .b(block3_q[0]),
    .q(block4_q),
    .state(block4_state)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block4_q}),
    .out_and(block5_out_and),
    .out_or(block5_out_or),
    .out_xor(block5_out_xor)
  );

  ref_block6 u6 (
    .a(block6_a),
    .b(block5_out_and),
    .c(block5_out_xor),
    .d(block5_out_or),
    .out(block6_out),
    .out_n(block6_out_n)
  );

  ref_block7 u7 (
    .a({block7_a_hi, block6_out}),
    .b(block7_b),
    .c({block7_c_hi, block6_out_n}),
    .d({block7_d_hi, block4_state}),
    .e({block7_e_hi, block5_out_or}),
    .f({block7_f_hi, block6_out_n}),
    .g({block7_g_hi, block6_out}),
    .h({block7_h_hi, block2_out}),
    .i(block7_i),
    .sel({block7_sel_hi, block5_out_xor}),
    .out(block7_out)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .bump_left(block7_out[0]),
    .bump_right(block4_state),
    .ground(block8_ground),
    .dig(block4_state),
    .walk_left(block8_walk_left),
    .walk_right(block8_walk_right),
    .aaah(block8_aaah),
    .digging(block8_digging)
  );

  ref_block9 u9 (
    .clk(clk),
    .reset(reset),
    .in(block8_walk_left),
    .out(block9_out)
  );

  ref_block10 u10 (
    .clk(clk),
    .areset(reset),
    .bump_left(block8_walk_right),
    .bump_right(block8_digging),
    .ground(block10_ground),
    .dig(block8_aaah),
    .walk_left(block10_walk_left),
    .walk_right(block10_walk_right),
    .aaah(block10_aaah),
    .digging(block10_digging)
  );

  ref_block11 u11 (
    .in({block11_in_hi, block10_walk_left}),
    .out(block11_out)
  );

  ref_block12 u12 (
    .clk(clk),
    .x(block11_out[0]),
    .z(block12_z)
  );

  ref_block13 u13 (
    .in({block13_in_hi, block10_digging}),
    .out(block13_out)
  );

  ref_block14 u14 (
    .clk(clk),
    .j(block10_aaah),
    .k(block10_walk_right),
    .Q(block14_Q)
  );

  ref_block15 u15 (
    .in({block15_in_hi, block13_out}),
    .out(block15_out)
  );

  ref_block16 u16 (
    .in1(block9_out),
    .in2(block16_in2),
    .in3(block16_in3),
    .out(block16_out)
  );

  ref_block17 u17 (
    .a(block17_a),
    .b(block17_b),
    .cin(block16_out),
    .cout(block17_cout),
    .sum(block17_sum)
  );

  ref_block18 u18 (
    .clk(clk),
    .load(block17_sum),
    .data(block18_data),
    .q(block18_q)
  );

  ref_block19 u19 (
    .a(block19_a),
    .b(block12_z),
    .out_assign(block19_out_assign),
    .out_alwaysblock(block19_out_alwaysblock)
  );

  ref_block20 u20 (
    .a(block14_Q),
    .b(block15_out[0]),
    .c(block19_out_assign),
    .d(block17_cout),
    .out(block20_out)
  );

  ref_block21 u21 (
    .clk(clk),
    .areset(reset),
    .d({block21_d_hi, block20_out}),
    .q(block21_q)
  );

  ref_block22 u22 (
    .in(block21_q),
    .out(block22_out)
  );

  ref_block23 u23 (
    .clk(clk),
    .a(block22_out[0]),
    .b(block23_b),
    .out_assign(block23_out_assign),
    .out_always_comb(block23_out_always_comb),
    .out_always_ff(block23_out_always_ff)
  );

  ref_block24 u24 (
    .p1a(block24_p1a),
    .p1b(block23_out_always_ff),
    .p1c(block23_out_assign),
    .p1d(block24_p1d),
    .p1e(block24_p1e),
    .p1f(block24_p1f),
    .p2a(block19_out_alwaysblock),
    .p2b(block23_out_always_comb),
    .p2c(block24_p2c),
    .p2d(block18_q[0]),
    .p1y(block24_p1y),
    .p2y(block24_p2y)
  );

  ref_block25 u25 (
    .in({block25_in_hi, block24_p2y}),
    .pos(block25_pos)
  );

  ref_block26 u26 (
    .in({block26_in_hi, block24_p1y}),
    .out(block26_out)
  );

  ref_block27 u27 (
    .in({block27_in_hi, block25_pos}),
    .out_both(block27_out_both),
    .out_any(block27_out_any),
    .out_different(block27_out_different)
  );

  ref_block28 u28 (
    .clk(clk),
    .areset(reset),
    .bump_left(block28_bump_left),
    .bump_right(block26_out[0]),
    .walk_left(block28_walk_left),
    .walk_right(block28_walk_right)
  );

endmodule
