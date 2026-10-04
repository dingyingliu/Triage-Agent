module ref_block1 (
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

module ref_block2 (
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

module ref_block3 (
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
  assign pick[6] = 4'b0;
  assign pick[7] = 4'b0;

  assign out = pick[sel];

endmodule

module ref_block6 (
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

module ref_block7 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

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
      2'b01, 2'b10: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule

module ref_block10 (
  input x3,
  input x2,
  input x1,
  output f
);

  wire [2:0] sel = {x3, x2, x1};
  reg r;

  always @* begin
    case (sel)
      3'b010, 3'b011, 3'b101, 3'd7: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign f = r;

endmodule

module ref_block11 (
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

module ref_block12 (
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

module ref_block13 (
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

module ref_block14 (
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

module ref_block15 (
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

module ref_block16 (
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

module ref_block17 (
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

module ref_block18 (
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

module ref_block19 (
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

module ref_block20 (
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
      facing_right <= bump_right ^ flip;
  end

  assign walk_right = facing_right;
  assign walk_left = ~facing_right;

endmodule

module ref_block21 (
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

module ref_block22 (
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

module ref_block23 (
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

module ref_block24 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = b ^ a ^ c ^ d;
endmodule

module RefModule (
  input clk,
  input reset,
  input block1_in,
  input block3_bump_left,
  input block3_ground,
  input block4_b,
  input [1:0] block5_sel_hi,
  input [2:0] block5_data0_hi,
  input [3:0] block5_data1,
  input [2:0] block5_data2_hi,
  input [2:0] block5_data3_hi,
  input [2:0] block5_data4_hi,
  input [2:0] block5_data5_hi,
  input [27:0] block6_in_hi,
  input block10_x3,
  input [1:0] block12_in_hi,
  input [6:0] block13_d_hi,
  input [7:0] block14_a,
  input block15_ground,
  input block16_a,
  input [14:0] block17_a_hi,
  input [15:0] block17_b,
  input [14:0] block17_c_hi,
  input [14:0] block17_d_hi,
  input [14:0] block17_e_hi,
  input [14:0] block17_f_hi,
  input [13:0] block17_g_hi,
  input [14:0] block17_h_hi,
  input [15:0] block17_i,
  input [2:0] block17_sel_hi,
  input block18_p1b,
  input block18_p1c,
  input block18_p2a,
  input block18_p2d,
  input block19_b,
  input block19_e,
  input [2:0] block21_in_hi,
  input block22_bump_right,
  input [253:0] block23_in_hi,
  input block24_c,
  output block21_out_xor,
  output block22_aaah,
  output block24_out
);

  wire block1_out;
  wire block2_z;
  wire block3_walk_left;
  wire block3_walk_right;
  wire block3_aaah;
  wire block3_digging;
  wire block4_q;
  wire block4_state;
  wire [3:0] block5_out;
  wire [31:0] block6_out;
  wire [1:0] block7_pos;
  wire [3:0] block8_q;
  wire block9_out_assign;
  wire block9_out_always_comb;
  wire block9_out_always_ff;
  wire block10_f;
  wire block11_cout;
  wire block11_sum;
  wire [1:0] block12_out;
  wire [7:0] block13_q;
  wire [7:0] block14_s;
  wire block14_overflow;
  wire block15_walk_left;
  wire block15_walk_right;
  wire block15_aaah;
  wire block15_digging;
  wire block16_out_assign;
  wire block16_out_alwaysblock;
  wire [15:0] block17_out;
  wire block18_p1y;
  wire block18_p2y;
  wire [24:0] block19_out;
  wire block20_walk_left;
  wire block20_walk_right;
  wire block21_out_and;
  wire block21_out_or;
  wire block22_walk_left;
  wire block22_walk_right;
  wire [7:0] block23_out;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .x(block1_out),
    .z(block2_z)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .bump_left(block3_bump_left),
    .bump_right(block2_z),
    .ground(block3_ground),
    .dig(block1_out),
    .walk_left(block3_walk_left),
    .walk_right(block3_walk_right),
    .aaah(block3_aaah),
    .digging(block3_digging)
  );

  ref_block4 u4 (
    .clk(clk),
    .a(block3_walk_left),
    .b(block4_b),
    .q(block4_q),
    .state(block4_state)
  );

  ref_block5 u5 (
    .sel({block5_sel_hi, block3_walk_right}),
    .data0({block5_data0_hi, block3_digging}),
    .data1(block5_data1),
    .data2({block5_data2_hi, block4_state}),
    .data3({block5_data3_hi, block4_q}),
    .data4({block5_data4_hi, block3_aaah}),
    .data5({block5_data5_hi, block4_q}),
    .out(block5_out)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_out}),
    .out(block6_out)
  );

  ref_block7 u7 (
    .in(block6_out[3:0]),
    .pos(block7_pos)
  );

  ref_block8 u8 (
    .clk(clk),
    .reset(reset),
    .q(block8_q)
  );

  ref_block9 u9 (
    .clk(clk),
    .a(block8_q[0]),
    .b(block7_pos[0]),
    .out_assign(block9_out_assign),
    .out_always_comb(block9_out_always_comb),
    .out_always_ff(block9_out_always_ff)
  );

  ref_block10 u10 (
    .x3(block10_x3),
    .x2(block9_out_always_comb),
    .x1(block9_out_always_ff),
    .f(block10_f)
  );

  ref_block11 u11 (
    .a(block9_out_assign),
    .b(block10_f),
    .cin(block7_pos[0]),
    .cout(block11_cout),
    .sum(block11_sum)
  );

  ref_block12 u12 (
    .in({block12_in_hi, block11_cout}),
    .out(block12_out)
  );

  ref_block13 u13 (
    .clk(clk),
    .reset(reset),
    .d({block13_d_hi, block11_sum}),
    .q(block13_q)
  );

  ref_block14 u14 (
    .a(block14_a),
    .b(block13_q),
    .s(block14_s),
    .overflow(block14_overflow)
  );

  ref_block15 u15 (
    .clk(clk),
    .areset(reset),
    .bump_left(block14_overflow),
    .bump_right(block12_out[0]),
    .ground(block15_ground),
    .dig(block14_s[0]),
    .walk_left(block15_walk_left),
    .walk_right(block15_walk_right),
    .aaah(block15_aaah),
    .digging(block15_digging)
  );

  ref_block16 u16 (
    .a(block16_a),
    .b(block15_walk_right),
    .out_assign(block16_out_assign),
    .out_alwaysblock(block16_out_alwaysblock)
  );

  ref_block17 u17 (
    .a({block17_a_hi, block16_out_alwaysblock}),
    .b(block17_b),
    .c({block17_c_hi, block16_out_assign}),
    .d({block17_d_hi, block15_digging}),
    .e({block17_e_hi, block15_walk_left}),
    .f({block17_f_hi, block15_aaah}),
    .g({block17_g_hi, block7_pos}),
    .h({block17_h_hi, block11_cout}),
    .i(block17_i),
    .sel({block17_sel_hi, block9_out_always_comb}),
    .out(block17_out)
  );

  ref_block18 u18 (
    .p1a(block17_out[0]),
    .p1b(block18_p1b),
    .p1c(block18_p1c),
    .p1d(block14_s[0]),
    .p1e(block3_walk_left),
    .p1f(block13_q[0]),
    .p2a(block18_p2a),
    .p2b(block13_q[0]),
    .p2c(block15_digging),
    .p2d(block18_p2d),
    .p1y(block18_p1y),
    .p2y(block18_p2y)
  );

  ref_block19 u19 (
    .a(block18_p2y),
    .b(block19_b),
    .c(block18_p1y),
    .d(block13_q[0]),
    .e(block19_e),
    .out(block19_out)
  );

  ref_block20 u20 (
    .clk(clk),
    .areset(reset),
    .bump_left(block19_out[0]),
    .bump_right(block15_digging),
    .walk_left(block20_walk_left),
    .walk_right(block20_walk_right)
  );

  ref_block21 u21 (
    .in({block21_in_hi, block20_walk_right}),
    .out_and(block21_out_and),
    .out_or(block21_out_or),
    .out_xor(block21_out_xor)
  );

  ref_block22 u22 (
    .clk(clk),
    .areset(reset),
    .bump_left(block20_walk_left),
    .bump_right(block22_bump_right),
    .ground(block21_out_or),
    .walk_left(block22_walk_left),
    .walk_right(block22_walk_right),
    .aaah(block22_aaah)
  );

  ref_block23 u23 (
    .in({block23_in_hi, block22_walk_right}),
    .out(block23_out)
  );

  ref_block24 u24 (
    .a(block21_out_and),
    .b(block23_out[0]),
    .c(block24_c),
    .d(block22_walk_left),
    .out(block24_out)
  );

endmodule
