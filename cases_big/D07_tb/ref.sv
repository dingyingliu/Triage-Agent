module ref_block1 (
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

module ref_block2 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block3 (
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

module ref_block4 (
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

module ref_block5 (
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

module ref_block6 (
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

module ref_block9 (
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

module ref_block10 (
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

module ref_block11 (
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

module ref_block12 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block13 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block14 (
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

module ref_block15 (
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

module ref_block16 (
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

module ref_block17 (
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

module ref_block18 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (a > b) ? b : a;
  wire [7:0] lo_cd = (d < c) ? d : c;
  assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;

endmodule

module ref_block19 (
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

module ref_block20 (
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

module ref_block21 (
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

module ref_block22 (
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

module ref_block23 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block24 (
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

module ref_block25 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block26 (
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

module ref_block27 (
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

module ref_block28 (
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

module ref_block31 (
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

module ref_block32 (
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
      2'd2: begin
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

module ref_block34 (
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

module ref_block35 (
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

module ref_block36 (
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

module ref_block37 (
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

module ref_block38 (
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

module ref_block39 (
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

module ref_block42 (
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

module ref_block43 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block44 (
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

module ref_block45 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block46 (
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

module ref_block47 (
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
  input block1_bump_left,
  input block1_bump_right,
  input block1_ground,
  input [6:0] block2_in_hi,
  input [1:0] block3_b_hi,
  input block4_a,
  input [1:0] block5_d_hi,
  input block6_c,
  input [6:0] block8_in_hi,
  input block9_b,
  input [74:0] block10_in_hi,
  input block14_predict_valid,
  input block14_predict_taken,
  input block14_train_mispredicted,
  input [31:0] block14_train_history,
  input block15_j,
  input [1:0] block17_in_hi,
  input [5:0] block18_a_hi,
  input [7:0] block18_b,
  input [6:0] block18_c_hi,
  input [3:0] block18_d_hi,
  input block20_x2,
  input [98:0] block21_in_hi,
  input block22_in,
  input block22_state_hi,
  input block23_B_hi,
  input block24_bump_left,
  input block25_b,
  input [253:0] block26_in_hi,
  input [510:0] block28_data_hi,
  input block29_a,
  input block30_bump_left,
  input block31_mode,
  input [510:0] block32_data_hi,
  input block33_bump_left,
  input block33_ground,
  input block37_b,
  input block37_c,
  input block38_a,
  input block39_p1b,
  input block39_p1e,
  input block39_p2a,
  input block39_p2c,
  input block39_p2d,
  input [6:0] block40_d_hi,
  input block41_b,
  input [6:0] block42_in_hi,
  input block43_in_hi,
  input block44_a,
  input [1022:0] block45_in_hi,
  input [7:0] block45_sel,
  input [30:0] block46_in_hi,
  input [98:0] block47_in_hi,
  output [1:0] block43_pos,
  output block44_out_nand,
  output block44_out_anotb,
  output [3:0] block45_out,
  output [99:0] block47_out,
  output block48_out,
  output block48_out_n
);

  wire block1_walk_left;
  wire block1_walk_right;
  wire block1_aaah;
  wire [31:0] block2_out;
  wire [2:0] block3_out_or_bitwise;
  wire block3_out_or_logical;
  wire [5:0] block3_out_not;
  wire block4_out;
  wire [7:0] block5_q;
  wire block6_q;
  wire block7_out;
  wire [7:0] block8_out;
  wire [24:0] block9_out;
  wire [99:0] block10_out_both;
  wire [99:0] block10_out_any;
  wire [99:0] block10_out_different;
  wire block11_done;
  wire [3:0] block12_q;
  wire block13_f;
  wire [31:0] block14_predict_history;
  wire block15_Q;
  wire block16_z;
  wire [1:0] block17_out;
  wire [7:0] block18_min;
  wire [3:0] block19_out;
  wire block19_valid;
  wire block20_f;
  wire block21_out_xor;
  wire [1:0] block22_next_state;
  wire block22_out;
  wire block23_z;
  wire block24_walk_left;
  wire block24_walk_right;
  wire block24_aaah;
  wire block24_digging;
  wire block25_out;
  wire [7:0] block26_out;
  wire block27_out;
  wire [511:0] block28_q;
  wire block29_out_assign;
  wire block29_out_always_comb;
  wire block29_out_always_ff;
  wire block30_walk_left;
  wire block30_walk_right;
  wire block31_heater;
  wire block31_aircon;
  wire block31_fan;
  wire [511:0] block32_q;
  wire block33_walk_left;
  wire block33_walk_right;
  wire block33_aaah;
  wire block33_digging;
  wire [15:0] block34_q;
  wire block35_z;
  wire [7:0] block36_q;
  wire block37_out;
  wire block38_q;
  wire block39_p1y;
  wire block39_p2y;
  wire [7:0] block40_q;
  wire block41_out_assign;
  wire block41_out_alwaysblock;
  wire [2:0] block42_pos;
  wire block44_out_and;
  wire block44_out_or;
  wire block44_out_xor;
  wire block44_out_nor;
  wire block44_out_xnor;
  wire [31:0] block46_out;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .bump_left(block1_bump_left),
    .bump_right(block1_bump_right),
    .ground(block1_ground),
    .walk_left(block1_walk_left),
    .walk_right(block1_walk_right),
    .aaah(block1_aaah)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_walk_right}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a(block2_out[2:0]),
    .b({block3_b_hi, block1_aaah}),
    .out_or_bitwise(block3_out_or_bitwise),
    .out_or_logical(block3_out_or_logical),
    .out_not(block3_out_not)
  );

  ref_block4 u4 (
    .a(block4_a),
    .b(block3_out_or_logical),
    .c(block3_out_or_bitwise[0]),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .d({block5_d_hi, block3_out_not}),
    .q(block5_q)
  );

  ref_block6 u6 (
    .a(block1_walk_left),
    .b(block4_out),
    .c(block6_c),
    .d(block5_q[0]),
    .q(block6_q)
  );

  ref_block7 u7 (
    .in1(block6_q),
    .in2(block3_out_or_bitwise[0]),
    .in3(block3_out_or_bitwise[0]),
    .out(block7_out)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_out}),
    .out(block8_out)
  );

  ref_block9 u9 (
    .a(block8_out[0]),
    .b(block9_b),
    .c(block3_out_or_bitwise[0]),
    .d(block8_out[0]),
    .e(block3_out_or_logical),
    .out(block9_out)
  );

  ref_block10 u10 (
    .in({block10_in_hi, block9_out}),
    .out_both(block10_out_both),
    .out_any(block10_out_any),
    .out_different(block10_out_different)
  );

  ref_block11 u11 (
    .clk(clk),
    .reset(reset),
    .in(block10_out_both[7:0]),
    .done(block11_done)
  );

  ref_block12 u12 (
    .clk(clk),
    .reset(reset),
    .q(block12_q)
  );

  ref_block13 u13 (
    .x(block10_out_different[3:0]),
    .f(block13_f)
  );

  ref_block14 u14 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block14_predict_valid),
    .predict_taken(block14_predict_taken),
    .train_mispredicted(block14_train_mispredicted),
    .train_taken(block10_out_any[0]),
    .train_history(block14_train_history),
    .predict_history(block14_predict_history)
  );

  ref_block15 u15 (
    .clk(clk),
    .j(block15_j),
    .k(block13_f),
    .Q(block15_Q)
  );

  ref_block16 u16 (
    .x(block15_Q),
    .y(block14_predict_history[0]),
    .z(block16_z)
  );

  ref_block17 u17 (
    .in({block17_in_hi, block11_done}),
    .out(block17_out)
  );

  ref_block18 u18 (
    .a({block18_a_hi, block17_out}),
    .b(block18_b),
    .c({block18_c_hi, block16_z}),
    .d({block18_d_hi, block12_q}),
    .min(block18_min)
  );

  ref_block19 u19 (
    .code(block18_min),
    .out(block19_out),
    .valid(block19_valid)
  );

  ref_block20 u20 (
    .x3(block19_valid),
    .x2(block20_x2),
    .x1(block19_out[0]),
    .f(block20_f)
  );

  ref_block21 u21 (
    .in({block21_in_hi, block20_f}),
    .out_and(),
    .out_or(),
    .out_xor(block21_out_xor)
  );

  ref_block22 u22 (
    .in(block22_in),
    .state({block22_state_hi, block21_out_xor}),
    .next_state(block22_next_state),
    .out(block22_out)
  );

  ref_block23 u23 (
    .A(block22_next_state),
    .B({block23_B_hi, block22_out}),
    .z(block23_z)
  );

  ref_block24 u24 (
    .clk(clk),
    .areset(reset),
    .bump_left(block24_bump_left),
    .bump_right(block23_z),
    .ground(block6_q),
    .dig(block15_Q),
    .walk_left(block24_walk_left),
    .walk_right(block24_walk_right),
    .aaah(block24_aaah),
    .digging(block24_digging)
  );

  ref_block25 u25 (
    .a(block24_digging),
    .b(block25_b),
    .c(block24_walk_left),
    .d(block24_walk_right),
    .out(block25_out)
  );

  ref_block26 u26 (
    .in({block26_in_hi, block25_out}),
    .out(block26_out)
  );

  ref_block27 u27 (
    .clk(clk),
    .reset(reset),
    .in(block26_out[0]),
    .out(block27_out)
  );

  ref_block28 u28 (
    .clk(clk),
    .load(block27_out),
    .data({block28_data_hi, block24_aaah}),
    .q(block28_q)
  );

  ref_block29 u29 (
    .clk(clk),
    .a(block29_a),
    .b(block28_q[0]),
    .out_assign(block29_out_assign),
    .out_always_comb(block29_out_always_comb),
    .out_always_ff(block29_out_always_ff)
  );

  ref_block30 u30 (
    .clk(clk),
    .areset(reset),
    .bump_left(block30_bump_left),
    .bump_right(block29_out_always_ff),
    .walk_left(block30_walk_left),
    .walk_right(block30_walk_right)
  );

  ref_block31 u31 (
    .mode(block31_mode),
    .too_cold(block29_out_assign),
    .too_hot(block30_walk_right),
    .fan_on(block29_out_always_comb),
    .heater(block31_heater),
    .aircon(block31_aircon),
    .fan(block31_fan)
  );

  ref_block32 u32 (
    .clk(clk),
    .load(block31_heater),
    .data({block32_data_hi, block31_aircon}),
    .q(block32_q)
  );

  ref_block33 u33 (
    .clk(clk),
    .areset(reset),
    .bump_left(block33_bump_left),
    .bump_right(block30_walk_left),
    .ground(block33_ground),
    .dig(block31_fan),
    .walk_left(block33_walk_left),
    .walk_right(block33_walk_right),
    .aaah(block33_aaah),
    .digging(block33_digging)
  );

  ref_block34 u34 (
    .a(block32_q[2:0]),
    .q(block34_q)
  );

  ref_block35 u35 (
    .clk(clk),
    .x(block33_walk_left),
    .z(block35_z)
  );

  ref_block36 u36 (
    .clk(clk),
    .reset(reset),
    .d(block34_q[7:0]),
    .q(block36_q)
  );

  ref_block37 u37 (
    .a(block35_z),
    .b(block37_b),
    .c(block37_c),
    .d(block36_q[0]),
    .out(block37_out)
  );

  ref_block38 u38 (
    .a(block38_a),
    .b(block33_aaah),
    .c(block37_out),
    .d(block33_walk_right),
    .q(block38_q)
  );

  ref_block39 u39 (
    .p1a(block33_digging),
    .p1b(block39_p1b),
    .p1c(block38_q),
    .p1d(block33_walk_right),
    .p1e(block39_p1e),
    .p1f(block3_out_or_logical),
    .p2a(block39_p2a),
    .p2b(block3_out_or_logical),
    .p2c(block39_p2c),
    .p2d(block39_p2d),
    .p1y(block39_p1y),
    .p2y(block39_p2y)
  );

  ref_block40 u40 (
    .clk(clk),
    .areset(reset),
    .d({block40_d_hi, block39_p2y}),
    .q(block40_q)
  );

  ref_block41 u41 (
    .a(block40_q[0]),
    .b(block41_b),
    .out_assign(block41_out_assign),
    .out_alwaysblock(block41_out_alwaysblock)
  );

  ref_block42 u42 (
    .in({block42_in_hi, block39_p1y}),
    .pos(block42_pos)
  );

  ref_block43 u43 (
    .in({block43_in_hi, block42_pos}),
    .pos(block43_pos)
  );

  ref_block44 u44 (
    .a(block44_a),
    .b(block41_out_assign),
    .out_and(block44_out_and),
    .out_or(block44_out_or),
    .out_xor(block44_out_xor),
    .out_nand(block44_out_nand),
    .out_nor(block44_out_nor),
    .out_xnor(block44_out_xnor),
    .out_anotb(block44_out_anotb)
  );

  ref_block45 u45 (
    .in({block45_in_hi, block41_out_alwaysblock}),
    .sel(block45_sel),
    .out(block45_out)
  );

  ref_block46 u46 (
    .in({block46_in_hi, block44_out_xnor}),
    .out(block46_out)
  );

  ref_block47 u47 (
    .in({block47_in_hi, block44_out_nor}),
    .out(block47_out)
  );

  ref_block48 u48 (
    .a(block44_out_and),
    .b(block44_out_xor),
    .c(block46_out[0]),
    .d(block44_out_or),
    .out(block48_out),
    .out_n(block48_out_n)
  );

endmodule
