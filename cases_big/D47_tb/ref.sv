module ref_block1 (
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

module ref_block4 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block5 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block6 (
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

module ref_block7 (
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

module ref_block8 (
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

  assign z = ~(xr | nxt_o | orr);

endmodule

module ref_block10 (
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

module ref_block11 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block12 (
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

module ref_block13 (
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

module ref_block14 (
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

module ref_block15 (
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

module ref_block16 (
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

module ref_block17 (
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

module ref_block18 (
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

module ref_block19 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block20 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block21 (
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

module ref_block22 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (b < a) ? b : a;
  wire [7:0] lo_cd = (c > d) ? d : c;
  assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;

endmodule

module ref_block23 (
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

module ref_block24 (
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

module ref_block25 (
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

module ref_block26 (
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

module ref_block27 (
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

module ref_block28 (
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

module ref_block29 (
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

module ref_block30 (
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

module ref_block31 (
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

module ref_block32 (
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

module ref_block33 (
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

module ref_block34 (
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

module ref_block35 (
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

module ref_block36 (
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

module ref_block37 (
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

module ref_block38 (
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

module ref_block39 (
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

module ref_block40 (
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
  input block1_x,
  input block1_y,
  input block3_b,
  input [2:0] block4_in_hi,
  input [95:0] block6_in_hi,
  input block8_c,
  input [6:0] block10_in_hi,
  input block11_a,
  input block11_b,
  input block11_c,
  input block12_train_mispredicted,
  input block12_train_taken,
  input [30:0] block12_train_history_hi,
  input [503:0] block13_data_hi,
  input block16_in,
  input block16_state_hi,
  input block18_a,
  input block18_c,
  input block21_x3,
  input block21_x1,
  input [6:0] block22_a_hi,
  input [6:0] block22_b_hi,
  input [6:0] block22_c_hi,
  input [7:0] block22_d,
  input block24_c,
  input block24_d,
  input [411:0] block25_data_hi,
  input block26_mode,
  input block26_fan_on,
  input [1:0] block27_sel_hi,
  input [3:0] block27_data0,
  input [2:0] block27_data1_hi,
  input [2:0] block27_data2_hi,
  input [1:0] block27_data4_hi,
  input [3:0] block27_data5,
  input block28_a,
  input [6:0] block30_d_hi,
  input [7:0] block32_a,
  input [3:0] block32_b_hi,
  input [14:0] block33_a_hi,
  input [7:0] block33_b_hi,
  input [14:0] block33_c_hi,
  input [14:0] block33_d_hi,
  input [14:0] block33_e_hi,
  input [15:0] block33_f,
  input [13:0] block33_g_hi,
  input [7:0] block33_h_hi,
  input [238:0] block34_in_hi,
  input [23:0] block35_in_hi,
  input [1:0] block37_a_hi,
  input [6:0] block39_in_hi,
  output block38_aaah,
  output block40_walk_left,
  output block40_walk_right,
  output block40_aaah
);

  wire block1_z;
  wire block2_out_assign;
  wire block2_out_alwaysblock;
  wire block3_out;
  wire [1:0] block4_pos;
  wire [3:0] block5_q;
  wire [99:0] block6_out_both;
  wire [99:0] block6_out_any;
  wire [99:0] block6_out_different;
  wire [7:0] block7_q;
  wire block8_out;
  wire block8_out_n;
  wire block9_z;
  wire block10_done;
  wire block11_out;
  wire [31:0] block12_predict_history;
  wire [511:0] block13_q;
  wire [1:0] block14_out;
  wire block15_walk_left;
  wire block15_walk_right;
  wire [1:0] block16_next_state;
  wire block16_out;
  wire block17_q;
  wire block17_state;
  wire [24:0] block18_out;
  wire block19_f;
  wire block20_out;
  wire block21_f;
  wire [7:0] block22_min;
  wire block23_out;
  wire block24_out;
  wire [511:0] block25_q;
  wire block26_heater;
  wire block26_aircon;
  wire block26_fan;
  wire [3:0] block27_out;
  wire block28_q;
  wire block29_out;
  wire [7:0] block30_q;
  wire [3:0] block31_out;
  wire block31_valid;
  wire [7:0] block32_s;
  wire block32_overflow;
  wire [15:0] block33_out;
  wire [7:0] block34_out;
  wire [31:0] block35_out;
  wire block36_out_and;
  wire block36_out_or;
  wire block36_out_xor;
  wire [15:0] block37_q;
  wire block38_walk_left;
  wire block38_walk_right;
  wire block38_digging;
  wire [2:0] block39_pos;

  ref_block1 u1 (
    .x(block1_x),
    .y(block1_y),
    .z(block1_z)
  );

  ref_block2 u2 (
    .a(block1_z),
    .b(block1_z),
    .out_assign(block2_out_assign),
    .out_alwaysblock(block2_out_alwaysblock)
  );

  ref_block3 u3 (
    .a(block2_out_assign),
    .b(block3_b),
    .c(block2_out_alwaysblock),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out}),
    .pos(block4_pos)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .q(block5_q)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_q}),
    .out_both(block6_out_both),
    .out_any(block6_out_any),
    .out_different(block6_out_different)
  );

  ref_block7 u7 (
    .clk(clk),
    .reset(reset),
    .d(block6_out_different[7:0]),
    .q(block7_q)
  );

  ref_block8 u8 (
    .a(block6_out_both[0]),
    .b(block6_out_any[0]),
    .c(block8_c),
    .d(block7_q[0]),
    .out(block8_out),
    .out_n(block8_out_n)
  );

  ref_block9 u9 (
    .clk(clk),
    .x(block8_out_n),
    .z(block9_z)
  );

  ref_block10 u10 (
    .clk(clk),
    .reset(reset),
    .in({block10_in_hi, block8_out}),
    .done(block10_done)
  );

  ref_block11 u11 (
    .a(block11_a),
    .b(block11_b),
    .c(block11_c),
    .d(block9_z),
    .out(block11_out)
  );

  ref_block12 u12 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block11_out),
    .predict_taken(block4_pos[0]),
    .train_mispredicted(block12_train_mispredicted),
    .train_taken(block12_train_taken),
    .train_history({block12_train_history_hi, block10_done}),
    .predict_history(block12_predict_history)
  );

  ref_block13 u13 (
    .clk(clk),
    .load(block12_predict_history[0]),
    .data({block13_data_hi, block7_q}),
    .q(block13_q)
  );

  ref_block14 u14 (
    .in(block13_q[2:0]),
    .out(block14_out)
  );

  ref_block15 u15 (
    .clk(clk),
    .areset(reset),
    .bump_left(block14_out[0]),
    .bump_right(block12_predict_history[0]),
    .walk_left(block15_walk_left),
    .walk_right(block15_walk_right)
  );

  ref_block16 u16 (
    .in(block16_in),
    .state({block16_state_hi, block15_walk_right}),
    .next_state(block16_next_state),
    .out(block16_out)
  );

  ref_block17 u17 (
    .clk(clk),
    .a(block16_next_state[0]),
    .b(block15_walk_left),
    .q(block17_q),
    .state(block17_state)
  );

  ref_block18 u18 (
    .a(block18_a),
    .b(block16_out),
    .c(block18_c),
    .d(block17_q),
    .e(block17_state),
    .out(block18_out)
  );

  ref_block19 u19 (
    .x(block18_out[3:0]),
    .f(block19_f)
  );

  ref_block20 u20 (
    .in1(block19_f),
    .in2(block11_out),
    .in3(block17_q),
    .out(block20_out)
  );

  ref_block21 u21 (
    .x3(block21_x3),
    .x2(block20_out),
    .x1(block21_x1),
    .f(block21_f)
  );

  ref_block22 u22 (
    .a({block22_a_hi, block21_f}),
    .b({block22_b_hi, block15_walk_left}),
    .c({block22_c_hi, block20_out}),
    .d(block22_d),
    .min(block22_min)
  );

  ref_block23 u23 (
    .clk(clk),
    .areset(reset),
    .in(block22_min[0]),
    .out(block23_out)
  );

  ref_block24 u24 (
    .a(block23_out),
    .b(block19_f),
    .c(block24_c),
    .d(block24_d),
    .out(block24_out)
  );

  ref_block25 u25 (
    .clk(clk),
    .load(block24_out),
    .data({block25_data_hi, block6_out_different}),
    .q(block25_q)
  );

  ref_block26 u26 (
    .mode(block26_mode),
    .too_cold(block25_q[0]),
    .too_hot(block16_next_state[0]),
    .fan_on(block26_fan_on),
    .heater(block26_heater),
    .aircon(block26_aircon),
    .fan(block26_fan)
  );

  ref_block27 u27 (
    .sel({block27_sel_hi, block26_aircon}),
    .data0(block27_data0),
    .data1({block27_data1_hi, block26_fan}),
    .data2({block27_data2_hi, block26_heater}),
    .data3(block6_out_any[3:0]),
    .data4({block27_data4_hi, block4_pos}),
    .data5(block27_data5),
    .out(block27_out)
  );

  ref_block28 u28 (
    .a(block28_a),
    .b(block27_out[0]),
    .c(block16_out),
    .d(block2_out_assign),
    .q(block28_q)
  );

  ref_block29 u29 (
    .clk(clk),
    .reset(reset),
    .in(block28_q),
    .out(block29_out)
  );

  ref_block30 u30 (
    .clk(clk),
    .areset(reset),
    .d({block30_d_hi, block29_out}),
    .q(block30_q)
  );

  ref_block31 u31 (
    .code(block30_q),
    .out(block31_out),
    .valid(block31_valid)
  );

  ref_block32 u32 (
    .a(block32_a),
    .b({block32_b_hi, block31_out}),
    .s(block32_s),
    .overflow(block32_overflow)
  );

  ref_block33 u33 (
    .a({block33_a_hi, block32_overflow}),
    .b({block33_b_hi, block32_s}),
    .c({block33_c_hi, block31_valid}),
    .d({block33_d_hi, block15_walk_right}),
    .e({block33_e_hi, block16_out}),
    .f(block33_f),
    .g({block33_g_hi, block4_pos}),
    .h({block33_h_hi, block32_s}),
    .i(block6_out_both[15:0]),
    .sel(block31_out),
    .out(block33_out)
  );

  ref_block34 u34 (
    .in({block34_in_hi, block33_out}),
    .out(block34_out)
  );

  ref_block35 u35 (
    .in({block35_in_hi, block34_out}),
    .out(block35_out)
  );

  ref_block36 u36 (
    .in(block35_out[3:0]),
    .out_and(block36_out_and),
    .out_or(block36_out_or),
    .out_xor(block36_out_xor)
  );

  ref_block37 u37 (
    .a({block37_a_hi, block36_out_xor}),
    .q(block37_q)
  );

  ref_block38 u38 (
    .clk(clk),
    .areset(reset),
    .bump_left(block36_out_and),
    .bump_right(block37_q[0]),
    .ground(block36_out_or),
    .dig(block17_state),
    .walk_left(block38_walk_left),
    .walk_right(block38_walk_right),
    .aaah(block38_aaah),
    .digging(block38_digging)
  );

  ref_block39 u39 (
    .in({block39_in_hi, block38_walk_left}),
    .pos(block39_pos)
  );

  ref_block40 u40 (
    .clk(clk),
    .areset(reset),
    .bump_left(block38_walk_right),
    .bump_right(block38_digging),
    .ground(block39_pos[0]),
    .walk_left(block40_walk_left),
    .walk_right(block40_walk_right),
    .aaah(block40_aaah)
  );

endmodule
