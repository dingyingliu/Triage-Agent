module ref_block1 (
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
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block4 (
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

module ref_block5 (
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

module ref_block6 (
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

module ref_block7 (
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

module ref_block8 (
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

module ref_block9 (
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

module ref_block10 (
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

module ref_block11 (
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

module ref_block12 (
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

module ref_block13 (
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
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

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

module ref_block18 (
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

module ref_block19 (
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

module ref_block20 (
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

module ref_block21 (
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

module ref_block22 (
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

module ref_block23 (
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

module ref_block25 (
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

module ref_block26 (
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

module ref_block27 (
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

module ref_block28 (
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

module ref_block29 (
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

module ref_block30 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'd0};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block31 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block32 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] shr = {1'b0, q[511:1]};
  wire [511:0] shl = {q[510:0], 1'b0};
  wire [511:0] nxt = shl ^ shr;

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      default: q <= nxt;
    endcase
  end

endmodule

module ref_block33 (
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

module ref_block34 (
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

module ref_block35 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[3] | in[2]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block36 (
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

module ref_block37 (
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

module ref_block38 (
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

module ref_block39 (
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

module ref_block40 (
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

module ref_block41 (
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

module ref_block42 (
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

module ref_block43 (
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

  assign z = ~(xr | ar | nxt_x);

endmodule

module ref_block44 (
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

module ref_block45 (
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

module ref_block46 (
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

module ref_block47 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block48 (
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

module RefModule (
  input clk,
  input reset,
  input block1_mode,
  input block1_too_cold,
  input block1_too_hot,
  input block1_fan_on,
  input [30:0] block2_in_hi,
  input [6:0] block5_in_hi,
  input [6:0] block6_d_hi,
  input block11_train_mispredicted,
  input [67:0] block12_in_hi,
  input [98:0] block13_in_hi,
  input block15_in2,
  input block16_state_hi,
  input [509:0] block17_data_hi,
  input [6:0] block18_b_hi,
  input block19_b,
  input block20_ground,
  input block20_dig,
  input block21_b,
  input [98:0] block22_in_hi,
  input [1:0] block23_sel_hi,
  input [2:0] block23_data0_hi,
  input [3:0] block23_data1,
  input [2:0] block23_data2_hi,
  input [3:0] block23_data3,
  input [2:0] block23_data4_hi,
  input [3:0] block23_data5,
  input block24_bump_left,
  input block24_bump_right,
  input block24_ground,
  input block26_bump_left,
  input [1:0] block28_a_hi,
  input [14:0] block29_a_hi,
  input [15:0] block29_b,
  input [15:0] block29_c,
  input [15:0] block29_d,
  input [14:0] block29_e_hi,
  input [14:0] block29_f_hi,
  input [14:0] block29_g_hi,
  input [14:0] block29_h_hi,
  input [2:0] block29_sel_hi,
  input [1022:0] block30_in_hi,
  input [7:0] block30_sel,
  input block31_a,
  input block31_b,
  input block31_c,
  input block32_load,
  input [510:0] block32_data_hi,
  input [6:0] block33_d_hi,
  input block34_a,
  input [6:0] block36_a_hi,
  input [6:0] block36_b_hi,
  input [5:0] block36_c_hi,
  input [6:0] block36_d_hi,
  input block37_p2a,
  input block37_p2c,
  input block38_bump_left,
  input block38_ground,
  input [253:0] block39_in_hi,
  input [2:0] block40_in_hi,
  input block41_a,
  input block41_d,
  input [6:0] block42_d_hi,
  input block45_b,
  input block45_e,
  input [6:0] block46_in_hi,
  input block48_b,
  input block48_c,
  output [24:0] block45_out,
  output block48_q
);

  wire block1_heater;
  wire block1_aircon;
  wire block1_fan;
  wire [31:0] block2_out;
  wire [31:0] block3_out;
  wire block4_f;
  wire block5_done;
  wire [7:0] block6_q;
  wire block7_out;
  wire block8_cout;
  wire block8_sum;
  wire block9_out;
  wire block10_out;
  wire [31:0] block11_predict_history;
  wire block12_out_xor;
  wire [99:0] block13_out_both;
  wire [99:0] block13_out_any;
  wire [99:0] block13_out_different;
  wire [1:0] block14_out;
  wire block15_out;
  wire [1:0] block16_next_state;
  wire block16_out;
  wire [511:0] block17_q;
  wire [7:0] block18_s;
  wire block18_overflow;
  wire block19_q;
  wire block19_state;
  wire block20_walk_left;
  wire block20_walk_right;
  wire block20_aaah;
  wire block20_digging;
  wire block21_out_and;
  wire block21_out_or;
  wire block21_out_xor;
  wire block21_out_nand;
  wire block21_out_nor;
  wire block21_out_xnor;
  wire block21_out_anotb;
  wire [99:0] block22_out;
  wire [3:0] block23_out;
  wire block24_walk_left;
  wire block24_walk_right;
  wire block24_aaah;
  wire block24_digging;
  wire block25_q;
  wire block26_walk_left;
  wire block26_walk_right;
  wire block27_out_assign;
  wire block27_out_always_comb;
  wire block27_out_always_ff;
  wire [15:0] block28_q;
  wire [15:0] block29_out;
  wire [3:0] block30_out;
  wire block31_out;
  wire [511:0] block32_q;
  wire [7:0] block33_q;
  wire block34_out;
  wire block34_out_n;
  wire [1:0] block35_pos;
  wire [7:0] block36_min;
  wire block37_p1y;
  wire block37_p2y;
  wire block38_walk_left;
  wire block38_walk_right;
  wire block38_aaah;
  wire [7:0] block39_out;
  wire block40_out_and;
  wire block40_out_or;
  wire block40_out_xor;
  wire block41_out;
  wire [7:0] block42_q;
  wire block43_z;
  wire block44_Q;
  wire [7:0] block46_out;
  wire [3:0] block47_q;

  ref_block1 u1 (
    .mode(block1_mode),
    .too_cold(block1_too_cold),
    .too_hot(block1_too_hot),
    .fan_on(block1_fan_on),
    .heater(block1_heater),
    .aircon(block1_aircon),
    .fan(block1_fan)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_heater}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in(block2_out[7:0]),
    .out(block3_out)
  );

  ref_block4 u4 (
    .x3(block1_fan),
    .x2(block1_aircon),
    .x1(block3_out[0]),
    .f(block4_f)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .in({block5_in_hi, block4_f}),
    .done(block5_done)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .d({block6_d_hi, block5_done}),
    .q(block6_q)
  );

  ref_block7 u7 (
    .a(block6_q[0]),
    .b(block1_aircon),
    .c(block2_out[0]),
    .out(block7_out)
  );

  ref_block8 u8 (
    .a(block7_out),
    .b(block5_done),
    .cin(block1_fan),
    .cout(block8_cout),
    .sum(block8_sum)
  );

  ref_block9 u9 (
    .clk(clk),
    .areset(reset),
    .in(block8_sum),
    .out(block9_out)
  );

  ref_block10 u10 (
    .clk(clk),
    .reset(reset),
    .in(block8_cout),
    .out(block10_out)
  );

  ref_block11 u11 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block10_out),
    .predict_taken(block9_out),
    .train_mispredicted(block11_train_mispredicted),
    .train_taken(block1_aircon),
    .train_history(block3_out),
    .predict_history(block11_predict_history)
  );

  ref_block12 u12 (
    .in({block12_in_hi, block11_predict_history}),
    .out_and(),
    .out_or(),
    .out_xor(block12_out_xor)
  );

  ref_block13 u13 (
    .in({block13_in_hi, block12_out_xor}),
    .out_both(block13_out_both),
    .out_any(block13_out_any),
    .out_different(block13_out_different)
  );

  ref_block14 u14 (
    .in(block13_out_both[2:0]),
    .out(block14_out)
  );

  ref_block15 u15 (
    .in1(block14_out[0]),
    .in2(block15_in2),
    .in3(block13_out_different[0]),
    .out(block15_out)
  );

  ref_block16 u16 (
    .in(block13_out_any[0]),
    .state({block16_state_hi, block15_out}),
    .next_state(block16_next_state),
    .out(block16_out)
  );

  ref_block17 u17 (
    .clk(clk),
    .load(block16_out),
    .data({block17_data_hi, block16_next_state}),
    .q(block17_q)
  );

  ref_block18 u18 (
    .a(block17_q[7:0]),
    .b({block18_b_hi, block5_done}),
    .s(block18_s),
    .overflow(block18_overflow)
  );

  ref_block19 u19 (
    .clk(clk),
    .a(block18_s[0]),
    .b(block19_b),
    .q(block19_q),
    .state(block19_state)
  );

  ref_block20 u20 (
    .clk(clk),
    .areset(reset),
    .bump_left(block18_overflow),
    .bump_right(block19_q),
    .ground(block20_ground),
    .dig(block20_dig),
    .walk_left(block20_walk_left),
    .walk_right(block20_walk_right),
    .aaah(block20_aaah),
    .digging(block20_digging)
  );

  ref_block21 u21 (
    .a(block20_aaah),
    .b(block21_b),
    .out_and(block21_out_and),
    .out_or(block21_out_or),
    .out_xor(block21_out_xor),
    .out_nand(block21_out_nand),
    .out_nor(block21_out_nor),
    .out_xnor(block21_out_xnor),
    .out_anotb(block21_out_anotb)
  );

  ref_block22 u22 (
    .in({block22_in_hi, block21_out_and}),
    .out(block22_out)
  );

  ref_block23 u23 (
    .sel({block23_sel_hi, block20_digging}),
    .data0({block23_data0_hi, block20_walk_right}),
    .data1(block23_data1),
    .data2({block23_data2_hi, block21_out_xor}),
    .data3(block23_data3),
    .data4({block23_data4_hi, block21_out_or}),
    .data5(block23_data5),
    .out(block23_out)
  );

  ref_block24 u24 (
    .clk(clk),
    .areset(reset),
    .bump_left(block24_bump_left),
    .bump_right(block24_bump_right),
    .ground(block24_ground),
    .dig(block21_out_anotb),
    .walk_left(block24_walk_left),
    .walk_right(block24_walk_right),
    .aaah(block24_aaah),
    .digging(block24_digging)
  );

  ref_block25 u25 (
    .a(block21_out_xnor),
    .b(block21_out_nand),
    .c(block23_out[0]),
    .d(block22_out[0]),
    .q(block25_q)
  );

  ref_block26 u26 (
    .clk(clk),
    .areset(reset),
    .bump_left(block26_bump_left),
    .bump_right(block21_out_nor),
    .walk_left(block26_walk_left),
    .walk_right(block26_walk_right)
  );

  ref_block27 u27 (
    .clk(clk),
    .a(block26_walk_left),
    .b(block24_digging),
    .out_assign(block27_out_assign),
    .out_always_comb(block27_out_always_comb),
    .out_always_ff(block27_out_always_ff)
  );

  ref_block28 u28 (
    .a({block28_a_hi, block27_out_always_ff}),
    .q(block28_q)
  );

  ref_block29 u29 (
    .a({block29_a_hi, block24_walk_left}),
    .b(block29_b),
    .c(block29_c),
    .d(block29_d),
    .e({block29_e_hi, block27_out_always_comb}),
    .f({block29_f_hi, block27_out_assign}),
    .g({block29_g_hi, block24_walk_right}),
    .h({block29_h_hi, block24_aaah}),
    .i(block28_q),
    .sel({block29_sel_hi, block25_q}),
    .out(block29_out)
  );

  ref_block30 u30 (
    .in({block30_in_hi, block20_walk_left}),
    .sel(block30_sel),
    .out(block30_out)
  );

  ref_block31 u31 (
    .a(block31_a),
    .b(block31_b),
    .c(block31_c),
    .d(block26_walk_right),
    .out(block31_out)
  );

  ref_block32 u32 (
    .clk(clk),
    .load(block32_load),
    .data({block32_data_hi, block31_out}),
    .q(block32_q)
  );

  ref_block33 u33 (
    .clk(clk),
    .areset(reset),
    .d({block33_d_hi, block19_state}),
    .q(block33_q)
  );

  ref_block34 u34 (
    .a(block34_a),
    .b(block30_out[0]),
    .c(block32_q[0]),
    .d(block29_out[0]),
    .out(block34_out),
    .out_n(block34_out_n)
  );

  ref_block35 u35 (
    .in(block33_q[3:0]),
    .pos(block35_pos)
  );

  ref_block36 u36 (
    .a({block36_a_hi, block34_out}),
    .b({block36_b_hi, block34_out_n}),
    .c({block36_c_hi, block35_pos}),
    .d({block36_d_hi, block25_q}),
    .min(block36_min)
  );

  ref_block37 u37 (
    .p1a(block36_min[0]),
    .p1b(block30_out[0]),
    .p1c(block1_fan),
    .p1d(block24_walk_right),
    .p1e(block4_f),
    .p1f(block21_out_or),
    .p2a(block37_p2a),
    .p2b(block36_min[0]),
    .p2c(block37_p2c),
    .p2d(block20_digging),
    .p1y(block37_p1y),
    .p2y(block37_p2y)
  );

  ref_block38 u38 (
    .clk(clk),
    .areset(reset),
    .bump_left(block38_bump_left),
    .bump_right(block37_p1y),
    .ground(block38_ground),
    .walk_left(block38_walk_left),
    .walk_right(block38_walk_right),
    .aaah(block38_aaah)
  );

  ref_block39 u39 (
    .in({block39_in_hi, block38_walk_right}),
    .out(block39_out)
  );

  ref_block40 u40 (
    .in({block40_in_hi, block37_p2y}),
    .out_and(block40_out_and),
    .out_or(block40_out_or),
    .out_xor(block40_out_xor)
  );

  ref_block41 u41 (
    .a(block41_a),
    .b(block40_out_xor),
    .c(block40_out_and),
    .d(block41_d),
    .out(block41_out)
  );

  ref_block42 u42 (
    .clk(clk),
    .reset(reset),
    .d({block42_d_hi, block40_out_or}),
    .q(block42_q)
  );

  ref_block43 u43 (
    .clk(clk),
    .x(block38_aaah),
    .z(block43_z)
  );

  ref_block44 u44 (
    .clk(clk),
    .j(block41_out),
    .k(block39_out[0]),
    .Q(block44_Q)
  );

  ref_block45 u45 (
    .a(block38_walk_left),
    .b(block45_b),
    .c(block42_q[0]),
    .d(block43_z),
    .e(block45_e),
    .out(block45_out)
  );

  ref_block46 u46 (
    .in({block46_in_hi, block44_Q}),
    .out(block46_out)
  );

  ref_block47 u47 (
    .clk(clk),
    .reset(reset),
    .q(block47_q)
  );

  ref_block48 u48 (
    .a(block47_q[0]),
    .b(block48_b),
    .c(block48_c),
    .d(block46_out[0]),
    .q(block48_q)
  );

endmodule
