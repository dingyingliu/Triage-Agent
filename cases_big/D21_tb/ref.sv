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

module ref_block3 (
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

module ref_block4 (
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

module ref_block5 (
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

module ref_block6 (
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

module ref_block7 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block8 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block9 (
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

module ref_block10 (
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

module ref_block11 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block12 (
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

module ref_block13 (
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

module ref_block14 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block15 (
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

module ref_block16 (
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

module ref_block17 (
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

module ref_block18 (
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

module ref_block19 (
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

module ref_block20 (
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

module ref_block21 (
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

module ref_block22 (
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

module ref_block23 (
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

module ref_block24 (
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

module ref_block25 (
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

module ref_block26 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block27 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'b0001);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block28 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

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
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block34 (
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

  assign done = oh[2];

endmodule

module ref_block37 (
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

module ref_block38 (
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
      2'd0: r = 7'b0_0_0_1_1_1_0;
      2'b01: r = 7'b0_1_1_1_0_0_0;
      2'b10: r = 7'b0_1_1_1_0_0_1;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule

module ref_block39 (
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

module ref_block40 (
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

module ref_block41 (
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

module ref_block42 (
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

module ref_block43 (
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
        assign out_both[g] = in[g+1] & in[g];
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

module ref_block44 (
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

module ref_block45 (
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

module ref_block46 (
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

module ref_block47 (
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

module ref_block48 (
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

module RefModule (
  input clk,
  input reset,
  input [7:0] block1_in,
  input [28:0] block2_in_hi,
  input block3_load,
  input [479:0] block3_data_hi,
  input [7:0] block4_b,
  input [4:0] block4_c_hi,
  input block5_x2,
  input block7_in1,
  input block7_in2,
  input [2:0] block8_in_hi,
  input block9_a_hi,
  input [2:0] block9_b,
  input [1:0] block10_sel_hi,
  input [3:0] block10_data0,
  input block10_data1_hi,
  input [2:0] block10_data3_hi,
  input [3:0] block10_data5,
  input [3:0] block11_in_hi,
  input block13_b,
  input block14_A_hi,
  input [1:0] block15_a_hi,
  input block17_a,
  input block17_c,
  input block17_d,
  input block18_c,
  input block21_state_hi,
  input [253:0] block22_in_hi,
  input block23_bump_left,
  input block23_ground,
  input block23_dig,
  input block24_train_mispredicted,
  input [30:0] block24_train_history_hi,
  input [2:0] block28_x_hi,
  input [1:0] block29_in_hi,
  input block30_a,
  input block30_b,
  input block30_c,
  input [3:0] block31_code_hi,
  input [95:0] block32_in_hi,
  input [1022:0] block33_in_hi,
  input [7:0] block33_sel,
  input block34_a,
  input block34_b,
  input block35_p1b,
  input block35_p1d,
  input block35_p1e,
  input [6:0] block36_in_hi,
  input block37_mode,
  input block37_fan_on,
  input block38_a,
  input [510:0] block39_data_hi,
  input [6:0] block40_d_hi,
  input [6:0] block41_a_hi,
  input [98:0] block43_in_hi,
  input [15:0] block44_a,
  input [15:0] block44_b,
  input [14:0] block44_d_hi,
  input [15:0] block44_f,
  input [14:0] block44_g_hi,
  input [14:0] block44_i_hi,
  input [2:0] block44_sel_hi,
  input [6:0] block47_d_hi,
  input block48_d,
  output block42_out_always_comb,
  output block45_out_or,
  output block46_out_alwaysblock,
  output [7:0] block47_q,
  output block48_out,
  output block48_out_n
);

  wire [2:0] block1_pos;
  wire [31:0] block2_out;
  wire [511:0] block3_q;
  wire [7:0] block4_min;
  wire block5_f;
  wire block6_z;
  wire block7_out;
  wire [1:0] block8_pos;
  wire [2:0] block9_out_or_bitwise;
  wire block9_out_or_logical;
  wire [5:0] block9_out_not;
  wire [3:0] block10_out;
  wire [31:0] block11_out;
  wire [7:0] block12_out;
  wire block13_q;
  wire block14_z;
  wire [15:0] block15_q;
  wire block16_q;
  wire block16_state;
  wire [24:0] block17_out;
  wire block18_q;
  wire block19_z;
  wire block20_cout;
  wire block20_sum;
  wire [1:0] block21_next_state;
  wire block21_out;
  wire [7:0] block22_out;
  wire block23_walk_left;
  wire block23_walk_right;
  wire block23_aaah;
  wire block23_digging;
  wire [31:0] block24_predict_history;
  wire block25_Q;
  wire block26_out;
  wire [3:0] block27_q;
  wire block28_f;
  wire [1:0] block29_out;
  wire block30_out;
  wire [3:0] block31_out;
  wire block31_valid;
  wire [99:0] block32_out;
  wire [3:0] block33_out;
  wire block34_out;
  wire block35_p1y;
  wire block35_p2y;
  wire block36_done;
  wire block37_heater;
  wire block37_aircon;
  wire block37_fan;
  wire block38_out_and;
  wire block38_out_or;
  wire block38_out_xor;
  wire block38_out_nand;
  wire block38_out_nor;
  wire block38_out_xnor;
  wire block38_out_anotb;
  wire [511:0] block39_q;
  wire [7:0] block40_q;
  wire [7:0] block41_s;
  wire block41_overflow;
  wire block42_out_assign;
  wire block42_out_always_ff;
  wire [99:0] block43_out_both;
  wire [99:0] block43_out_any;
  wire [99:0] block43_out_different;
  wire [15:0] block44_out;
  wire block45_out_and;
  wire block45_out_xor;
  wire block46_out_assign;

  ref_block1 u1 (
    .in(block1_in),
    .pos(block1_pos)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_pos}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .load(block3_load),
    .data({block3_data_hi, block2_out}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .a(block3_q[7:0]),
    .b(block4_b),
    .c({block4_c_hi, block1_pos}),
    .d(block2_out[7:0]),
    .min(block4_min)
  );

  ref_block5 u5 (
    .x3(block4_min[0]),
    .x2(block5_x2),
    .x1(block1_pos[0]),
    .f(block5_f)
  );

  ref_block6 u6 (
    .clk(clk),
    .x(block5_f),
    .z(block6_z)
  );

  ref_block7 u7 (
    .in1(block7_in1),
    .in2(block7_in2),
    .in3(block6_z),
    .out(block7_out)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_out}),
    .pos(block8_pos)
  );

  ref_block9 u9 (
    .a({block9_a_hi, block8_pos}),
    .b(block9_b),
    .out_or_bitwise(block9_out_or_bitwise),
    .out_or_logical(block9_out_or_logical),
    .out_not(block9_out_not)
  );

  ref_block10 u10 (
    .sel({block10_sel_hi, block9_out_or_logical}),
    .data0(block10_data0),
    .data1({block10_data1_hi, block9_out_or_bitwise}),
    .data2(block9_out_not[3:0]),
    .data3({block10_data3_hi, block5_f}),
    .data4(block2_out[3:0]),
    .data5(block10_data5),
    .out(block10_out)
  );

  ref_block11 u11 (
    .in({block11_in_hi, block10_out}),
    .out(block11_out)
  );

  ref_block12 u12 (
    .in(block11_out[7:0]),
    .out(block12_out)
  );

  ref_block13 u13 (
    .a(block12_out[0]),
    .b(block13_b),
    .c(block10_out[0]),
    .d(block2_out[0]),
    .q(block13_q)
  );

  ref_block14 u14 (
    .A({block14_A_hi, block13_q}),
    .B(block9_out_or_bitwise[1:0]),
    .z(block14_z)
  );

  ref_block15 u15 (
    .a({block15_a_hi, block14_z}),
    .q(block15_q)
  );

  ref_block16 u16 (
    .clk(clk),
    .a(block15_q[0]),
    .b(block6_z),
    .q(block16_q),
    .state(block16_state)
  );

  ref_block17 u17 (
    .a(block17_a),
    .b(block16_state),
    .c(block17_c),
    .d(block17_d),
    .e(block16_q),
    .out(block17_out)
  );

  ref_block18 u18 (
    .a(block17_out[0]),
    .b(block3_q[0]),
    .c(block18_c),
    .d(block7_out),
    .q(block18_q)
  );

  ref_block19 u19 (
    .x(block18_q),
    .y(block2_out[0]),
    .z(block19_z)
  );

  ref_block20 u20 (
    .a(block19_z),
    .b(block2_out[0]),
    .cin(block7_out),
    .cout(block20_cout),
    .sum(block20_sum)
  );

  ref_block21 u21 (
    .in(block20_sum),
    .state({block21_state_hi, block20_cout}),
    .next_state(block21_next_state),
    .out(block21_out)
  );

  ref_block22 u22 (
    .in({block22_in_hi, block21_out}),
    .out(block22_out)
  );

  ref_block23 u23 (
    .clk(clk),
    .areset(reset),
    .bump_left(block23_bump_left),
    .bump_right(block21_next_state[0]),
    .ground(block23_ground),
    .dig(block23_dig),
    .walk_left(block23_walk_left),
    .walk_right(block23_walk_right),
    .aaah(block23_aaah),
    .digging(block23_digging)
  );

  ref_block24 u24 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block23_walk_left),
    .predict_taken(block23_walk_right),
    .train_mispredicted(block24_train_mispredicted),
    .train_taken(block22_out[0]),
    .train_history({block24_train_history_hi, block23_aaah}),
    .predict_history(block24_predict_history)
  );

  ref_block25 u25 (
    .clk(clk),
    .j(block24_predict_history[0]),
    .k(block23_digging),
    .Q(block25_Q)
  );

  ref_block26 u26 (
    .a(block25_Q),
    .b(block8_pos[0]),
    .c(block10_out[0]),
    .d(block4_min[0]),
    .out(block26_out)
  );

  ref_block27 u27 (
    .clk(clk),
    .reset(reset),
    .q(block27_q)
  );

  ref_block28 u28 (
    .x({block28_x_hi, block26_out}),
    .f(block28_f)
  );

  ref_block29 u29 (
    .in({block29_in_hi, block28_f}),
    .out(block29_out)
  );

  ref_block30 u30 (
    .a(block30_a),
    .b(block30_b),
    .c(block30_c),
    .d(block29_out[0]),
    .out(block30_out)
  );

  ref_block31 u31 (
    .code({block31_code_hi, block27_q}),
    .out(block31_out),
    .valid(block31_valid)
  );

  ref_block32 u32 (
    .in({block32_in_hi, block31_out}),
    .out(block32_out)
  );

  ref_block33 u33 (
    .in({block33_in_hi, block30_out}),
    .sel(block33_sel),
    .out(block33_out)
  );

  ref_block34 u34 (
    .a(block34_a),
    .b(block34_b),
    .c(block31_valid),
    .out(block34_out)
  );

  ref_block35 u35 (
    .p1a(block32_out[0]),
    .p1b(block35_p1b),
    .p1c(block34_out),
    .p1d(block35_p1d),
    .p1e(block35_p1e),
    .p1f(block33_out[0]),
    .p2a(block22_out[0]),
    .p2b(block1_pos[0]),
    .p2c(block6_z),
    .p2d(block31_valid),
    .p1y(block35_p1y),
    .p2y(block35_p2y)
  );

  ref_block36 u36 (
    .clk(clk),
    .reset(reset),
    .in({block36_in_hi, block35_p2y}),
    .done(block36_done)
  );

  ref_block37 u37 (
    .mode(block37_mode),
    .too_cold(block35_p1y),
    .too_hot(block36_done),
    .fan_on(block37_fan_on),
    .heater(block37_heater),
    .aircon(block37_aircon),
    .fan(block37_fan)
  );

  ref_block38 u38 (
    .a(block38_a),
    .b(block37_heater),
    .out_and(block38_out_and),
    .out_or(block38_out_or),
    .out_xor(block38_out_xor),
    .out_nand(block38_out_nand),
    .out_nor(block38_out_nor),
    .out_xnor(block38_out_xnor),
    .out_anotb(block38_out_anotb)
  );

  ref_block39 u39 (
    .clk(clk),
    .load(block38_out_xor),
    .data({block39_data_hi, block38_out_nand}),
    .q(block39_q)
  );

  ref_block40 u40 (
    .clk(clk),
    .areset(reset),
    .d({block40_d_hi, block37_aircon}),
    .q(block40_q)
  );

  ref_block41 u41 (
    .a({block41_a_hi, block38_out_or}),
    .b(block40_q),
    .s(block41_s),
    .overflow(block41_overflow)
  );

  ref_block42 u42 (
    .clk(clk),
    .a(block38_out_nor),
    .b(block38_out_and),
    .out_assign(block42_out_assign),
    .out_always_comb(block42_out_always_comb),
    .out_always_ff(block42_out_always_ff)
  );

  ref_block43 u43 (
    .in({block43_in_hi, block37_fan}),
    .out_both(block43_out_both),
    .out_any(block43_out_any),
    .out_different(block43_out_different)
  );

  ref_block44 u44 (
    .a(block44_a),
    .b(block44_b),
    .c(block43_out_any[15:0]),
    .d({block44_d_hi, block38_out_anotb}),
    .e(block39_q[15:0]),
    .f(block44_f),
    .g({block44_g_hi, block41_overflow}),
    .h(block43_out_both[15:0]),
    .i({block44_i_hi, block38_out_xnor}),
    .sel({block44_sel_hi, block42_out_always_ff}),
    .out(block44_out)
  );

  ref_block45 u45 (
    .in(block43_out_different[3:0]),
    .out_and(block45_out_and),
    .out_or(block45_out_or),
    .out_xor(block45_out_xor)
  );

  ref_block46 u46 (
    .a(block45_out_xor),
    .b(block41_s[0]),
    .out_assign(block46_out_assign),
    .out_alwaysblock(block46_out_alwaysblock)
  );

  ref_block47 u47 (
    .clk(clk),
    .reset(reset),
    .d({block47_d_hi, block45_out_and}),
    .q(block47_q)
  );

  ref_block48 u48 (
    .a(block44_out[0]),
    .b(block42_out_assign),
    .c(block46_out_assign),
    .d(block48_d),
    .out(block48_out),
    .out_n(block48_out_n)
  );

endmodule
