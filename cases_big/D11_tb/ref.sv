module ref_block1 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block2 (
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

module ref_block3 (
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

module ref_block4 (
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

module ref_block10 (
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

module ref_block11 (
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

module ref_block12 (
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

module ref_block13 (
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

module ref_block14 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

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

module ref_block17 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block18 (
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

module ref_block19 (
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
      default: r = 7'b1_1_0_0_0_1_1;
    endcase
  end

endmodule

module ref_block20 (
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

module ref_block23 (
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

module ref_block24 (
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

module ref_block25 (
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

module ref_block26 (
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

module ref_block27 (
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

module ref_block28 (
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

module ref_block29 (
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

module ref_block30 (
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

module ref_block31 (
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
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block36 (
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

module RefModule (
  input clk,
  input reset,
  input [3:0] block1_x,
  input [1:0] block2_sel_hi,
  input [2:0] block2_data0_hi,
  input [2:0] block2_data1_hi,
  input [2:0] block2_data2_hi,
  input [2:0] block2_data3_hi,
  input [2:0] block2_data4_hi,
  input [2:0] block2_data5_hi,
  input block3_b,
  input block3_c,
  input [1:0] block4_in_hi,
  input block5_a,
  input block6_predict_taken,
  input block6_train_mispredicted,
  input block6_train_taken,
  input [30:0] block6_train_history_hi,
  input [6:0] block8_a_hi,
  input [5:0] block8_b_hi,
  input [6:0] block9_in_hi,
  input [1:0] block10_state,
  input [1022:0] block14_in_hi,
  input [6:0] block14_sel_hi,
  input [95:0] block15_in_hi,
  input block16_bump_left,
  input [6:0] block18_a_hi,
  input [7:0] block18_b,
  input [3:0] block18_c_hi,
  input [6:0] block18_d_hi,
  input block19_a,
  input [14:0] block20_a_hi,
  input [14:0] block20_b_hi,
  input [15:0] block20_c,
  input [15:0] block20_d,
  input [14:0] block20_e_hi,
  input [15:0] block20_f,
  input [15:0] block20_g,
  input [14:0] block20_h_hi,
  input [14:0] block20_i_hi,
  input [2:0] block20_sel_hi,
  input [6:0] block21_d_hi,
  input block22_x3,
  input [510:0] block23_data_hi,
  input block24_b,
  input [1:0] block25_a_hi,
  input [2:0] block25_b,
  input [4:0] block26_d_hi,
  input [6:0] block27_code_hi,
  input block28_load,
  input [507:0] block28_data_hi,
  input [6:0] block30_d_hi,
  input [2:0] block31_in_hi,
  input [98:0] block32_in_hi,
  input block33_too_cold,
  input [98:0] block34_in_hi,
  input block36_x,
  output block29_out_assign,
  output block31_out_xor,
  output block32_out_xor,
  output block33_heater,
  output block33_aircon,
  output block33_fan,
  output [99:0] block34_out_different,
  output [31:0] block35_out,
  output block36_z
);

  wire block1_f;
  wire [3:0] block2_out;
  wire block3_out;
  wire [1:0] block4_out;
  wire block5_out_assign;
  wire block5_out_alwaysblock;
  wire [31:0] block6_predict_history;
  wire block7_out;
  wire [7:0] block8_s;
  wire block8_overflow;
  wire block9_done;
  wire [1:0] block10_next_state;
  wire block10_out;
  wire block11_out;
  wire block12_out;
  wire block13_out;
  wire block13_out_n;
  wire [3:0] block14_out;
  wire [99:0] block15_out;
  wire block16_walk_left;
  wire block16_walk_right;
  wire block16_aaah;
  wire block16_digging;
  wire [3:0] block17_q;
  wire [7:0] block18_min;
  wire block19_out_and;
  wire block19_out_or;
  wire block19_out_xor;
  wire block19_out_nand;
  wire block19_out_nor;
  wire block19_out_xnor;
  wire block19_out_anotb;
  wire [15:0] block20_out;
  wire [7:0] block21_q;
  wire block22_f;
  wire [511:0] block23_q;
  wire block24_q;
  wire [2:0] block25_out_or_bitwise;
  wire block25_out_or_logical;
  wire [5:0] block25_out_not;
  wire [7:0] block26_q;
  wire [3:0] block27_out;
  wire block27_valid;
  wire [511:0] block28_q;
  wire block29_out_always_comb;
  wire block29_out_always_ff;
  wire [7:0] block30_q;
  wire block31_out_and;
  wire block31_out_or;
  wire [99:0] block34_out_both;
  wire [99:0] block34_out_any;

  ref_block1 u1 (
    .x(block1_x),
    .f(block1_f)
  );

  ref_block2 u2 (
    .sel({block2_sel_hi, block1_f}),
    .data0({block2_data0_hi, block1_f}),
    .data1({block2_data1_hi, block1_f}),
    .data2({block2_data2_hi, block1_f}),
    .data3({block2_data3_hi, block1_f}),
    .data4({block2_data4_hi, block1_f}),
    .data5({block2_data5_hi, block1_f}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a(block2_out[0]),
    .b(block3_b),
    .c(block3_c),
    .d(block2_out[0]),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .a(block5_a),
    .b(block4_out[0]),
    .out_assign(block5_out_assign),
    .out_alwaysblock(block5_out_alwaysblock)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block5_out_assign),
    .predict_taken(block6_predict_taken),
    .train_mispredicted(block6_train_mispredicted),
    .train_taken(block6_train_taken),
    .train_history({block6_train_history_hi, block5_out_alwaysblock}),
    .predict_history(block6_predict_history)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .in(block6_predict_history[0]),
    .out(block7_out)
  );

  ref_block8 u8 (
    .a({block8_a_hi, block7_out}),
    .b({block8_b_hi, block4_out}),
    .s(block8_s),
    .overflow(block8_overflow)
  );

  ref_block9 u9 (
    .clk(clk),
    .reset(reset),
    .in({block9_in_hi, block8_overflow}),
    .done(block9_done)
  );

  ref_block10 u10 (
    .in(block9_done),
    .state(block10_state),
    .next_state(block10_next_state),
    .out(block10_out)
  );

  ref_block11 u11 (
    .clk(clk),
    .reset(reset),
    .in(block10_out),
    .out(block11_out)
  );

  ref_block12 u12 (
    .a(block10_next_state[0]),
    .b(block8_s[0]),
    .c(block11_out),
    .out(block12_out)
  );

  ref_block13 u13 (
    .a(block12_out),
    .b(block2_out[0]),
    .c(block9_done),
    .d(block12_out),
    .out(block13_out),
    .out_n(block13_out_n)
  );

  ref_block14 u14 (
    .in({block14_in_hi, block13_out_n}),
    .sel({block14_sel_hi, block13_out}),
    .out(block14_out)
  );

  ref_block15 u15 (
    .in({block15_in_hi, block14_out}),
    .out(block15_out)
  );

  ref_block16 u16 (
    .clk(clk),
    .areset(reset),
    .bump_left(block16_bump_left),
    .bump_right(block15_out[0]),
    .ground(block13_out),
    .dig(block3_out),
    .walk_left(block16_walk_left),
    .walk_right(block16_walk_right),
    .aaah(block16_aaah),
    .digging(block16_digging)
  );

  ref_block17 u17 (
    .clk(clk),
    .reset(reset),
    .q(block17_q)
  );

  ref_block18 u18 (
    .a({block18_a_hi, block16_walk_left}),
    .b(block18_b),
    .c({block18_c_hi, block17_q}),
    .d({block18_d_hi, block16_digging}),
    .min(block18_min)
  );

  ref_block19 u19 (
    .a(block19_a),
    .b(block18_min[0]),
    .out_and(block19_out_and),
    .out_or(block19_out_or),
    .out_xor(block19_out_xor),
    .out_nand(block19_out_nand),
    .out_nor(block19_out_nor),
    .out_xnor(block19_out_xnor),
    .out_anotb(block19_out_anotb)
  );

  ref_block20 u20 (
    .a({block20_a_hi, block19_out_xnor}),
    .b({block20_b_hi, block19_out_nor}),
    .c(block20_c),
    .d(block20_d),
    .e({block20_e_hi, block16_aaah}),
    .f(block20_f),
    .g(block20_g),
    .h({block20_h_hi, block16_walk_right}),
    .i({block20_i_hi, block19_out_and}),
    .sel({block20_sel_hi, block19_out_anotb}),
    .out(block20_out)
  );

  ref_block21 u21 (
    .clk(clk),
    .areset(reset),
    .d({block21_d_hi, block19_out_xor}),
    .q(block21_q)
  );

  ref_block22 u22 (
    .x3(block22_x3),
    .x2(block19_out_nand),
    .x1(block19_out_or),
    .f(block22_f)
  );

  ref_block23 u23 (
    .clk(clk),
    .load(block21_q[0]),
    .data({block23_data_hi, block22_f}),
    .q(block23_q)
  );

  ref_block24 u24 (
    .a(block23_q[0]),
    .b(block24_b),
    .c(block20_out[0]),
    .d(block3_out),
    .q(block24_q)
  );

  ref_block25 u25 (
    .a({block25_a_hi, block24_q}),
    .b(block25_b),
    .out_or_bitwise(block25_out_or_bitwise),
    .out_or_logical(block25_out_or_logical),
    .out_not(block25_out_not)
  );

  ref_block26 u26 (
    .clk(clk),
    .reset(reset),
    .d({block26_d_hi, block25_out_or_bitwise}),
    .q(block26_q)
  );

  ref_block27 u27 (
    .code({block27_code_hi, block25_out_or_logical}),
    .out(block27_out),
    .valid(block27_valid)
  );

  ref_block28 u28 (
    .clk(clk),
    .load(block28_load),
    .data({block28_data_hi, block27_out}),
    .q(block28_q)
  );

  ref_block29 u29 (
    .clk(clk),
    .a(block26_q[0]),
    .b(block28_q[0]),
    .out_assign(block29_out_assign),
    .out_always_comb(block29_out_always_comb),
    .out_always_ff(block29_out_always_ff)
  );

  ref_block30 u30 (
    .clk(clk),
    .reset(reset),
    .d({block30_d_hi, block29_out_always_comb}),
    .q(block30_q)
  );

  ref_block31 u31 (
    .in({block31_in_hi, block29_out_always_ff}),
    .out_and(block31_out_and),
    .out_or(block31_out_or),
    .out_xor(block31_out_xor)
  );

  ref_block32 u32 (
    .in({block32_in_hi, block31_out_or}),
    .out_and(),
    .out_or(),
    .out_xor(block32_out_xor)
  );

  ref_block33 u33 (
    .mode(block25_out_not[0]),
    .too_cold(block33_too_cold),
    .too_hot(block31_out_and),
    .fan_on(block30_q[0]),
    .heater(block33_heater),
    .aircon(block33_aircon),
    .fan(block33_fan)
  );

  ref_block34 u34 (
    .in({block34_in_hi, block27_valid}),
    .out_both(block34_out_both),
    .out_any(block34_out_any),
    .out_different(block34_out_different)
  );

  ref_block35 u35 (
    .in(block34_out_any[7:0]),
    .out(block35_out)
  );

  ref_block36 u36 (
    .x(block36_x),
    .y(block34_out_both[0]),
    .z(block36_z)
  );

endmodule
