module ref_block1 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block2 (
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

module ref_block3 (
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

module ref_block4 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block5 (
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

module ref_block6 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block7 (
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

module ref_block8 (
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

module ref_block9 (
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

module ref_block10 (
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

module ref_block11 (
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

module ref_block12 (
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

module ref_block13 (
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

module ref_block14 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block15 (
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

module ref_block16 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (b < a) ? b : a;
  wire [7:0] lo_cd = (d < lo_ab) ? d : c;
  assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;

endmodule

module ref_block17 (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  wire [1:0] sel = {mode, 1'b0};
  reg h_r, a_r;

  always @* begin
    case (mode)
      1'b1: begin
        h_r = too_cold;
        a_r = 1'b0;
      end
      default: begin
        h_r = 1'b0;
        a_r = too_hot;
      end
    endcase
  end

  assign heater = h_r;
  assign aircon = a_r;
  assign fan = h_r | a_r | fan_on;

endmodule

module ref_block18 (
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

module ref_block19 (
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

module ref_block20 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  assign out_or_bitwise = ~(~b & ~a);
  assign out_or_logical = (|a) | (|b);
  assign out_not[2:0] = ~a;
  assign out_not[5:3] = ~b;

endmodule

module ref_block21 (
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

module ref_block22 (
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

module ref_block23 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block24 (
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

module ref_block25 (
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

module ref_block26 (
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

module ref_block27 (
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

module ref_block28 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'b00: Q <= Q;
      2'b01: Q <= 1'b0;
      2'd2: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block29 (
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

module ref_block30 (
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

module ref_block31 (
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

module ref_block32 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block33 (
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

module ref_block34 (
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

module ref_block35 (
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

module ref_block36 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module RefModule (
  input clk,
  input reset,
  input block1_in1,
  input block1_in2,
  input block1_in3,
  input [6:0] block2_code_hi,
  input block3_b,
  input [1022:0] block4_in_hi,
  input [6:0] block4_sel_hi,
  input [1:0] block6_A,
  input block6_B_hi,
  input block7_load,
  input [510:0] block7_data_hi,
  input [98:0] block8_in_hi,
  input block9_a,
  input block9_b,
  input block10_d,
  input block12_bump_left,
  input block12_ground,
  input [15:0] block13_a,
  input [14:0] block13_b_hi,
  input [15:0] block13_c,
  input [14:0] block13_d_hi,
  input [15:0] block13_e,
  input [15:0] block13_f,
  input [14:0] block13_g_hi,
  input [14:0] block13_h_hi,
  input [15:0] block13_i,
  input [3:0] block13_sel,
  input [6:0] block14_in_hi,
  input [98:0] block15_in_hi,
  input [6:0] block16_a_hi,
  input [6:0] block16_b_hi,
  input [7:0] block16_c,
  input [7:0] block16_d,
  input block17_too_hot,
  input block18_x1,
  input block19_train_taken,
  input [30:0] block19_train_history_hi,
  input [2:0] block20_a,
  input block21_a,
  input block22_b,
  input block22_d,
  input [2:0] block23_x_hi,
  input [1:0] block24_in_hi,
  input [1:0] block25_a_hi,
  input block28_j,
  input [6:0] block29_in_hi,
  input block30_a,
  input [2:0] block32_in_hi,
  input [5:0] block33_d_hi,
  input [91:0] block34_in_hi,
  input block35_p1e,
  input block35_p2c,
  output block35_p1y,
  output block35_p2y,
  output [3:0] block36_q
);

  wire block1_out;
  wire [3:0] block2_out;
  wire block2_valid;
  wire block3_out_and;
  wire block3_out_or;
  wire block3_out_xor;
  wire block3_out_nand;
  wire block3_out_nor;
  wire block3_out_xnor;
  wire block3_out_anotb;
  wire [3:0] block4_out;
  wire block5_out;
  wire block6_z;
  wire [511:0] block7_q;
  wire block8_out_xor;
  wire block9_cout;
  wire block9_sum;
  wire block10_out;
  wire block11_out_assign;
  wire block11_out_always_comb;
  wire block11_out_always_ff;
  wire block12_walk_left;
  wire block12_walk_right;
  wire block12_aaah;
  wire block12_digging;
  wire [15:0] block13_out;
  wire [31:0] block14_out;
  wire [99:0] block15_out;
  wire [7:0] block16_min;
  wire block17_heater;
  wire block17_aircon;
  wire block17_fan;
  wire block18_f;
  wire [31:0] block19_predict_history;
  wire [2:0] block20_out_or_bitwise;
  wire block20_out_or_logical;
  wire [5:0] block20_out_not;
  wire block21_q;
  wire block21_state;
  wire block22_out;
  wire block22_out_n;
  wire block23_f;
  wire [1:0] block24_out;
  wire [15:0] block25_q;
  wire block26_out;
  wire block27_done;
  wire block28_Q;
  wire [7:0] block29_out;
  wire block30_q;
  wire block31_out;
  wire [1:0] block32_pos;
  wire [7:0] block33_q;
  wire [99:0] block34_out_both;
  wire [99:0] block34_out_any;
  wire [99:0] block34_out_different;

  ref_block1 u1 (
    .in1(block1_in1),
    .in2(block1_in2),
    .in3(block1_in3),
    .out(block1_out)
  );

  ref_block2 u2 (
    .code({block2_code_hi, block1_out}),
    .out(block2_out),
    .valid(block2_valid)
  );

  ref_block3 u3 (
    .a(block2_out[0]),
    .b(block3_b),
    .out_and(block3_out_and),
    .out_or(block3_out_or),
    .out_xor(block3_out_xor),
    .out_nand(block3_out_nand),
    .out_nor(block3_out_nor),
    .out_xnor(block3_out_xnor),
    .out_anotb(block3_out_anotb)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out_and}),
    .sel({block4_sel_hi, block3_out_anotb}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .in(block3_out_or),
    .out(block5_out)
  );

  ref_block6 u6 (
    .A(block6_A),
    .B({block6_B_hi, block3_out_xor}),
    .z(block6_z)
  );

  ref_block7 u7 (
    .clk(clk),
    .load(block7_load),
    .data({block7_data_hi, block6_z}),
    .q(block7_q)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block3_out_nand}),
    .out_and(),
    .out_or(),
    .out_xor(block8_out_xor)
  );

  ref_block9 u9 (
    .a(block9_a),
    .b(block9_b),
    .cin(block3_out_nor),
    .cout(block9_cout),
    .sum(block9_sum)
  );

  ref_block10 u10 (
    .a(block3_out_xnor),
    .b(block7_q[0]),
    .c(block5_out),
    .d(block10_d),
    .out(block10_out)
  );

  ref_block11 u11 (
    .clk(clk),
    .a(block4_out[0]),
    .b(block8_out_xor),
    .out_assign(block11_out_assign),
    .out_always_comb(block11_out_always_comb),
    .out_always_ff(block11_out_always_ff)
  );

  ref_block12 u12 (
    .clk(clk),
    .areset(reset),
    .bump_left(block12_bump_left),
    .bump_right(block9_cout),
    .ground(block12_ground),
    .dig(block9_sum),
    .walk_left(block12_walk_left),
    .walk_right(block12_walk_right),
    .aaah(block12_aaah),
    .digging(block12_digging)
  );

  ref_block13 u13 (
    .a(block13_a),
    .b({block13_b_hi, block12_walk_right}),
    .c(block13_c),
    .d({block13_d_hi, block2_valid}),
    .e(block13_e),
    .f(block13_f),
    .g({block13_g_hi, block12_digging}),
    .h({block13_h_hi, block11_out_always_ff}),
    .i(block13_i),
    .sel(block13_sel),
    .out(block13_out)
  );

  ref_block14 u14 (
    .in({block14_in_hi, block12_walk_left}),
    .out(block14_out)
  );

  ref_block15 u15 (
    .in({block15_in_hi, block11_out_always_comb}),
    .out(block15_out)
  );

  ref_block16 u16 (
    .a({block16_a_hi, block12_aaah}),
    .b({block16_b_hi, block11_out_assign}),
    .c(block16_c),
    .d(block16_d),
    .min(block16_min)
  );

  ref_block17 u17 (
    .mode(block10_out),
    .too_cold(block16_min[0]),
    .too_hot(block17_too_hot),
    .fan_on(block13_out[0]),
    .heater(block17_heater),
    .aircon(block17_aircon),
    .fan(block17_fan)
  );

  ref_block18 u18 (
    .x3(block17_fan),
    .x2(block15_out[0]),
    .x1(block18_x1),
    .f(block18_f)
  );

  ref_block19 u19 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block18_f),
    .predict_taken(block14_out[0]),
    .train_mispredicted(block17_heater),
    .train_taken(block19_train_taken),
    .train_history({block19_train_history_hi, block17_aircon}),
    .predict_history(block19_predict_history)
  );

  ref_block20 u20 (
    .a(block20_a),
    .b(block19_predict_history[2:0]),
    .out_or_bitwise(block20_out_or_bitwise),
    .out_or_logical(block20_out_or_logical),
    .out_not(block20_out_not)
  );

  ref_block21 u21 (
    .clk(clk),
    .a(block21_a),
    .b(block20_out_not[0]),
    .q(block21_q),
    .state(block21_state)
  );

  ref_block22 u22 (
    .a(block21_q),
    .b(block22_b),
    .c(block20_out_or_logical),
    .d(block22_d),
    .out(block22_out),
    .out_n(block22_out_n)
  );

  ref_block23 u23 (
    .x({block23_x_hi, block22_out}),
    .f(block23_f)
  );

  ref_block24 u24 (
    .in({block24_in_hi, block22_out_n}),
    .out(block24_out)
  );

  ref_block25 u25 (
    .a({block25_a_hi, block23_f}),
    .q(block25_q)
  );

  ref_block26 u26 (
    .clk(clk),
    .areset(reset),
    .in(block24_out[0]),
    .out(block26_out)
  );

  ref_block27 u27 (
    .clk(clk),
    .reset(reset),
    .in(block25_q[7:0]),
    .done(block27_done)
  );

  ref_block28 u28 (
    .clk(clk),
    .j(block28_j),
    .k(block27_done),
    .Q(block28_Q)
  );

  ref_block29 u29 (
    .in({block29_in_hi, block28_Q}),
    .out(block29_out)
  );

  ref_block30 u30 (
    .a(block30_a),
    .b(block29_out[0]),
    .c(block21_state),
    .d(block26_out),
    .q(block30_q)
  );

  ref_block31 u31 (
    .a(block20_out_or_bitwise[0]),
    .b(block30_q),
    .c(block3_out_or),
    .out(block31_out)
  );

  ref_block32 u32 (
    .in({block32_in_hi, block31_out}),
    .pos(block32_pos)
  );

  ref_block33 u33 (
    .clk(clk),
    .reset(reset),
    .d({block33_d_hi, block32_pos}),
    .q(block33_q)
  );

  ref_block34 u34 (
    .in({block34_in_hi, block33_q}),
    .out_both(block34_out_both),
    .out_any(block34_out_any),
    .out_different(block34_out_different)
  );

  ref_block35 u35 (
    .p1a(block34_out_both[0]),
    .p1b(block34_out_different[0]),
    .p1c(block34_out_any[0]),
    .p1d(block3_out_xnor),
    .p1e(block35_p1e),
    .p1f(block22_out_n),
    .p2a(block3_out_anotb),
    .p2b(block34_out_both[0]),
    .p2c(block35_p2c),
    .p2d(block6_z),
    .p1y(block35_p1y),
    .p2y(block35_p2y)
  );

  ref_block36 u36 (
    .clk(clk),
    .reset(reset),
    .q(block36_q)
  );

endmodule
