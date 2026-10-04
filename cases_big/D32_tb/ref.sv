module ref_block1 (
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

module ref_block2 (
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

module ref_block3 (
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
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] nxt = d & {8{~reset}};

  initial q = 8'bx;

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block6 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block7 (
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

module ref_block8 (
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
      3'b000: nxt = 2'd0;
      3'd1: nxt = 2'd1;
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
      2'b10: r = 7'b0_1_1_1_0_0_1;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule

module ref_block11 (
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

module ref_block12 (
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

module ref_block13 (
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

module ref_block14 (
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

module ref_block15 (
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

module ref_block16 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'b0001);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block17 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block18 (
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

module ref_block19 (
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

module ref_block20 (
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

module ref_block21 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block22 (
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

module ref_block23 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block24 (
  input [7:0] code,
  output [3:0] out,
  output valid
);

  reg [4:0] res;

  assign {valid, out} = res;

  always @(*) begin
    case (code)
      8'h45:   res = 5'b1_0000;
      8'h16:   res = 5'b1_0001;
      8'h1e:   res = 5'b1_0010;
      8'h26:   res = 5'b1_0011;
      8'h25:   res = 5'b1_0100;
      8'h2e:   res = 5'b1_0101;
      8'h36:   res = 5'b1_0110;
      8'h3d:   res = 5'b1_0111;
      8'h3e:   res = 5'b1_1000;
      8'h46:   res = 5'b1_1001;
      default: res = 5'b0_0000;
    endcase
  end

endmodule

module ref_block25 (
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

module ref_block26 (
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
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block29 (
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
      predict_history = 32'd0;
    else
      predict_history <= nxt;
  end

endmodule

module ref_block30 (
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

module ref_block31 (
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

module ref_block32 (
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

module ref_block33 (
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

module ref_block34 (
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

module ref_block35 (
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

module ref_block36 (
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
  input [7:0] block1_in,
  input [253:0] block3_in_hi,
  input [510:0] block4_data_hi,
  input [1015:0] block6_in_hi,
  input [7:0] block6_sel,
  input [98:0] block11_in_hi,
  input [7:0] block12_a,
  input [6:0] block12_b_hi,
  input [6:0] block12_c_hi,
  input [7:0] block12_d,
  input [2:0] block14_in_hi,
  input [1:0] block15_sel_hi,
  input [2:0] block15_data0_hi,
  input [2:0] block15_data1_hi,
  input [2:0] block15_data2_hi,
  input [2:0] block15_data3_hi,
  input [3:0] block15_data4,
  input [2:0] block21_in_hi,
  input [13:0] block22_a_hi,
  input [11:0] block22_b_hi,
  input [15:0] block22_c,
  input [14:0] block22_d_hi,
  input [14:0] block22_e_hi,
  input [14:0] block22_f_hi,
  input [15:0] block22_g,
  input [15:0] block22_h,
  input [15:0] block22_i,
  input [2:0] block22_sel_hi,
  input block23_in3,
  input [6:0] block24_code_hi,
  input [6:0] block25_a_hi,
  input [3:0] block25_b_hi,
  input block26_p1b,
  input block26_p1d,
  input block26_p2c,
  input [98:0] block27_in_hi,
  input block28_B_hi,
  input block29_predict_valid,
  input [31:0] block29_train_history,
  input block31_bump_left,
  input [98:0] block32_in_hi,
  input block34_load,
  input [510:0] block34_data_hi,
  input block36_bump_left,
  output block31_aaah,
  output block36_walk_left,
  output block36_walk_right
);

  wire [2:0] block1_pos;
  wire block2_out_assign;
  wire block2_out_alwaysblock;
  wire [7:0] block3_out;
  wire [511:0] block4_q;
  wire [7:0] block5_q;
  wire [3:0] block6_out;
  wire block7_out;
  wire block8_z;
  wire block9_out;
  wire block10_out_and;
  wire block10_out_or;
  wire block10_out_xor;
  wire block10_out_nand;
  wire block10_out_nor;
  wire block10_out_xnor;
  wire block10_out_anotb;
  wire [99:0] block11_out;
  wire [7:0] block12_min;
  wire block13_cout;
  wire block13_sum;
  wire block14_out_and;
  wire block14_out_or;
  wire block14_out_xor;
  wire [3:0] block15_out;
  wire [3:0] block16_q;
  wire block17_f;
  wire block18_walk_left;
  wire block18_walk_right;
  wire block18_aaah;
  wire block18_digging;
  wire block19_Q;
  wire block20_q;
  wire [1:0] block21_pos;
  wire [15:0] block22_out;
  wire block23_out;
  wire [3:0] block24_out;
  wire block24_valid;
  wire [7:0] block25_s;
  wire block25_overflow;
  wire block26_p1y;
  wire block26_p2y;
  wire [99:0] block27_out_both;
  wire [99:0] block27_out_any;
  wire [99:0] block27_out_different;
  wire block28_z;
  wire [31:0] block29_predict_history;
  wire block30_f;
  wire block31_walk_left;
  wire block31_walk_right;
  wire block32_out_xor;
  wire block33_z;
  wire [511:0] block34_q;
  wire [15:0] block35_q;

  ref_block1 u1 (
    .in(block1_in),
    .pos(block1_pos)
  );

  ref_block2 u2 (
    .a(block1_pos[0]),
    .b(block1_pos[0]),
    .out_assign(block2_out_assign),
    .out_alwaysblock(block2_out_alwaysblock)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out_alwaysblock}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .clk(clk),
    .load(block3_out[0]),
    .data({block4_data_hi, block2_out_assign}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .d(block4_q[7:0]),
    .q(block5_q)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_q}),
    .sel(block6_sel),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .in(block6_out[0]),
    .out(block7_out)
  );

  ref_block8 u8 (
    .clk(clk),
    .x(block7_out),
    .z(block8_z)
  );

  ref_block9 u9 (
    .clk(clk),
    .reset(reset),
    .in(block8_z),
    .out(block9_out)
  );

  ref_block10 u10 (
    .a(block9_out),
    .b(block6_out[0]),
    .out_and(block10_out_and),
    .out_or(block10_out_or),
    .out_xor(block10_out_xor),
    .out_nand(block10_out_nand),
    .out_nor(block10_out_nor),
    .out_xnor(block10_out_xnor),
    .out_anotb(block10_out_anotb)
  );

  ref_block11 u11 (
    .in({block11_in_hi, block10_out_nor}),
    .out(block11_out)
  );

  ref_block12 u12 (
    .a(block12_a),
    .b({block12_b_hi, block10_out_or}),
    .c({block12_c_hi, block10_out_anotb}),
    .d(block12_d),
    .min(block12_min)
  );

  ref_block13 u13 (
    .a(block10_out_xnor),
    .b(block10_out_nand),
    .cin(block10_out_and),
    .cout(block13_cout),
    .sum(block13_sum)
  );

  ref_block14 u14 (
    .in({block14_in_hi, block13_cout}),
    .out_and(block14_out_and),
    .out_or(block14_out_or),
    .out_xor(block14_out_xor)
  );

  ref_block15 u15 (
    .sel({block15_sel_hi, block14_out_or}),
    .data0({block15_data0_hi, block14_out_xor}),
    .data1({block15_data1_hi, block13_sum}),
    .data2({block15_data2_hi, block10_out_xor}),
    .data3({block15_data3_hi, block14_out_and}),
    .data4(block15_data4),
    .data5(block12_min[3:0]),
    .out(block15_out)
  );

  ref_block16 u16 (
    .clk(clk),
    .reset(reset),
    .q(block16_q)
  );

  ref_block17 u17 (
    .x(block15_out),
    .f(block17_f)
  );

  ref_block18 u18 (
    .clk(clk),
    .areset(reset),
    .bump_left(block16_q[0]),
    .bump_right(block17_f),
    .ground(block11_out[0]),
    .dig(block7_out),
    .walk_left(block18_walk_left),
    .walk_right(block18_walk_right),
    .aaah(block18_aaah),
    .digging(block18_digging)
  );

  ref_block19 u19 (
    .clk(clk),
    .j(block18_aaah),
    .k(block18_walk_left),
    .Q(block19_Q)
  );

  ref_block20 u20 (
    .a(block18_walk_right),
    .b(block19_Q),
    .c(block18_digging),
    .d(block10_out_nor),
    .q(block20_q)
  );

  ref_block21 u21 (
    .in({block21_in_hi, block20_q}),
    .pos(block21_pos)
  );

  ref_block22 u22 (
    .a({block22_a_hi, block21_pos}),
    .b({block22_b_hi, block6_out}),
    .c(block22_c),
    .d({block22_d_hi, block18_digging}),
    .e({block22_e_hi, block10_out_and}),
    .f({block22_f_hi, block10_out_or}),
    .g(block22_g),
    .h(block22_h),
    .i(block22_i),
    .sel({block22_sel_hi, block20_q}),
    .out(block22_out)
  );

  ref_block23 u23 (
    .in1(block22_out[0]),
    .in2(block19_Q),
    .in3(block23_in3),
    .out(block23_out)
  );

  ref_block24 u24 (
    .code({block24_code_hi, block23_out}),
    .out(block24_out),
    .valid(block24_valid)
  );

  ref_block25 u25 (
    .a({block25_a_hi, block24_valid}),
    .b({block25_b_hi, block24_out}),
    .s(block25_s),
    .overflow(block25_overflow)
  );

  ref_block26 u26 (
    .p1a(block25_overflow),
    .p1b(block26_p1b),
    .p1c(block25_s[0]),
    .p1d(block26_p1d),
    .p1e(block10_out_nand),
    .p1f(block8_z),
    .p2a(block6_out[0]),
    .p2b(block4_q[0]),
    .p2c(block26_p2c),
    .p2d(block5_q[0]),
    .p1y(block26_p1y),
    .p2y(block26_p2y)
  );

  ref_block27 u27 (
    .in({block27_in_hi, block26_p1y}),
    .out_both(block27_out_both),
    .out_any(block27_out_any),
    .out_different(block27_out_different)
  );

  ref_block28 u28 (
    .A(block27_out_different[1:0]),
    .B({block28_B_hi, block26_p2y}),
    .z(block28_z)
  );

  ref_block29 u29 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block29_predict_valid),
    .predict_taken(block27_out_both[0]),
    .train_mispredicted(block28_z),
    .train_taken(block27_out_any[0]),
    .train_history(block29_train_history),
    .predict_history(block29_predict_history)
  );

  ref_block30 u30 (
    .x3(block29_predict_history[0]),
    .x2(block10_out_nor),
    .x1(block5_q[0]),
    .f(block30_f)
  );

  ref_block31 u31 (
    .clk(clk),
    .areset(reset),
    .bump_left(block31_bump_left),
    .bump_right(block30_f),
    .ground(block11_out[0]),
    .walk_left(block31_walk_left),
    .walk_right(block31_walk_right),
    .aaah(block31_aaah)
  );

  ref_block32 u32 (
    .in({block32_in_hi, block31_walk_left}),
    .out_and(),
    .out_or(),
    .out_xor(block32_out_xor)
  );

  ref_block33 u33 (
    .x(block31_walk_right),
    .y(block32_out_xor),
    .z(block33_z)
  );

  ref_block34 u34 (
    .clk(clk),
    .load(block34_load),
    .data({block34_data_hi, block33_z}),
    .q(block34_q)
  );

  ref_block35 u35 (
    .a(block34_q[2:0]),
    .q(block35_q)
  );

  ref_block36 u36 (
    .clk(clk),
    .areset(reset),
    .bump_left(block36_bump_left),
    .bump_right(block35_q[0]),
    .walk_left(block36_walk_left),
    .walk_right(block36_walk_right)
  );

endmodule
