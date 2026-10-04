module ref_block1 (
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
      3'd5: next_state = 2'd3;
      3'b110: next_state = 2'd2;
      3'b111: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module ref_block2 (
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

module ref_block6 (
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

module ref_block7 (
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

module ref_block8 (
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

module ref_block9 (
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

module ref_block10 (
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

module ref_block11 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block12 (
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

module ref_block13 (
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

module ref_block14 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (b < a) ? b : a;
  wire [7:0] lo_cd = (d < c) ? d : c;
  assign min = (lo_ab > lo_cd) ? lo_cd : lo_ab;

endmodule

module ref_block15 (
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

module ref_block16 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block17 (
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
      2'b01, 2'b11: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule

module ref_block18 (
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

module ref_block21 (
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

module ref_block22 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block23 (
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

module ref_block24 (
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

module ref_block25 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] lft = {1'b0, q[511:1]};
  wire [511:0] rgt = {q[510:0], 1'b0};
  wire [511:0] nxt = ~((q & lft & rgt) | (~q & ~rgt));

  always @(posedge clk) begin
    q <= load ? data : nxt;
  end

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

module ref_block28 (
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

module ref_block29 (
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

module ref_block30 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block31 (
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

module ref_block32 (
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

module ref_block33 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block34 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block35 (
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

module ref_block36 (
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

module RefModule (
  input clk,
  input reset,
  input block1_in,
  input [1:0] block1_state,
  input block2_b,
  input block2_c,
  input block3_a,
  input block4_load,
  input [509:0] block4_data_hi,
  input [98:0] block5_in_hi,
  input block6_a,
  input block6_c,
  input [6:0] block8_in_hi,
  input [1:0] block9_in_hi,
  input [1:0] block13_a_hi,
  input [6:0] block14_a_hi,
  input [6:0] block14_c_hi,
  input [7:0] block14_d,
  input [1023:0] block16_in,
  input block17_b,
  input [98:0] block18_in_hi,
  input block19_a,
  input [2:0] block20_in_hi,
  input [2:0] block21_data0_hi,
  input [2:0] block21_data2_hi,
  input [3:0] block21_data3,
  input [2:0] block21_data4_hi,
  input [3:0] block21_data5,
  input block22_A_hi,
  input [30:0] block24_in_hi,
  input [479:0] block25_data_hi,
  input block27_predict_valid,
  input block27_predict_taken,
  input block27_train_taken,
  input [29:0] block27_train_history_hi,
  input [6:0] block30_in_hi,
  input block33_in1,
  input block33_in2,
  input [2:0] block34_in_hi,
  input block35_bump_left,
  input [6:0] block36_a_hi,
  input [6:0] block36_b_hi,
  output [7:0] block31_q,
  output block35_walk_left,
  output block35_aaah,
  output [7:0] block36_s,
  output block36_overflow
);

  wire [1:0] block1_next_state;
  wire block1_out;
  wire block2_out;
  wire block3_out_and;
  wire block3_out_or;
  wire block3_out_xor;
  wire block3_out_nand;
  wire block3_out_nor;
  wire block3_out_xnor;
  wire block3_out_anotb;
  wire [511:0] block4_q;
  wire block5_out_xor;
  wire block6_out;
  wire block7_z;
  wire block8_done;
  wire [1:0] block9_out;
  wire block10_p1y;
  wire block10_p2y;
  wire [3:0] block11_q;
  wire block12_cout;
  wire block12_sum;
  wire [15:0] block13_q;
  wire [7:0] block14_min;
  wire [7:0] block15_out;
  wire [3:0] block16_out;
  wire block17_out_assign;
  wire block17_out_always_comb;
  wire block17_out_always_ff;
  wire [99:0] block18_out_both;
  wire [99:0] block18_out_any;
  wire [99:0] block18_out_different;
  wire block19_out_assign;
  wire block19_out_alwaysblock;
  wire block20_out_and;
  wire block20_out_or;
  wire block20_out_xor;
  wire [3:0] block21_out;
  wire block22_z;
  wire [99:0] block23_out;
  wire [31:0] block24_out;
  wire [511:0] block25_q;
  wire block26_Q;
  wire [31:0] block27_predict_history;
  wire [7:0] block28_q;
  wire block29_walk_left;
  wire block29_walk_right;
  wire block29_aaah;
  wire block29_digging;
  wire [31:0] block30_out;
  wire block32_out;
  wire block33_out;
  wire [1:0] block34_pos;
  wire block35_walk_right;
  wire block35_digging;

  ref_block1 u1 (
    .in(block1_in),
    .state(block1_state),
    .next_state(block1_next_state),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a(block1_out),
    .b(block2_b),
    .c(block2_c),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a(block3_a),
    .b(block2_out),
    .out_and(block3_out_and),
    .out_or(block3_out_or),
    .out_xor(block3_out_xor),
    .out_nand(block3_out_nand),
    .out_nor(block3_out_nor),
    .out_xnor(block3_out_xnor),
    .out_anotb(block3_out_anotb)
  );

  ref_block4 u4 (
    .clk(clk),
    .load(block4_load),
    .data({block4_data_hi, block1_next_state}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block3_out_xnor}),
    .out_and(),
    .out_or(),
    .out_xor(block5_out_xor)
  );

  ref_block6 u6 (
    .a(block6_a),
    .b(block3_out_or),
    .c(block6_c),
    .d(block3_out_nor),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .x(block3_out_anotb),
    .z(block7_z)
  );

  ref_block8 u8 (
    .clk(clk),
    .reset(reset),
    .in({block8_in_hi, block6_out}),
    .done(block8_done)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_done}),
    .out(block9_out)
  );

  ref_block10 u10 (
    .p1a(block7_z),
    .p1b(block9_out[0]),
    .p1c(block4_q[0]),
    .p1d(block3_out_nand),
    .p1e(block3_out_and),
    .p1f(block5_out_xor),
    .p2a(block3_out_xor),
    .p2b(block2_out),
    .p2c(block3_out_nand),
    .p2d(block4_q[0]),
    .p1y(block10_p1y),
    .p2y(block10_p2y)
  );

  ref_block11 u11 (
    .clk(clk),
    .reset(reset),
    .q(block11_q)
  );

  ref_block12 u12 (
    .a(block11_q[0]),
    .b(block10_p2y),
    .cin(block10_p1y),
    .cout(block12_cout),
    .sum(block12_sum)
  );

  ref_block13 u13 (
    .a({block13_a_hi, block12_cout}),
    .q(block13_q)
  );

  ref_block14 u14 (
    .a({block14_a_hi, block12_sum}),
    .b(block13_q[7:0]),
    .c({block14_c_hi, block3_out_nand}),
    .d(block14_d),
    .min(block14_min)
  );

  ref_block15 u15 (
    .in(block14_min),
    .out(block15_out)
  );

  ref_block16 u16 (
    .in(block16_in),
    .sel(block15_out),
    .out(block16_out)
  );

  ref_block17 u17 (
    .clk(clk),
    .a(block16_out[0]),
    .b(block17_b),
    .out_assign(block17_out_assign),
    .out_always_comb(block17_out_always_comb),
    .out_always_ff(block17_out_always_ff)
  );

  ref_block18 u18 (
    .in({block18_in_hi, block17_out_assign}),
    .out_both(block18_out_both),
    .out_any(block18_out_any),
    .out_different(block18_out_different)
  );

  ref_block19 u19 (
    .a(block19_a),
    .b(block17_out_always_comb),
    .out_assign(block19_out_assign),
    .out_alwaysblock(block19_out_alwaysblock)
  );

  ref_block20 u20 (
    .in({block20_in_hi, block19_out_alwaysblock}),
    .out_and(block20_out_and),
    .out_or(block20_out_or),
    .out_xor(block20_out_xor)
  );

  ref_block21 u21 (
    .sel(block18_out_different[2:0]),
    .data0({block21_data0_hi, block20_out_xor}),
    .data1(block18_out_both[3:0]),
    .data2({block21_data2_hi, block20_out_and}),
    .data3(block21_data3),
    .data4({block21_data4_hi, block19_out_assign}),
    .data5(block21_data5),
    .out(block21_out)
  );

  ref_block22 u22 (
    .A({block22_A_hi, block17_out_always_ff}),
    .B(block21_out[1:0]),
    .z(block22_z)
  );

  ref_block23 u23 (
    .in(block18_out_any),
    .out(block23_out)
  );

  ref_block24 u24 (
    .in({block24_in_hi, block20_out_or}),
    .out(block24_out)
  );

  ref_block25 u25 (
    .clk(clk),
    .load(block22_z),
    .data({block25_data_hi, block24_out}),
    .q(block25_q)
  );

  ref_block26 u26 (
    .clk(clk),
    .j(block25_q[0]),
    .k(block23_out[0]),
    .Q(block26_Q)
  );

  ref_block27 u27 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block27_predict_valid),
    .predict_taken(block27_predict_taken),
    .train_mispredicted(block26_Q),
    .train_taken(block27_train_taken),
    .train_history({block27_train_history_hi, block9_out}),
    .predict_history(block27_predict_history)
  );

  ref_block28 u28 (
    .clk(clk),
    .reset(reset),
    .d(block27_predict_history[7:0]),
    .q(block28_q)
  );

  ref_block29 u29 (
    .clk(clk),
    .areset(reset),
    .bump_left(block28_q[0]),
    .bump_right(block20_out_and),
    .ground(block18_out_different[0]),
    .dig(block7_z),
    .walk_left(block29_walk_left),
    .walk_right(block29_walk_right),
    .aaah(block29_aaah),
    .digging(block29_digging)
  );

  ref_block30 u30 (
    .in({block30_in_hi, block29_digging}),
    .out(block30_out)
  );

  ref_block31 u31 (
    .clk(clk),
    .areset(reset),
    .d(block30_out[7:0]),
    .q(block31_q)
  );

  ref_block32 u32 (
    .clk(clk),
    .areset(reset),
    .in(block29_walk_right),
    .out(block32_out)
  );

  ref_block33 u33 (
    .in1(block33_in1),
    .in2(block33_in2),
    .in3(block32_out),
    .out(block33_out)
  );

  ref_block34 u34 (
    .in({block34_in_hi, block29_aaah}),
    .pos(block34_pos)
  );

  ref_block35 u35 (
    .clk(clk),
    .areset(reset),
    .bump_left(block35_bump_left),
    .bump_right(block33_out),
    .ground(block34_pos[0]),
    .dig(block29_walk_left),
    .walk_left(block35_walk_left),
    .walk_right(block35_walk_right),
    .aaah(block35_aaah),
    .digging(block35_digging)
  );

  ref_block36 u36 (
    .a({block36_a_hi, block35_walk_right}),
    .b({block36_b_hi, block35_digging}),
    .s(block36_s),
    .overflow(block36_overflow)
  );

endmodule
