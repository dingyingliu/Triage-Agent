module ref_block1 (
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
      assign out_different[g] = up_shift[g] ^ in[g];
    end
  endgenerate

endmodule

module ref_block2 (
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

  localparam [2:0] SL=3'd0, SR=3'd1, FL=3'd2, FR=3'd3, DL=3'd4, DR=3'd5, DD=3'd6;

  reg [2:0] cur = SL;
  reg [2:0] nxt;
  reg [4:0] cnt = 5'b00000;

  wire falling = (cur == FL) || (cur == FR);
  wire long_fall = (cnt >= 5'b10100);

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
      if (cnt < 5'b10100) cnt <= cnt + 5'd1;
    end else cnt <= 5'b00000;
  end

  assign walk_left = (cur == SL);
  assign walk_right = (cur == SR);
  assign aaah = falling;
  assign digging = (cur == DL) || (cur == DR);

endmodule

module ref_block4 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'd0: Q <= Q;
      2'd1: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block5 (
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
      4'b1001, 4'd10, 4'b1100, 4'b1111: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign q = ~res;

endmodule

module ref_block6 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (a > b) ? b : a;
  wire [7:0] lo_cd = (c > d) ? d : c;
  assign min = (lo_ab > lo_cd) ? lo_cd : lo_ab;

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
      3'd0: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign out = res;

endmodule

module ref_block8 (
  input a,
  input b,
  input c,
  output out
);

  wire [2:0] packed_in = {a, b, c};
  reg res;

  always @* begin
    case (packed_in)
      3'd0: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign out = res;

endmodule

module ref_block9 (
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

module ref_block10 (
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

  assign walk_left = ~dir & ~fall;
  assign walk_right = ~fall & dir;
  assign aaah = fall;

endmodule

module ref_block11 (
  input [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[0] = 16'd4658;
  assign lut[1] = 16'haee0;
  assign lut[2] = 16'h27d4;
  assign lut[3] = 16'h5a0e;
  assign lut[4] = 16'h2066;
  assign lut[5] = 16'b0110010011001110;
  assign lut[6] = 16'b1100010100100110;
  assign lut[7] = 16'd12057;

  assign q = lut[a];

endmodule

module ref_block12 (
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

module ref_block13 (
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
      4'd1: r = 1'b1;
      4'h2: r = 1'b1;
      4'b0011: r = 1'b1;
      4'd4: r = 1'b1;
      4'b0101: r = 1'b0;
      4'd6: r = 1'b1;
      4'b0111: r = 1'b1;
      4'h8: r = 1'b1;
      4'b1001: r = 1'b1;
      4'd10: r = 1'b1;
      4'd11: r = 1'b0;
      4'hc: r = 1'b0;
      4'd13: r = 1'b0;
      4'b1110: r = 1'b0;
      4'b1111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign out = (~b & ~c) | (~d & ~a) | (a & c & d) | (b & c & d);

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
  assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;

endmodule

module ref_block15 (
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
      3'd2: next_state = 2'd2;
      3'd3: next_state = 2'd1;
      3'b100: next_state = 2'd0;
      3'b101: next_state = 2'b11;
      3'b110: next_state = 2'd2;
      3'd7: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module ref_block16 (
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

  assign out_and = (ones_count == 7'b1100100);
  assign out_or  = (ones_count != 7'b0000000);
  assign out_xor = ones_count[0];

endmodule

module ref_block17 (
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

module ref_block18 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] lft = {1'b0, q[511:1]};
  wire [511:0] rgt = {q[510:0], 1'b0};
  wire [511:0] nxt = ~((lft & q & rgt) | (~rgt & ~q));

  always @(posedge clk) begin
    q <= load ? data : nxt;
  end

endmodule

module ref_block19 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter A=0, B=1, C=2, D=3;

  always @* begin
    case ({state, in})
      3'b000: next_state = 2'd0;
      3'b001: next_state = 2'b01;
      3'b010: next_state = 2'd2;
      3'd3: next_state = 2'd1;
      3'b100: next_state = 2'b00;
      3'd5: next_state = 2'd3;
      3'b110: next_state = 2'd2;
      3'd7: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module ref_block20 (
  input clk,
  input in,
  input reset,
  output out
);

  reg [1:0] cur = 2'b00;
  reg [1:0] nxt;

  always @* begin
    case ({cur, in})
      3'b000: nxt = 2'd0;
      3'd1: nxt = 2'd1;
      3'd2: nxt = 2'd2;
      3'b011: nxt = 2'b01;
      3'b100: nxt = 2'd0;
      3'b101: nxt = 2'd3;
      3'b110: nxt = 2'b10;
      3'b111: nxt = 2'b01;
    endcase
  end

  always @(posedge clk) begin
    cur <= reset ? 2'b00 : nxt;
  end

  assign out = &cur;

endmodule

module ref_block21 (
  input clk,
  input [7:0] d,
  input areset,
  output [7:0] q
);

  reg [7:0] stored = 8'd0;

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: stored <= 8'b00000000;
      default: stored <= d;
    endcase
  end

  assign q = stored;

endmodule

module ref_block22 (
  input clk,
  input [7:0] d,
  input areset,
  output [7:0] q
);

  reg [7:0] stored = 8'b00000000;

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: stored <= 8'b00000000;
      default: stored <= d;
    endcase
  end

  assign q = stored;

endmodule

module ref_block23 (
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

module ref_block24 (
  input x3,
  input x2,
  input x1,
  output f
);

  wire [2:0] sel = {x3, x2, x1};
  reg r;

  always @* begin
    case (sel)
      3'b010, 3'd3, 3'b101, 3'b111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign f = r;

endmodule

module ref_block25 (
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
      2'd1: r = 7'b0_1_1_1_0_0_0;
      2'd2: r = 7'b0_1_1_1_0_0_1;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule

module ref_block26 (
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

module ref_block27 (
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

  assign walk_left = ~dir & ~fall;
  assign walk_right = dir & ~fall;
  assign aaah = fall;

endmodule

module ref_block28 (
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
  assign fan = a_r | h_r | fan_on;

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
        else if (dig) nm = 2'b10;
        else if (dir ? bump_right : bump_left) begin
          nd = ~dir;
        end
      end
      2'd1: begin
        if (ground) nm = 2'd0;
      end
      default: begin
        if (!ground) nm = 2'b01;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      mode <= 2'b00;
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
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block32 (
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
      2'd2, 2'b11: nxt = {train_history[30:0], train_taken};
      2'd1:        nxt = {predict_history[30:0], predict_taken};
      default:      nxt = predict_history;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset)
      predict_history = 32'h00000000;
    else
      predict_history <= nxt;
  end

endmodule

module ref_block33 (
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

module ref_block34 (
  input [254:0] in,
  output [7:0] out
);

  function automatic [7:0] cnt8(input [7:0] v);
    integer k;
    begin
      cnt8 = 8'h00;
      for (k = 0; k < 8; k = k + 1)
        cnt8 = cnt8 + {7'b0000000, v[k]};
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

module ref_block36 (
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
      2'b00: r = 7'd14;
      2'b01: r = 7'd56;
      2'b10: r = 7'd57;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule

module ref_block37 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block38 (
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
      3'b010: nxt = 2'b10;
      3'b011: nxt = 2'd1;
      3'b100: nxt = 2'd0;
      3'b101: nxt = 2'b11;
      3'b110: nxt = 2'b10;
      3'b111: nxt = 2'd1;
    endcase
  end

  always @(posedge clk) begin
    cur <= reset ? 2'd0 : nxt;
  end

  assign out = &cur;

endmodule

module ref_block39 (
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

module ref_block40 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block41 (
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

module ref_block42 (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  reg mem;
  wire nxt;

  assign nxt = (b & a) | (mem & (a | b));

  always @(posedge clk) begin
    mem <= nxt;
  end

  assign q = a ^ b ^ mem;
  assign state = mem;

endmodule

module ref_block43 (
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

module ref_block44 (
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
  wire t_def = p1e & p1d & p1f;
  wire t_ab = p2b & p2a;
  wire t_cd = p2d & p2c;

  assign p1y = ~(~t_abc & ~t_def);
  assign p2y = ~(~t_cd & ~t_ab);

endmodule

module ref_block45 (
  input [2:0] in,
  output [1:0] out
);

  reg [1:0] result;

  always @* begin
    case (in)
      3'b000: result = 2'd0;
      3'd1: result = 2'd1;
      3'b010: result = 2'd1;
      3'b100: result = 2'd1;
      3'b011: result = 2'b10;
      3'b101: result = 2'b10;
      3'b110: result = 2'd2;
      default: result = 2'b11;
    endcase
  end

  assign out = result;

endmodule

module ref_block46 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[1] & ~in[0] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block47 (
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
      2'd2, 2'b11: nxt = {train_history[30:0], train_taken};
      2'd1:        nxt = {predict_history[30:0], predict_taken};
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

module ref_block48 (
  input [2:0] in,
  output [1:0] out
);

  reg [1:0] result;

  always @* begin
    case (in)
      3'b000: result = 2'b00;
      3'b001: result = 2'd1;
      3'b010: result = 2'd1;
      3'd4: result = 2'd1;
      3'd3: result = 2'd2;
      3'd5: result = 2'd2;
      3'b110: result = 2'b10;
      default: result = 2'b11;
    endcase
  end

  assign out = result;

endmodule

module ref_block49 (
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
        assign out_any[g] = in[g-1] | in[g];
      end
      assign out_different[g] = up_shift[g] ^ in[g];
    end
  endgenerate

endmodule

module ref_block50 (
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

module ref_block51 (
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
      acc = acc + {6'b000000, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'b1100100);
  assign out_or  = (ones_count != 7'd0);
  assign out_xor = ones_count[0];

endmodule

module ref_block52 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block53 (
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

module ref_block54 (
  input x,
  input y,
  output z
);

  reg result;

  always @* begin
    case ({x, y})
      2'd2:   result = 1'b1;
      default: result = 1'b0;
    endcase
  end

  assign z = result;

endmodule

module ref_block55 (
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

module ref_block56 (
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

module ref_block57 (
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

module ref_block58 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block59 (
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
        if (!ground) nm = 2'b01;
        else if (dig) nm = 2'b10;
        else if (dir ? bump_right : bump_left) begin
          nd = ~dir;
        end
      end
      2'd1: begin
        if (ground) nm = 2'b00;
      end
      default: begin
        if (!ground) nm = 2'b01;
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

  assign walk_left = (mode == 2'b00) & ~dir;
  assign walk_right = (mode == 2'b00) & dir;
  assign aaah = (mode == 2'd1);
  assign digging = (mode == 2'd2);

endmodule

module ref_block60 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [6:0] ones_count;
  integer idx;
  reg [6:0] acc;

  always @* begin
    acc = 7'b0000000;
    for (idx = 0; idx < 100; idx = idx + 1)
      acc = acc + {6'b000000, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'b1100100);
  assign out_or  = (ones_count != 7'd0);
  assign out_xor = ones_count[0];

endmodule

module ref_block61 (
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

module ref_block62 (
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
      acc = acc + {6'b000000, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'd100);
  assign out_or  = (ones_count != 7'd0);
  assign out_xor = ones_count[0];

endmodule

module ref_block63 (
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

module ref_block64 (
  input clk,
  input x,
  output z
);

  reg xr = 1'b0;
  reg ar = 1'b0;
  reg orr = 1'b0;

  wire nxt_x  = x ^ xr;
  wire nxt_a  = ~ar & x;
  wire nxt_o  = x | ~orr;

  always @(posedge clk) begin
    xr  <= nxt_x;
    ar  <= nxt_a;
    orr <= nxt_o;
  end

  assign z = ~(ar | xr | orr);

endmodule

module ref_block65 (
  input x,
  input y,
  output z
);

  reg result;

  always @* begin
    case ({x, y})
      2'd2:   result = 1'b1;
      default: result = 1'b0;
    endcase
  end

  assign z = result;

endmodule

module ref_block66 (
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

module ref_block67 (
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
  logic [1:0] mode = 2'b00;

  logic nd;
  logic [1:0] nm;

  always_comb begin
    nd = dir;
    nm = mode;
    case (mode)
      2'd0: begin
        if (!ground) nm = 2'd1;
        else if (dig) nm = 2'b10;
        else if (dir ? bump_right : bump_left) begin
          nd = ~dir;
        end
      end
      2'd1: begin
        if (ground) nm = 2'b00;
      end
      default: begin
        if (!ground) nm = 2'd1;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      mode <= 2'b00;
    end else begin
      dir <= nd;
      mode <= nm;
    end
  end

  assign walk_left = (mode == 2'b00) & ~dir;
  assign walk_right = (mode == 2'd0) & dir;
  assign aaah = (mode == 2'd1);
  assign digging = (mode == 2'd2);

endmodule

module ref_block68 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire diff = (b | a) & ~(a & b);

  assign out_assign = diff;

  always @* begin
    case ({a, b})
      2'd1, 2'b10: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule

module ref_block69 (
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

module ref_block70 (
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
  assign pick[7] = 4'h0;

  assign out = pick[sel];

endmodule

module ref_block71 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block72 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~b | ~a);

  always @(*) begin
    case ({a, b})
      2'd3: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block73 (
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
  wire t_def = p1e & p1d & p1f;
  wire t_ab = p2a & p2b;
  wire t_cd = p2d & p2c;

  assign p1y = ~(~t_def & ~t_abc);
  assign p2y = ~(~t_cd & ~t_ab);

endmodule

module ref_block74 (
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

module ref_block75 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block76 (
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
      4'h0: r = 1'b1;
      4'd1: r = 1'b1;
      4'h2: r = 1'b1;
      4'b0011: r = 1'b1;
      4'd4: r = 1'b1;
      4'b0101: r = 1'b0;
      4'b0110: r = 1'b1;
      4'd7: r = 1'b1;
      4'd8: r = 1'b1;
      4'b1001: r = 1'b1;
      4'b1010: r = 1'b1;
      4'b1011: r = 1'b0;
      4'b1100: r = 1'b0;
      4'b1101: r = 1'b0;
      4'b1110: r = 1'b0;
      4'hf: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign out = (~c & ~b) | (~d & ~a) | (a & c & d) | (b & c & d);

endmodule

module ref_block77 (
  input clk,
  input [7:0] d,
  input areset,
  output [7:0] q
);

  reg [7:0] stored = 8'b00000000;

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: stored <= 8'd0;
      default: stored <= d;
    endcase
  end

  assign q = stored;

endmodule

module ref_block78 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire left_any;
  wire right_any;

  assign left_any  = ~(~a & ~b);
  assign right_any = ~(~d & ~c);
  assign q = left_any & right_any;

endmodule

module ref_block79 (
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

module ref_block80 (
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
    if (reset) oh <= 4'h1;
    else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
  end

  assign done = oh[3];

endmodule

module ref_block81 (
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

module ref_block82 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = B ^ A;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block83 (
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

module ref_block84 (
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

module ref_block85 (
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
  wire long_fall = (cnt >= 5'b10100);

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
      if (cnt < 5'd20) cnt <= cnt + 5'b00001;
    end else cnt <= 5'd0;
  end

  assign walk_left = (cur == SL);
  assign walk_right = (cur == SR);
  assign aaah = falling;
  assign digging = (cur == DL) || (cur == DR);

endmodule

module ref_block86 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'd0: Q <= Q;
      2'b01: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'd3: Q <= ~Q;
    endcase
  end

endmodule

module ref_block87 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter A=0, B=1, C=2, D=3;

  always @* begin
    case ({state, in})
      3'b000: next_state = 2'b00;
      3'd1: next_state = 2'd1;
      3'b010: next_state = 2'b10;
      3'b011: next_state = 2'b01;
      3'b100: next_state = 2'b00;
      3'b101: next_state = 2'd3;
      3'd6: next_state = 2'd2;
      3'b111: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module ref_block88 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block89 (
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
      3'b111: next_state = 2'b01;
    endcase
  end

  assign out = &state;

endmodule

module ref_block90 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block91 (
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
      4'h0: r = 1'b1;
      4'b0001: r = 1'b1;
      4'd2: r = 1'b1;
      4'b0011: r = 1'b1;
      4'b0100: r = 1'b1;
      4'b0101: r = 1'b0;
      4'b0110: r = 1'b1;
      4'd7: r = 1'b1;
      4'd8: r = 1'b1;
      4'b1001: r = 1'b1;
      4'd10: r = 1'b1;
      4'b1011: r = 1'b0;
      4'b1100: r = 1'b0;
      4'd13: r = 1'b0;
      4'b1110: r = 1'b0;
      4'b1111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign out = (~c & ~b) | (~d & ~a) | (c & a & d) | (b & c & d);

endmodule

module ref_block92 (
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
      predict_history = 32'b00000000000000000000000000000000;
    else
      predict_history <= nxt;
  end

endmodule

module ref_block93 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'b00: Q <= Q;
      2'd1: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block94 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block95 (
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
      cur <= 2'b00;
    else
      cur <= nxt;
  end

  assign out = &cur;

endmodule

module ref_block96 (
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
  assign fan = a_r | h_r | fan_on;

endmodule

module ref_block97 (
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

module ref_block98 (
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
      assign out_different[g] = up_shift[g] ^ in[g];
    end
  endgenerate

endmodule

module ref_block99 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire left_any;
  wire right_any;

  assign left_any  = ~(~b & ~a);
  assign right_any = ~(~c & ~d);
  assign q = right_any & left_any;

endmodule

module ref_block100 (
  input clk,
  input in,
  input areset,
  output out
);

  reg [1:0] cur;
  wire [1:0] nxt;

  assign nxt = {cur, in} == 3'b000 ? 2'b00 :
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

module ref_block101 (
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

module ref_block102 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block103 (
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

module ref_block104 (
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

module ref_block105 (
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
      8'd37:   res = 5'b1_0100;
      8'h2e:   res = 5'b1_0101;
      8'd54:   res = 5'b1_0110;
      8'h3d:   res = 5'b1_0111;
      8'h3e:   res = 5'd24;
      8'd70:   res = 5'b1_1001;
      default: res = 5'd0;
    endcase
  end

endmodule

module ref_block106 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire diff = (a | b) & ~(b & a);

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

module ref_block107 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block108 (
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

module ref_block109 (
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

module ref_block110 (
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

module ref_block111 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'b11) & (hi_pair == 2'd3);
  assign out_or  = (lo_pair != 2'b00) | (hi_pair != 2'd0);
  assign out_xor = (lo_pair[1] ^ lo_pair[0]) ^ (hi_pair[0] ^ hi_pair[1]);

endmodule

module ref_block112 (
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

module ref_block113 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] total;
  wire carry_unused;
  assign {carry_unused, total} = {1'b0, a} + {1'b0, b};
  assign s = total;
  assign overflow = (a[7] & b[7] & ~total[7]) | (~b[7] & ~a[7] & total[7]);

endmodule

module ref_block114 (
  input [7:0] in,
  output [2:0] pos
);

  assign pos = in[0] ? 3'b000 :
               in[1] ? 3'd1 :
               in[2] ? 3'd2 :
               in[3] ? 3'd3 :
               in[4] ? 3'd4 :
               in[5] ? 3'd5 :
               in[6] ? 3'd6 :
               in[7] ? 3'd7 : 3'd0;

endmodule

module ref_block115 (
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

module ref_block116 (
  input [254:0] in,
  output [7:0] out
);

  function automatic [7:0] cnt8(input [7:0] v);
    integer k;
    begin
      cnt8 = 8'h00;
      for (k = 0; k < 8; k = k + 1)
        cnt8 = cnt8 + {7'b0000000, v[k]};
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
    total = 8'b00000000;
    for (j = 0; j < 32; j = j + 1)
      total = total + part[j];
  end

  assign out = total;

endmodule

module ref_block117 (
  input clk,
  input x,
  output z
);

  reg xr = 1'b0;
  reg ar = 1'b0;
  reg orr = 1'b0;

  wire nxt_x  = xr ^ x;
  wire nxt_a  = ~ar & x;
  wire nxt_o  = ~orr | x;

  always @(posedge clk) begin
    xr  <= nxt_x;
    ar  <= nxt_a;
    orr <= nxt_o;
  end

  assign z = ~(xr | ar | orr);

endmodule

module ref_block118 (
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

module ref_block119 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'h0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block120 (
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
  logic [1:0] mode = 2'b00;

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
        if (ground) nm = 2'b00;
      end
      default: begin
        if (!ground) nm = 2'b01;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      mode <= 2'b00;
    end else begin
      dir <= nd;
      mode <= nm;
    end
  end

  assign walk_left = (mode == 2'd0) & ~dir;
  assign walk_right = (mode == 2'b00) & dir;
  assign aaah = (mode == 2'b01);
  assign digging = (mode == 2'd2);

endmodule

module ref_block121 (
  input clk,
  input in,
  input areset,
  output out
);

  reg [1:0] cur;
  wire [1:0] nxt;

  assign nxt = {cur, in} == 3'd0 ? 2'd0 :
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

module ref_block122 (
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
        else if (dig) nm = 2'b10;
        else if (dir ? bump_right : bump_left) begin
          nd = ~dir;
        end
      end
      2'd1: begin
        if (ground) nm = 2'b00;
      end
      default: begin
        if (!ground) nm = 2'b01;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      mode <= 2'b00;
    end else begin
      dir <= nd;
      mode <= nm;
    end
  end

  assign walk_left = (mode == 2'd0) & ~dir;
  assign walk_right = (mode == 2'b00) & dir;
  assign aaah = (mode == 2'd1);
  assign digging = (mode == 2'd2);

endmodule

module ref_block123 (
  input clk,
  input in,
  input areset,
  output out
);

  reg [1:0] cur;
  wire [1:0] nxt;

  assign nxt = {cur, in} == 3'b000 ? 2'b00 :
               {cur, in} == 3'b001 ? 2'd1 :
               {cur, in} == 3'b010 ? 2'd2 :
               {cur, in} == 3'b011 ? 2'd1 :
               {cur, in} == 3'b100 ? 2'd0 :
               {cur, in} == 3'b101 ? 2'd3 :
               {cur, in} == 3'b110 ? 2'd2 :
                                     2'd1;

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= 2'b00;
    else
      cur <= nxt;
  end

  assign out = &cur;

endmodule

module ref_block124 (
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

module ref_block125 (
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
    if (sel < 4'h9)
      out = bus[sel];
    else
      out = 16'hFFFF;
  end

endmodule

module ref_block126 (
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

  wire t_abc = p1b & p1a & p1c;
  wire t_def = p1d & p1e & p1f;
  wire t_ab = p2a & p2b;
  wire t_cd = p2d & p2c;

  assign p1y = ~(~t_abc & ~t_def);
  assign p2y = ~(~t_ab & ~t_cd);

endmodule

module ref_block127 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire left_any;
  wire right_any;

  assign left_any  = ~(~b & ~a);
  assign right_any = ~(~c & ~d);
  assign q = right_any & left_any;

endmodule

module ref_block128 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'd0: Q <= Q;
      2'd1: Q <= 1'b0;
      2'd2: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block129 (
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
  assign pick[6] = 4'd0;
  assign pick[7] = 4'h0;

  assign out = pick[sel];

endmodule

module ref_block130 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[1] & ~in[0] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block131 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'd0};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block132 (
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

  assign out_and = (ones_count == 7'b1100100);
  assign out_or  = (ones_count != 7'd0);
  assign out_xor = ones_count[0];

endmodule

module ref_block133 (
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
      4'h9, 4'b1010, 4'b1100, 4'b1111: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign q = ~res;

endmodule

module ref_block134 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block135 (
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

module ref_block136 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block137 (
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

module ref_block138 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block139 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] nxt = reset ? 8'd52 : d;

  always @(negedge clk) begin
    q <= nxt;
  end

endmodule

module ref_block140 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire diff = (a | b) & ~(b & a);

  assign out_assign = diff;

  always @* begin
    case ({a, b})
      2'b01, 2'd2: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule

module ref_block141 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter A=0, B=1, C=2, D=3;

  always @* begin
    case ({state, in})
      3'd0: next_state = 2'd0;
      3'b001: next_state = 2'd1;
      3'b010: next_state = 2'd2;
      3'b011: next_state = 2'b01;
      3'b100: next_state = 2'b00;
      3'b101: next_state = 2'd3;
      3'b110: next_state = 2'd2;
      3'd7: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module ref_block142 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'd0;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block143 (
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

module ref_block144 (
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
  logic [1:0] mode = 2'b00;

  logic nd;
  logic [1:0] nm;

  always_comb begin
    nd = dir;
    nm = mode;
    case (mode)
      2'd0: begin
        if (!ground) nm = 2'd1;
        else if (dig) nm = 2'b10;
        else if (dir ? bump_right : bump_left) begin
          nd = ~dir;
        end
      end
      2'd1: begin
        if (ground) nm = 2'b00;
      end
      default: begin
        if (!ground) nm = 2'd1;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      mode <= 2'b00;
    end else begin
      dir <= nd;
      mode <= nm;
    end
  end

  assign walk_left = (mode == 2'b00) & ~dir;
  assign walk_right = (mode == 2'd0) & dir;
  assign aaah = (mode == 2'b01);
  assign digging = (mode == 2'b10);

endmodule

module ref_block145 (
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

module ref_block146 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block147 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] lft = {1'b0, q[511:1]};
  wire [511:0] rgt = {q[510:0], 1'b0};
  wire [511:0] nxt = ~((lft & q & rgt) | (~rgt & ~q));

  always @(posedge clk) begin
    q <= load ? data : nxt;
  end

endmodule

module ref_block148 (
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
      8'b00100101:   res = 5'b1_0100;
      8'h2e:   res = 5'b1_0101;
      8'b00110110:   res = 5'b1_0110;
      8'h3d:   res = 5'b1_0111;
      8'h3e:   res = 5'b1_1000;
      8'h46:   res = 5'b1_1001;
      default: res = 5'd0;
    endcase
  end

endmodule

module ref_block149 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block150 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter A=0, B=1, C=2, D=3;

  always @* begin
    case ({state, in})
      3'b000: next_state = 2'd0;
      3'b001: next_state = 2'b01;
      3'b010: next_state = 2'd2;
      3'd3: next_state = 2'd1;
      3'b100: next_state = 2'd0;
      3'b101: next_state = 2'd3;
      3'd6: next_state = 2'd2;
      3'b111: next_state = 2'b01;
    endcase
  end

  assign out = &state;

endmodule

module ref_block151 (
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
      3'b011: result = 2'b10;
      3'b101: result = 2'd2;
      3'b110: result = 2'b10;
      default: result = 2'b11;
    endcase
  end

  assign out = result;

endmodule

module ref_block152 (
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

module ref_block153 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'd0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block154 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = B ^ A;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block155 (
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

  assign walk_left = ~dir & ~fall;
  assign walk_right = dir & ~fall;
  assign aaah = fall;

endmodule

module ref_block156 (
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
  wire t_ab = p2b & p2a;
  wire t_cd = p2d & p2c;

  assign p1y = ~(~t_def & ~t_abc);
  assign p2y = ~(~t_ab & ~t_cd);

endmodule

module ref_block157 (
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

module ref_block158 (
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
    total = 8'h00;
    for (j = 0; j < 32; j = j + 1)
      total = total + part[j];
  end

  assign out = total;

endmodule

module ref_block159 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'b00: Q <= Q;
      2'd1: Q <= 1'b0;
      2'd2: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block160 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~a | ~b);

  always @(*) begin
    case ({a, b})
      2'd3: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block161 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block162 (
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
      4'h2: r = 1'b1;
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
      4'hd: r = 1'b0;
      4'he: r = 1'b0;
      4'b1111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign out = (~c & ~b) | (~d & ~a) | (c & a & d) | (b & c & d);

endmodule

module ref_block163 (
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

  assign walk_left = ~dir & ~fall;
  assign walk_right = ~fall & dir;
  assign aaah = fall;

endmodule

module ref_block164 (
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
    if (reset) oh <= 4'h1;
    else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
  end

  assign done = oh[3];

endmodule

module ref_block165 (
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

module ref_block166 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block167 (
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

module ref_block168 (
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

  wire t_abc = p1b & p1a & p1c;
  wire t_def = p1d & p1e & p1f;
  wire t_ab = p2b & p2a;
  wire t_cd = p2d & p2c;

  assign p1y = ~(~t_abc & ~t_def);
  assign p2y = ~(~t_ab & ~t_cd);

endmodule

module ref_block169 (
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
      2'b10: r = 7'd57;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule

module ref_block170 (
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

module ref_block171 (
  input clk,
  input x,
  output z
);

  reg xr = 1'b0;
  reg ar = 1'b0;
  reg orr = 1'b0;

  wire nxt_x  = xr ^ x;
  wire nxt_a  = ~ar & x;
  wire nxt_o  = x | ~orr;

  always @(posedge clk) begin
    xr  <= nxt_x;
    ar  <= nxt_a;
    orr <= nxt_o;
  end

  assign z = ~(ar | xr | orr);

endmodule

module ref_block172 (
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

module ref_block173 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire axb = b ^ a;

  assign sum  = cin ^ axb;
  assign cout = (a & b) | (cin & axb);

endmodule

module ref_block174 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'd0: Q <= Q;
      2'b01: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block175 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] nxt = reset ? 8'h34 : d;

  always @(negedge clk) begin
    q <= nxt;
  end

endmodule

module ref_block176 (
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

module ref_block177 (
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
  assign fan = a_r | h_r | fan_on;

endmodule

module ref_block178 (
  input [2:0] in,
  output [1:0] out
);

  reg [1:0] result;

  always @* begin
    case (in)
      3'b000: result = 2'b00;
      3'b001: result = 2'd1;
      3'd2: result = 2'd1;
      3'b100: result = 2'b01;
      3'b011: result = 2'b10;
      3'b101: result = 2'd2;
      3'd6: result = 2'd2;
      default: result = 2'b11;
    endcase
  end

  assign out = result;

endmodule

module ref_block179 (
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

  wire t_abc = p1b & p1a & p1c;
  wire t_def = p1d & p1e & p1f;
  wire t_ab = p2b & p2a;
  wire t_cd = p2d & p2c;

  assign p1y = ~(~t_def & ~t_abc);
  assign p2y = ~(~t_ab & ~t_cd);

endmodule

module ref_block180 (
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

module ref_block181 (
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

  assign z = ~(ar | xr | orr);

endmodule

module ref_block182 (
  input [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[0] = 16'd4658;
  assign lut[1] = 16'haee0;
  assign lut[2] = 16'h27d4;
  assign lut[3] = 16'h5a0e;
  assign lut[4] = 16'h2066;
  assign lut[5] = 16'h64ce;
  assign lut[6] = 16'hc526;
  assign lut[7] = 16'h2f19;

  assign q = lut[a];

endmodule

module ref_block183 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block184 (
  input clk,
  input [7:0] d,
  input areset,
  output [7:0] q
);

  reg [7:0] stored = 8'd0;

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: stored <= 8'h00;
      default: stored <= d;
    endcase
  end

  assign q = stored;

endmodule

module ref_block185 (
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
      4'b1001, 4'b1010, 4'b1100, 4'hf: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign q = ~res;

endmodule

module ref_block186 (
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
  assign q = right_any & left_any;

endmodule

module ref_block187 (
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

module ref_block188 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'b11) & (hi_pair == 2'b11);
  assign out_or  = (lo_pair != 2'd0) | (hi_pair != 2'b00);
  assign out_xor = (lo_pair[1] ^ lo_pair[0]) ^ (hi_pair[0] ^ hi_pair[1]);

endmodule

module ref_block189 (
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

module ref_block190 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire diff = (b | a) & ~(a & b);

  assign out_assign = diff;

  always @* begin
    case ({a, b})
      2'b01, 2'd2: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule

module ref_block191 (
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
        assign out_any[g] = in[g-1] | in[g];
      end
      assign out_different[g] = up_shift[g] ^ in[g];
    end
  endgenerate

endmodule

module ref_block192 (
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
      3'b010: nxt = 2'b10;
      3'b011: nxt = 2'b01;
      3'b100: nxt = 2'd0;
      3'b101: nxt = 2'd3;
      3'd6: nxt = 2'd2;
      3'b111: nxt = 2'b01;
    endcase
  end

  always @(posedge clk) begin
    cur <= reset ? 2'b00 : nxt;
  end

  assign out = &cur;

endmodule

module ref_block193 (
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
  reg [4:0] cnt = 5'b00000;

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
      if (cnt < 5'b10100) cnt <= cnt + 5'd1;
    end else cnt <= 5'd0;
  end

  assign walk_left = (cur == SL);
  assign walk_right = (cur == SR);
  assign aaah = falling;
  assign digging = (cur == DL) || (cur == DR);

endmodule

module ref_block194 (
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

  assign q = b ^ a ^ mem;
  assign state = mem;

endmodule

module ref_block195 (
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

module ref_block196 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'd0: Q <= Q;
      2'b01: Q <= 1'b0;
      2'd2: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block197 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire axb = a ^ b;

  assign sum  = axb ^ cin;
  assign cout = (b & a) | (axb & cin);

endmodule

module ref_block198 (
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

module ref_block199 (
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

module ref_block200 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire diff = (a | b) & ~(b & a);

  assign out_assign = diff;

  always @* begin
    case ({a, b})
      2'd1, 2'b10: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule

module ref_block201 (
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
      4'd9, 4'b1010, 4'b1100, 4'b1111: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign q = ~res;

endmodule

module ref_block202 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] total;
  wire carry_unused;
  assign {carry_unused, total} = {1'b0, a} + {1'b0, b};
  assign s = total;
  assign overflow = (a[7] & b[7] & ~total[7]) | (~b[7] & ~a[7] & total[7]);

endmodule

module ref_block203 (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire [1:0] pair_hit = {c & d, b & a};

  assign out = |pair_hit;
  assign out_n = ~(|pair_hit);

endmodule

module ref_block204 (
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

module ref_block205 (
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

module ref_block206 (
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

module ref_block207 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block208 (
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
  wire t_ab = p2b & p2a;
  wire t_cd = p2c & p2d;

  assign p1y = ~(~t_abc & ~t_def);
  assign p2y = ~(~t_cd & ~t_ab);

endmodule

module ref_block209 (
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
    if (sel < 4'h9)
      out = bus[sel];
    else
      out = 16'd65535;
  end

endmodule

module ref_block210 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block211 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'd16777215 : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block212 (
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

module ref_block213 (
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
    if (sel < 4'b1001)
      out = bus[sel];
    else
      out = 16'b1111111111111111;
  end

endmodule

module ref_block214 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'b11) & (hi_pair == 2'd3);
  assign out_or  = (lo_pair != 2'd0) | (hi_pair != 2'b00);
  assign out_xor = (lo_pair[1] ^ lo_pair[0]) ^ (hi_pair[0] ^ hi_pair[1]);

endmodule

module ref_block215 (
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
      3'd2: nxt = 2'd2;
      3'd3: nxt = 2'd1;
      3'b100: nxt = 2'd0;
      3'b101: nxt = 2'b11;
      3'd6: nxt = 2'd2;
      3'b111: nxt = 2'd1;
    endcase
  end

  always @(posedge clk) begin
    cur <= reset ? 2'b00 : nxt;
  end

  assign out = &cur;

endmodule

module ref_block216 (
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

module ref_block217 (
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
      if (cnt < 5'b10100) cnt <= cnt + 5'd1;
    end else cnt <= 5'b00000;
  end

  assign walk_left = (cur == SL);
  assign walk_right = (cur == SR);
  assign aaah = falling;
  assign digging = (cur == DL) || (cur == DR);

endmodule

module ref_block218 (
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
      2'd1, 2'b10: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule

module ref_block219 (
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
        else if (dig) nm = 2'b10;
        else if (dir ? bump_right : bump_left) begin
          nd = ~dir;
        end
      end
      2'd1: begin
        if (ground) nm = 2'b00;
      end
      default: begin
        if (!ground) nm = 2'b01;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      mode <= 2'b00;
    end else begin
      dir <= nd;
      mode <= nm;
    end
  end

  assign walk_left = (mode == 2'b00) & ~dir;
  assign walk_right = (mode == 2'd0) & dir;
  assign aaah = (mode == 2'b01);
  assign digging = (mode == 2'd2);

endmodule

module ref_block220 (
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

module ref_block221 (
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

module ref_block222 (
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
      4'h1: r = 1'b1;
      4'b0010: r = 1'b1;
      4'b0011: r = 1'b1;
      4'b0100: r = 1'b1;
      4'h5: r = 1'b0;
      4'd6: r = 1'b1;
      4'h7: r = 1'b1;
      4'd8: r = 1'b1;
      4'b1001: r = 1'b1;
      4'b1010: r = 1'b1;
      4'd11: r = 1'b0;
      4'hc: r = 1'b0;
      4'd13: r = 1'b0;
      4'b1110: r = 1'b0;
      4'd15: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign out = (~b & ~c) | (~d & ~a) | (a & c & d) | (b & c & d);

endmodule

module ref_block223 (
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

module ref_block224 (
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
      8'd30:   res = 5'b1_0010;
      8'h26:   res = 5'b1_0011;
      8'h25:   res = 5'b1_0100;
      8'h2e:   res = 5'b1_0101;
      8'b00110110:   res = 5'b1_0110;
      8'h3d:   res = 5'd23;
      8'h3e:   res = 5'd24;
      8'h46:   res = 5'b1_1001;
      default: res = 5'd0;
    endcase
  end

endmodule

module ref_block225 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire left_any;
  wire right_any;

  assign left_any  = ~(~a & ~b);
  assign right_any = ~(~d & ~c);
  assign q = right_any & left_any;

endmodule

module ref_block226 (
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

module ref_block227 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[0] | diff_bits[1]);

endmodule

module ref_block228 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~b | ~a);

  always @(*) begin
    case ({a, b})
      2'b11: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block229 (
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
      4'b1001, 4'b1010, 4'd12, 4'b1111: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign q = ~res;

endmodule

module ref_block230 (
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
      2'd1: r = 7'b0_1_1_1_0_0_0;
      2'b10: r = 7'b0_1_1_1_0_0_1;
      default: r = 7'd98;
    endcase
  end

endmodule

module ref_block231 (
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
      3'b100: nxt = 2'b00;
      3'b101: nxt = 2'b11;
      3'b110: nxt = 2'b10;
      3'b111: nxt = 2'd1;
    endcase
  end

  always @(posedge clk) begin
    cur <= reset ? 2'b00 : nxt;
  end

  assign out = &cur;

endmodule

module ref_block232 (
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

module ref_block233 (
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
  assign fan = a_r | h_r | fan_on;

endmodule

module ref_block234 (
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

module ref_block235 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block236 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'b11) & (hi_pair == 2'b11);
  assign out_or  = (lo_pair != 2'b00) | (hi_pair != 2'd0);
  assign out_xor = (lo_pair[0] ^ lo_pair[1]) ^ (hi_pair[1] ^ hi_pair[0]);

endmodule

module ref_block237 (
  input [7:0] code,
  output [3:0] out,
  output valid
);

  reg [4:0] res;

  assign {valid, out} = res;

  always @(*) begin
    case (code)
      8'h45:   res = 5'd16;
      8'h16:   res = 5'd17;
      8'h1e:   res = 5'b1_0010;
      8'h26:   res = 5'b1_0011;
      8'h25:   res = 5'b1_0100;
      8'h2e:   res = 5'd21;
      8'b00110110:   res = 5'b1_0110;
      8'h3d:   res = 5'b1_0111;
      8'h3e:   res = 5'd24;
      8'h46:   res = 5'b1_1001;
      default: res = 5'd0;
    endcase
  end

endmodule

module ref_block238 (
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

module ref_block239 (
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
      2'b10, 2'd3: nxt = {train_history[30:0], train_taken};
      2'd1:        nxt = {predict_history[30:0], predict_taken};
      default:      nxt = predict_history;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset)
      predict_history = 32'h00000000;
    else
      predict_history <= nxt;
  end

endmodule

module ref_block240 (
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

module ref_block241 (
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

module ref_block242 (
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

module ref_block243 (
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

module ref_block244 (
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
      out = 16'b1111111111111111;
  end

endmodule

module ref_block245 (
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

module ref_block246 (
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

module ref_block247 (
  input x,
  input y,
  output z
);

  reg result;

  always @* begin
    case ({x, y})
      2'd2:   result = 1'b1;
      default: result = 1'b0;
    endcase
  end

  assign z = result;

endmodule

module ref_block248 (
  input [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[0] = 16'd4658;
  assign lut[1] = 16'd44768;
  assign lut[2] = 16'h27d4;
  assign lut[3] = 16'h5a0e;
  assign lut[4] = 16'h2066;
  assign lut[5] = 16'b0110010011001110;
  assign lut[6] = 16'b1100010100100110;
  assign lut[7] = 16'h2f19;

  assign q = lut[a];

endmodule

module ref_block249 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] lft = {1'b0, q[511:1]};
  wire [511:0] rgt = {q[510:0], 1'b0};
  wire [511:0] nxt = ~((lft & q & rgt) | (~rgt & ~q));

  always @(posedge clk) begin
    q <= load ? data : nxt;
  end

endmodule

module ref_block250 (
  input clk,
  input x,
  output z
);

  reg xr = 1'b0;
  reg ar = 1'b0;
  reg orr = 1'b0;

  wire nxt_x  = x ^ xr;
  wire nxt_a  = ~ar & x;
  wire nxt_o  = x | ~orr;

  always @(posedge clk) begin
    xr  <= nxt_x;
    ar  <= nxt_a;
    orr <= nxt_o;
  end

  assign z = ~(xr | ar | orr);

endmodule

module ref_block251 (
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
      3'b001: nxt = 2'b01;
      3'b010: nxt = 2'd2;
      3'b011: nxt = 2'b01;
      3'b100: nxt = 2'd0;
      3'b101: nxt = 2'd3;
      3'b110: nxt = 2'b10;
      3'd7: nxt = 2'd1;
    endcase
  end

  always @(posedge clk) begin
    cur <= reset ? 2'b00 : nxt;
  end

  assign out = &cur;

endmodule

module ref_block252 (
  input clk,
  input [7:0] d,
  input areset,
  output [7:0] q
);

  reg [7:0] stored = 8'b00000000;

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: stored <= 8'h00;
      default: stored <= d;
    endcase
  end

  assign q = stored;

endmodule

module ref_block253 (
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

module ref_block254 (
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

module ref_block255 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in2 ^ in1 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block256 (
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

module ref_block257 (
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
  assign lut[6] = 16'd50470;
  assign lut[7] = 16'h2f19;

  assign q = lut[a];

endmodule

module ref_block258 (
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

module ref_block259 (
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

module ref_block260 (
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

module ref_block261 (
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
      2'b00: r = 7'd14;
      2'b01: r = 7'd56;
      2'b10: r = 7'b0_1_1_1_0_0_1;
      default: r = 7'd98;
    endcase
  end

endmodule

module ref_block262 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire left_any;
  wire right_any;

  assign left_any  = ~(~b & ~a);
  assign right_any = ~(~d & ~c);
  assign q = right_any & left_any;

endmodule

module ref_block263 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[1] & ~in[0] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (in[3] & ~in[2]));

endmodule

module ref_block264 (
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

module ref_block265 (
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

module ref_block266 (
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

module ref_block267 (
  input clk,
  input in,
  input areset,
  output out
);

  reg [1:0] cur;
  wire [1:0] nxt;

  assign nxt = {cur, in} == 3'b000 ? 2'b00 :
               {cur, in} == 3'b001 ? 2'd1 :
               {cur, in} == 3'b010 ? 2'd2 :
               {cur, in} == 3'b011 ? 2'd1 :
               {cur, in} == 3'b100 ? 2'd0 :
               {cur, in} == 3'b101 ? 2'd3 :
               {cur, in} == 3'b110 ? 2'd2 :
                                     2'd1;

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= 2'b00;
    else
      cur <= nxt;
  end

  assign out = &cur;

endmodule

module ref_block268 (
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

module ref_block269 (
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

module ref_block270 (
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

module ref_block271 (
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
  assign pick[7] = 4'd0;

  assign out = pick[sel];

endmodule

module ref_block272 (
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
      4'b1001, 4'b1010, 4'hc, 4'b1111: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign q = ~res;

endmodule

module ref_block273 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block274 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block275 (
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
  logic [1:0] mode = 2'b00;

  logic nd;
  logic [1:0] nm;

  always_comb begin
    nd = dir;
    nm = mode;
    case (mode)
      2'd0: begin
        if (!ground) nm = 2'd1;
        else if (dig) nm = 2'b10;
        else if (dir ? bump_right : bump_left) begin
          nd = ~dir;
        end
      end
      2'd1: begin
        if (ground) nm = 2'b00;
      end
      default: begin
        if (!ground) nm = 2'b01;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      mode <= 2'b00;
    end else begin
      dir <= nd;
      mode <= nm;
    end
  end

  assign walk_left = (mode == 2'b00) & ~dir;
  assign walk_right = (mode == 2'b00) & dir;
  assign aaah = (mode == 2'd1);
  assign digging = (mode == 2'd2);

endmodule

module ref_block276 (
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
      8'd38:   res = 5'b1_0011;
      8'h25:   res = 5'd20;
      8'b00101110:   res = 5'b1_0101;
      8'h36:   res = 5'b1_0110;
      8'h3d:   res = 5'b1_0111;
      8'b00111110:   res = 5'b1_1000;
      8'h46:   res = 5'b1_1001;
      default: res = 5'd0;
    endcase
  end

endmodule

module ref_block277 (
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

module ref_block278 (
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

module ref_block279 (
  input clk,
  input [7:0] d,
  input areset,
  output [7:0] q
);

  reg [7:0] stored = 8'h00;

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: stored <= 8'd0;
      default: stored <= d;
    endcase
  end

  assign q = stored;

endmodule

module ref_block280 (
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
      4'h0: r = 1'b1;
      4'h1: r = 1'b1;
      4'd2: r = 1'b1;
      4'b0011: r = 1'b1;
      4'b0100: r = 1'b1;
      4'b0101: r = 1'b0;
      4'h6: r = 1'b1;
      4'h7: r = 1'b1;
      4'b1000: r = 1'b1;
      4'd9: r = 1'b1;
      4'ha: r = 1'b1;
      4'hb: r = 1'b0;
      4'd12: r = 1'b0;
      4'hd: r = 1'b0;
      4'd14: r = 1'b0;
      4'd15: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign out = (~c & ~b) | (~d & ~a) | (a & c & d) | (b & c & d);

endmodule

module ref_block281 (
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

module ref_block282 (
  input clk,
  input x,
  output z
);

  reg xr = 1'b0;
  reg ar = 1'b0;
  reg orr = 1'b0;

  wire nxt_x  = xr ^ x;
  wire nxt_a  = ~ar & x;
  wire nxt_o  = x | ~orr;

  always @(posedge clk) begin
    xr  <= nxt_x;
    ar  <= nxt_a;
    orr <= nxt_o;
  end

  assign z = ~(xr | ar | orr);

endmodule

module ref_block283 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'd0;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block284 (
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

module ref_block285 (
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

module ref_block286 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = b ^ a ^ c ^ d;
endmodule

module ref_block287 (
  input [254:0] in,
  output [7:0] out
);

  function automatic [7:0] cnt8(input [7:0] v);
    integer k;
    begin
      cnt8 = 8'b00000000;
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
    total = 8'b00000000;
    for (j = 0; j < 32; j = j + 1)
      total = total + part[j];
  end

  assign out = total;

endmodule

module ref_block288 (
  input [254:0] in,
  output [7:0] out
);

  function automatic [7:0] cnt8(input [7:0] v);
    integer k;
    begin
      cnt8 = 8'd0;
      for (k = 0; k < 8; k = k + 1)
        cnt8 = cnt8 + {7'b0000000, v[k]};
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

module ref_block289 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block290 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block291 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'b111111111111111111111111 : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block292 (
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

module ref_block293 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire axb = b ^ a;

  assign sum  = cin ^ axb;
  assign cout = (b & a) | (axb & cin);

endmodule

module ref_block294 (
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
    if (reset) oh <= 4'h1;
    else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
  end

  assign done = oh[3];

endmodule

module ref_block295 (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire [1:0] pair_hit = {c & d, b & a};

  assign out = |pair_hit;
  assign out_n = ~(|pair_hit);

endmodule

module ref_block296 (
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

  assign walk_left = ~dir & ~fall;
  assign walk_right = dir & ~fall;
  assign aaah = fall;

endmodule

module ref_block297 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'b11) & (hi_pair == 2'b11);
  assign out_or  = (lo_pair != 2'd0) | (hi_pair != 2'b00);
  assign out_xor = (lo_pair[0] ^ lo_pair[1]) ^ (hi_pair[1] ^ hi_pair[0]);

endmodule

module ref_block298 (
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

module ref_block299 (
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
      2'b00: r = 7'd14;
      2'b01: r = 7'd56;
      2'd2: r = 7'b0_1_1_1_0_0_1;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule

module ref_block300 (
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

module ref_block301 (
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

module ref_block302 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire axb = a ^ b;

  assign sum  = cin ^ axb;
  assign cout = (b & a) | (axb & cin);

endmodule

module ref_block303 (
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
      2'b01: r = 7'd56;
      2'b10: r = 7'd57;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule

module ref_block304 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block305 (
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
      cur <= 2'b00;
    else
      cur <= nxt;
  end

  assign out = &cur;

endmodule

module ref_block306 (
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

module ref_block307 (
  input clk,
  input x,
  output z
);

  reg xr = 1'b0;
  reg ar = 1'b0;
  reg orr = 1'b0;

  wire nxt_x  = x ^ xr;
  wire nxt_a  = x & ~ar;
  wire nxt_o  = ~orr | x;

  always @(posedge clk) begin
    xr  <= nxt_x;
    ar  <= nxt_a;
    orr <= nxt_o;
  end

  assign z = ~(ar | xr | orr);

endmodule

module ref_block308 (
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

module ref_block309 (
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

module ref_block310 (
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
      cur <= 2'b00;
    else
      cur <= nxt;
  end

  assign out = &cur;

endmodule

module ref_block311 (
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

module ref_block312 (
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

module ref_block313 (
  input clk,
  input in,
  input areset,
  output out
);

  reg [1:0] cur;
  wire [1:0] nxt;

  assign nxt = {cur, in} == 3'b000 ? 2'b00 :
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

module ref_block314 (
  input clk,
  input x,
  output z
);

  reg xr = 1'b0;
  reg ar = 1'b0;
  reg orr = 1'b0;

  wire nxt_x  = xr ^ x;
  wire nxt_a  = x & ~ar;
  wire nxt_o  = ~orr | x;

  always @(posedge clk) begin
    xr  <= nxt_x;
    ar  <= nxt_a;
    orr <= nxt_o;
  end

  assign z = ~(xr | ar | orr);

endmodule

module ref_block315 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block316 (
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

module ref_block317 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire left_any;
  wire right_any;

  assign left_any  = ~(~a & ~b);
  assign right_any = ~(~d & ~c);
  assign q = left_any & right_any;

endmodule

module ref_block318 (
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
        assign out[24 - 5*i - j] = (v[4 - j] == v[4 - i]);
      end
    end
  endgenerate

endmodule

module ref_block319 (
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

module ref_block320 (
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

module ref_block321 (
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
    if (reset) oh <= 4'd1;
    else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
  end

  assign done = oh[3];

endmodule

module ref_block322 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (in[3] & ~in[2]));

endmodule

module ref_block323 (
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

module ref_block324 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] lft = {1'b0, q[511:1]};
  wire [511:0] rgt = {q[510:0], 1'b0};
  wire [511:0] nxt = ~((lft & q & rgt) | (~rgt & ~q));

  always @(posedge clk) begin
    q <= load ? data : nxt;
  end

endmodule

module ref_block325 (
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
      4'h0: r = 1'b1;
      4'd1: r = 1'b1;
      4'h2: r = 1'b1;
      4'b0011: r = 1'b1;
      4'b0100: r = 1'b1;
      4'b0101: r = 1'b0;
      4'b0110: r = 1'b1;
      4'd7: r = 1'b1;
      4'h8: r = 1'b1;
      4'b1001: r = 1'b1;
      4'ha: r = 1'b1;
      4'b1011: r = 1'b0;
      4'b1100: r = 1'b0;
      4'hd: r = 1'b0;
      4'b1110: r = 1'b0;
      4'b1111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign out = (~c & ~b) | (~d & ~a) | (a & c & d) | (b & c & d);

endmodule

module ref_block326 (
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

module ref_block327 (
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
  assign pick[6] = 4'd0;
  assign pick[7] = 4'b0;

  assign out = pick[sel];

endmodule

module ref_block328 (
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

module ref_block329 (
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

module ref_block330 (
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

  wire t_abc = p1b & p1a & p1c;
  wire t_def = p1d & p1e & p1f;
  wire t_ab = p2a & p2b;
  wire t_cd = p2d & p2c;

  assign p1y = ~(~t_abc & ~t_def);
  assign p2y = ~(~t_cd & ~t_ab);

endmodule

module ref_block331 (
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

module ref_block332 (
  input [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[0] = 16'b0001001000110010;
  assign lut[1] = 16'haee0;
  assign lut[2] = 16'h27d4;
  assign lut[3] = 16'd23054;
  assign lut[4] = 16'h2066;
  assign lut[5] = 16'h64ce;
  assign lut[6] = 16'd50470;
  assign lut[7] = 16'd12057;

  assign q = lut[a];

endmodule

module ref_block333 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block334 (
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

  assign walk_left = ~dir & ~fall;
  assign walk_right = ~fall & dir;
  assign aaah = fall;

endmodule

module ref_block335 (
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
      3'd2: nxt = 2'd2;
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

module ref_block336 (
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

module ref_block337 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'd3) & (hi_pair == 2'b11);
  assign out_or  = (lo_pair != 2'b00) | (hi_pair != 2'd0);
  assign out_xor = (lo_pair[0] ^ lo_pair[1]) ^ (hi_pair[1] ^ hi_pair[0]);

endmodule

module ref_block338 (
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
      2'd1:        nxt = {predict_history[30:0], predict_taken};
      default:      nxt = predict_history;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset)
      predict_history = 32'b00000000000000000000000000000000;
    else
      predict_history <= nxt;
  end

endmodule

module ref_block339 (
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

module ref_block340 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'd16777215 : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block341 (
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
  assign pick[6] = 4'h0;
  assign pick[7] = 4'h0;

  assign out = pick[sel];

endmodule

module ref_block342 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (a > b) ? b : a;
  wire [7:0] lo_cd = (d < c) ? d : c;
  assign min = (lo_ab > lo_cd) ? lo_cd : lo_ab;

endmodule

module ref_block343 (
  input x3,
  input x2,
  input x1,
  output f
);

  wire [2:0] sel = {x3, x2, x1};
  reg r;

  always @* begin
    case (sel)
      3'b010, 3'd3, 3'b101, 3'b111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign f = r;

endmodule

module ref_block344 (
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
    end else cnt <= 5'b00000;
  end

  assign walk_left = (cur == SL);
  assign walk_right = (cur == SR);
  assign aaah = falling;
  assign digging = (cur == DL) || (cur == DR);

endmodule

module ref_block345 (
  input clk,
  input [7:0] d,
  input areset,
  output [7:0] q
);

  reg [7:0] stored = 8'h00;

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: stored <= 8'b00000000;
      default: stored <= d;
    endcase
  end

  assign q = stored;

endmodule

module ref_block346 (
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

module ref_block347 (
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

module ref_block348 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'd0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block349 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'b111111111111111111111111 : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block350 (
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
      4'b1001, 4'b1010, 4'b1100, 4'd15: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign q = ~res;

endmodule

module ref_block351 (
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
      8'b00011110:   res = 5'b1_0010;
      8'h26:   res = 5'b1_0011;
      8'h25:   res = 5'd20;
      8'b00101110:   res = 5'b1_0101;
      8'h36:   res = 5'd22;
      8'h3d:   res = 5'b1_0111;
      8'h3e:   res = 5'd24;
      8'h46:   res = 5'b1_1001;
      default: res = 5'd0;
    endcase
  end

endmodule

module ref_block352 (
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
      3'b010: nxt = 2'b10;
      3'b011: nxt = 2'b01;
      3'b100: nxt = 2'd0;
      3'b101: nxt = 2'd3;
      3'd6: nxt = 2'd2;
      3'b111: nxt = 2'd1;
    endcase
  end

  always @(posedge clk) begin
    cur <= reset ? 2'b00 : nxt;
  end

  assign out = &cur;

endmodule

module ref_block353 (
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
  assign pick[6] = 4'h0;
  assign pick[7] = 4'd0;

  assign out = pick[sel];

endmodule

module ref_block354 (
  input [2:0] in,
  output [1:0] out
);

  reg [1:0] result;

  always @* begin
    case (in)
      3'd0: result = 2'd0;
      3'd1: result = 2'd1;
      3'd2: result = 2'd1;
      3'b100: result = 2'b01;
      3'b011: result = 2'd2;
      3'b101: result = 2'd2;
      3'b110: result = 2'd2;
      default: result = 2'b11;
    endcase
  end

  assign out = result;

endmodule

module ref_block355 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block356 (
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

module ref_block357 (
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
      4'h0: r = 1'b1;
      4'b0001: r = 1'b1;
      4'b0010: r = 1'b1;
      4'h3: r = 1'b1;
      4'b0100: r = 1'b1;
      4'b0101: r = 1'b0;
      4'h6: r = 1'b1;
      4'h7: r = 1'b1;
      4'b1000: r = 1'b1;
      4'b1001: r = 1'b1;
      4'ha: r = 1'b1;
      4'b1011: r = 1'b0;
      4'b1100: r = 1'b0;
      4'hd: r = 1'b0;
      4'd14: r = 1'b0;
      4'hf: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign out = (~c & ~b) | (~d & ~a) | (a & c & d) | (b & c & d);

endmodule

module ref_block358 (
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
        assign out_any[g] = in[g-1] | in[g];
      end
      assign out_different[g] = in[g] ^ up_shift[g];
    end
  endgenerate

endmodule

module ref_block359 (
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

module ref_block360 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block361 (
  input [7:0] code,
  output [3:0] out,
  output valid
);

  reg [4:0] res;

  assign {valid, out} = res;

  always @(*) begin
    case (code)
      8'h45:   res = 5'b1_0000;
      8'b00010110:   res = 5'b1_0001;
      8'b00011110:   res = 5'b1_0010;
      8'h26:   res = 5'b1_0011;
      8'b00100101:   res = 5'b1_0100;
      8'h2e:   res = 5'b1_0101;
      8'h36:   res = 5'd22;
      8'b00111101:   res = 5'b1_0111;
      8'd62:   res = 5'b1_1000;
      8'h46:   res = 5'b1_1001;
      default: res = 5'd0;
    endcase
  end

endmodule

module ref_block362 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire axb = b ^ a;

  assign sum  = axb ^ cin;
  assign cout = (a & b) | (cin & axb);

endmodule

module ref_block363 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[3] | in[2]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block364 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter A=0, B=1, C=2, D=3;

  always @* begin
    case ({state, in})
      3'd0: next_state = 2'd0;
      3'b001: next_state = 2'b01;
      3'b010: next_state = 2'd2;
      3'd3: next_state = 2'd1;
      3'b100: next_state = 2'd0;
      3'b101: next_state = 2'd3;
      3'b110: next_state = 2'd2;
      3'd7: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module ref_block365 (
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

module ref_block366 (
  input [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[0] = 16'b0001001000110010;
  assign lut[1] = 16'b1010111011100000;
  assign lut[2] = 16'h27d4;
  assign lut[3] = 16'h5a0e;
  assign lut[4] = 16'h2066;
  assign lut[5] = 16'd25806;
  assign lut[6] = 16'd50470;
  assign lut[7] = 16'h2f19;

  assign q = lut[a];

endmodule

module ref_block367 (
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
  assign pick[6] = 4'h0;
  assign pick[7] = 4'b0;

  assign out = pick[sel];

endmodule

module ref_block368 (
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

module ref_block369 (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  reg mem;
  wire nxt;

  assign nxt = (b & a) | (mem & (a | b));

  always @(posedge clk) begin
    mem <= nxt;
  end

  assign q = a ^ b ^ mem;
  assign state = mem;

endmodule

module ref_block370 (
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

module ref_block371 (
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
    if (sel < 4'h9)
      out = bus[sel];
    else
      out = 16'b1111111111111111;
  end

endmodule

module ref_block372 (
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

module ref_block373 (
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
      2'd1: r = 7'b0_1_1_1_0_0_0;
      2'b10: r = 7'd57;
      default: r = 7'd98;
    endcase
  end

endmodule

module ref_block374 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~a | ~b);

  always @(*) begin
    case ({a, b})
      2'd3: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block375 (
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

module ref_block376 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block377 (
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

module ref_block378 (
  input [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[0] = 16'b0001001000110010;
  assign lut[1] = 16'haee0;
  assign lut[2] = 16'b0010011111010100;
  assign lut[3] = 16'h5a0e;
  assign lut[4] = 16'd8294;
  assign lut[5] = 16'h64ce;
  assign lut[6] = 16'b1100010100100110;
  assign lut[7] = 16'b0010111100011001;

  assign q = lut[a];

endmodule

module ref_block379 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (b < a) ? b : a;
  wire [7:0] lo_cd = (c > d) ? d : c;
  assign min = (lo_ab > lo_cd) ? lo_cd : lo_ab;

endmodule

module ref_block380 (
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

module ref_block381 (
  input [7:0] code,
  output [3:0] out,
  output valid
);

  reg [4:0] res;

  assign {valid, out} = res;

  always @(*) begin
    case (code)
      8'h45:   res = 5'd16;
      8'd22:   res = 5'b1_0001;
      8'h1e:   res = 5'd18;
      8'h26:   res = 5'b1_0011;
      8'd37:   res = 5'b1_0100;
      8'h2e:   res = 5'b1_0101;
      8'h36:   res = 5'd22;
      8'h3d:   res = 5'b1_0111;
      8'd62:   res = 5'b1_1000;
      8'h46:   res = 5'b1_1001;
      default: res = 5'b0_0000;
    endcase
  end

endmodule

module ref_block382 (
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

module ref_block383 (
  input [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[0] = 16'b0001001000110010;
  assign lut[1] = 16'haee0;
  assign lut[2] = 16'h27d4;
  assign lut[3] = 16'h5a0e;
  assign lut[4] = 16'h2066;
  assign lut[5] = 16'b0110010011001110;
  assign lut[6] = 16'b1100010100100110;
  assign lut[7] = 16'h2f19;

  assign q = lut[a];

endmodule

module ref_block384 (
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

module ref_block385 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~a | ~b);

  always @(*) begin
    case ({a, b})
      2'd3: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block386 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'b11) & (hi_pair == 2'd3);
  assign out_or  = (lo_pair != 2'b00) | (hi_pair != 2'b00);
  assign out_xor = (lo_pair[0] ^ lo_pair[1]) ^ (hi_pair[0] ^ hi_pair[1]);

endmodule

module ref_block387 (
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
  assign fan = a_r | h_r | fan_on;

endmodule

module ref_block388 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire axb = a ^ b;

  assign sum  = cin ^ axb;
  assign cout = (a & b) | (cin & axb);

endmodule

module ref_block389 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (a > b) ? b : a;
  wire [7:0] lo_cd = (c > d) ? d : c;
  assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;

endmodule

module ref_block390 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block391 (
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

module ref_block392 (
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
      2'd1:        nxt = {predict_history[30:0], predict_taken};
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

module ref_block393 (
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

module ref_block394 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block395 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire axb = b ^ a;

  assign sum  = cin ^ axb;
  assign cout = (a & b) | (axb & cin);

endmodule

module ref_block396 (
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

module ref_block397 (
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

module ref_block398 (
  input [7:0] in,
  output [2:0] pos
);

  assign pos = in[0] ? 3'b000 :
               in[1] ? 3'd1 :
               in[2] ? 3'd2 :
               in[3] ? 3'd3 :
               in[4] ? 3'd4 :
               in[5] ? 3'd5 :
               in[6] ? 3'd6 :
               in[7] ? 3'd7 : 3'd0;

endmodule

module ref_block399 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'd3) & (hi_pair == 2'b11);
  assign out_or  = (lo_pair != 2'd0) | (hi_pair != 2'b00);
  assign out_xor = (lo_pair[0] ^ lo_pair[1]) ^ (hi_pair[0] ^ hi_pair[1]);

endmodule

module ref_block400 (
  input [2:0] in,
  output [1:0] out
);

  reg [1:0] result;

  always @* begin
    case (in)
      3'b000: result = 2'd0;
      3'd1: result = 2'd1;
      3'b010: result = 2'b01;
      3'b100: result = 2'd1;
      3'b011: result = 2'b10;
      3'b101: result = 2'b10;
      3'b110: result = 2'b10;
      default: result = 2'd3;
    endcase
  end

  assign out = result;

endmodule

module ref_block401 (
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
      3'd3: next_state = 2'd1;
      3'd4: next_state = 2'd0;
      3'd5: next_state = 2'd3;
      3'b110: next_state = 2'b10;
      3'd7: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module ref_block402 (
  input [254:0] in,
  output [7:0] out
);

  function automatic [7:0] cnt8(input [7:0] v);
    integer k;
    begin
      cnt8 = 8'b00000000;
      for (k = 0; k < 8; k = k + 1)
        cnt8 = cnt8 + {7'b0000000, v[k]};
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
    total = 8'b00000000;
    for (j = 0; j < 32; j = j + 1)
      total = total + part[j];
  end

  assign out = total;

endmodule

module ref_block403 (
  input [2:0] in,
  output [1:0] out
);

  reg [1:0] result;

  always @* begin
    case (in)
      3'b000: result = 2'd0;
      3'b001: result = 2'b01;
      3'd2: result = 2'd1;
      3'b100: result = 2'd1;
      3'd3: result = 2'd2;
      3'b101: result = 2'd2;
      3'b110: result = 2'b10;
      default: result = 2'b11;
    endcase
  end

  assign out = result;

endmodule

module ref_block404 (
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
        assign out_any[g] = in[g-1] | in[g];
      end
      assign out_different[g] = in[g] ^ up_shift[g];
    end
  endgenerate

endmodule

module ref_block405 (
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
    total = 8'b00000000;
    for (j = 0; j < 32; j = j + 1)
      total = total + part[j];
  end

  assign out = total;

endmodule

module ref_block406 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[0] | diff_bits[1]);

endmodule

module ref_block407 (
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

module ref_block408 (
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
      if (cnt < 5'b10100) cnt <= cnt + 5'd1;
    end else cnt <= 5'd0;
  end

  assign walk_left = (cur == SL);
  assign walk_right = (cur == SR);
  assign aaah = falling;
  assign digging = (cur == DL) || (cur == DR);

endmodule

module ref_block409 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (in[3] & ~in[2]));

endmodule

module ref_block410 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~b | ~a);

  always @(*) begin
    case ({a, b})
      2'd3: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block411 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[0] | diff_bits[1]);

endmodule

module ref_block412 (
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

module ref_block413 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ d ^ c;
endmodule

module ref_block414 (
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

module ref_block415 (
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
  wire long_fall = (cnt >= 5'b10100);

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
      if (cnt < 5'b10100) cnt <= cnt + 5'd1;
    end else cnt <= 5'd0;
  end

  assign walk_left = (cur == SL);
  assign walk_right = (cur == SR);
  assign aaah = falling;
  assign digging = (cur == DL) || (cur == DR);

endmodule

module ref_block416 (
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

module ref_block417 (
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

module ref_block418 (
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

module ref_block419 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block420 (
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
      acc = acc + {6'b000000, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'b1100100);
  assign out_or  = (ones_count != 7'b0000000);
  assign out_xor = ones_count[0];

endmodule

module ref_block421 (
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
      2'b10, 2'd3: nxt = {train_history[30:0], train_taken};
      2'd1:        nxt = {predict_history[30:0], predict_taken};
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

module ref_block422 (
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
      2'b01, 2'd2: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule

module ref_block423 (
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
    if (sel < 4'b1001)
      out = bus[sel];
    else
      out = 16'd65535;
  end

endmodule

module ref_block424 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block425 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block426 (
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
      acc = acc + {6'b000000, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'd100);
  assign out_or  = (ones_count != 7'b0000000);
  assign out_xor = ones_count[0];

endmodule

module ref_block427 (
  input [2:0] in,
  output [1:0] out
);

  reg [1:0] result;

  always @* begin
    case (in)
      3'b000: result = 2'b00;
      3'b001: result = 2'b01;
      3'b010: result = 2'd1;
      3'b100: result = 2'b01;
      3'b011: result = 2'b10;
      3'b101: result = 2'd2;
      3'd6: result = 2'd2;
      default: result = 2'b11;
    endcase
  end

  assign out = result;

endmodule

module ref_block428 (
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

module ref_block429 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~b | ~a);

  always @(*) begin
    case ({a, b})
      2'd3: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block430 (
  input [254:0] in,
  output [7:0] out
);

  function automatic [7:0] cnt8(input [7:0] v);
    integer k;
    begin
      cnt8 = 8'h00;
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

module ref_block431 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block432 (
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

module ref_block433 (
  input [7:0] in,
  output [2:0] pos
);

  assign pos = in[0] ? 3'b000 :
               in[1] ? 3'd1 :
               in[2] ? 3'd2 :
               in[3] ? 3'd3 :
               in[4] ? 3'd4 :
               in[5] ? 3'd5 :
               in[6] ? 3'd6 :
               in[7] ? 3'd7 : 3'd0;

endmodule

module ref_block434 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block435 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] total;
  wire carry_unused;
  assign {carry_unused, total} = {1'b0, a} + {1'b0, b};
  assign s = total;
  assign overflow = (a[7] & b[7] & ~total[7]) | (~b[7] & ~a[7] & total[7]);

endmodule

module ref_block436 (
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

module ref_block437 (
  input [7:0] in,
  output [2:0] pos
);

  assign pos = in[0] ? 3'b000 :
               in[1] ? 3'd1 :
               in[2] ? 3'd2 :
               in[3] ? 3'd3 :
               in[4] ? 3'd4 :
               in[5] ? 3'd5 :
               in[6] ? 3'd6 :
               in[7] ? 3'd7 : 3'd0;

endmodule

module ref_block438 (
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

module ref_block439 (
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
    if (sel < 4'b1001)
      out = bus[sel];
    else
      out = 16'hFFFF;
  end

endmodule

module ref_block440 (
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

module RefModule (
  input clk,
  input reset,
  input [99:0] block1_in,
  input [2:0] block2_a,
  input block3_dig,
  input block4_j,
  input [7:0] block6_b,
  input [6:0] block6_c_hi,
  input [6:0] block6_d_hi,
  input block7_c,
  input block8_b,
  input [98:0] block9_in_hi,
  input block10_bump_left,
  input block10_ground,
  input [98:0] block12_in_hi,
  input block13_a,
  input block13_b,
  input [7:0] block14_a,
  input [6:0] block14_b_hi,
  input [7:0] block14_c,
  input [7:0] block14_d,
  input block15_in,
  input block15_state_hi,
  input [97:0] block16_in_hi,
  input [510:0] block18_data_hi,
  input block19_in,
  input block19_state_hi,
  input [6:0] block21_d_hi,
  input [6:0] block22_d_hi,
  input [5:0] block23_in_hi,
  input block25_a,
  input block26_c,
  input block27_ground,
  input block28_too_hot,
  input block29_ground,
  input block29_dig,
  input [1023:0] block31_in,
  input [6:0] block31_sel_hi,
  input block32_train_mispredicted,
  input [31:0] block32_train_history,
  input [6:0] block33_in_hi,
  input [251:0] block34_in_hi,
  input block35_a,
  input [2:0] block37_x_hi,
  input block39_x3,
  input [2:0] block40_x_hi,
  input [30:0] block41_in_hi,
  input block42_a,
  input [98:0] block43_in_hi,
  input block44_p1a,
  input block44_p1b,
  input block44_p1c,
  input block44_p1e,
  input block44_p2b,
  input block44_p2d,
  input [1:0] block45_in_hi,
  input [2:0] block46_in_hi,
  input block47_predict_valid,
  input [30:0] block47_train_history_hi,
  input block48_in_hi,
  input [98:0] block49_in_hi,
  input [6:0] block50_in_hi,
  input block53_mode,
  input [98:0] block55_in_hi,
  input block56_b,
  input block56_c,
  input block56_d,
  input block58_x_hi,
  input block59_bump_right,
  input block59_dig,
  input [98:0] block60_in_hi,
  input [1:0] block61_b_hi,
  input [93:0] block62_in_hi,
  input [30:0] block63_in_hi,
  input block65_y,
  input block67_bump_left,
  input block67_dig,
  input [510:0] block69_data_hi,
  input [1:0] block70_sel_hi,
  input [3:0] block70_data0,
  input [3:0] block70_data1,
  input [2:0] block70_data2_hi,
  input [2:0] block70_data3_hi,
  input [3:0] block70_data4,
  input [2:0] block70_data5_hi,
  input block71_in1,
  input block71_in3,
  input block72_a,
  input block73_p1a,
  input block73_p1b,
  input block73_p2a,
  input block73_p2d,
  input [2:0] block75_x_hi,
  input block76_a,
  input [6:0] block77_d_hi,
  input block78_b,
  input block78_d,
  input [4:0] block79_a_hi,
  input [7:0] block79_b,
  input [6:0] block79_c_hi,
  input [7:0] block79_d,
  input [6:0] block80_in_hi,
  input block81_a,
  input block81_b,
  input block82_A_hi,
  input block82_B_hi,
  input [91:0] block83_in_hi,
  input [98:0] block84_in_hi,
  input block85_ground,
  input block87_in,
  input block87_state_hi,
  input block88_a,
  input block88_d,
  input [1:0] block89_state,
  input block90_in3,
  input block94_A_hi,
  input block94_B_hi,
  input [6:0] block97_d_hi,
  input [91:0] block98_in_hi,
  input block99_a,
  input block99_d,
  input [6:0] block101_in_hi,
  input [923:0] block102_in_hi,
  input [7:0] block102_sel,
  input [4:0] block103_b_hi,
  input [1:0] block104_a_hi,
  input [2:0] block104_b,
  input [6:0] block105_code_hi,
  input block106_b,
  input [1022:0] block107_in_hi,
  input [1:0] block107_sel_hi,
  input [6:0] block108_d_hi,
  input [7:0] block110_a,
  input [7:0] block110_c,
  input [2:0] block111_in_hi,
  input [7:0] block113_a,
  input [6:0] block113_b_hi,
  input block115_c,
  input [251:0] block116_in_hi,
  input block120_bump_left,
  input block120_ground,
  input block120_dig,
  input block122_dig,
  input block124_bump_left,
  input [14:0] block125_a_hi,
  input [14:0] block125_b_hi,
  input [15:0] block125_c,
  input [15:0] block125_d,
  input [15:0] block125_e,
  input [11:0] block125_f_hi,
  input [14:0] block125_g_hi,
  input [15:0] block125_h,
  input [14:0] block125_i_hi,
  input [3:0] block125_sel,
  input block126_p1d,
  input block126_p2a,
  input block126_p2c,
  input [2:0] block129_sel,
  input [2:0] block129_data0_hi,
  input [2:0] block129_data1_hi,
  input [2:0] block129_data2_hi,
  input [2:0] block129_data3_hi,
  input [2:0] block129_data4_hi,
  input [2:0] block129_data5_hi,
  input [1021:0] block131_in_hi,
  input [7:0] block131_sel,
  input [95:0] block132_in_hi,
  input block133_b,
  input [1023:0] block134_in,
  input [6:0] block134_sel_hi,
  input block137_x3,
  input block137_x2,
  input [2:0] block138_x_hi,
  input [6:0] block139_d_hi,
  input block140_b,
  input block141_in,
  input block141_state_hi,
  input [6:0] block142_in_hi,
  input [6:0] block143_in_hi,
  input block144_bump_left,
  input block144_dig,
  input block145_b,
  input [510:0] block147_data_hi,
  input [6:0] block148_code_hi,
  input block149_in3,
  input block150_state_hi,
  input [3:0] block152_in_hi,
  input [1023:0] block153_in,
  input [6:0] block153_sel_hi,
  input block154_B_hi,
  input block156_p1c,
  input block156_p1d,
  input block156_p1e,
  input block157_bump_right,
  input [253:0] block158_in_hi,
  input block159_k,
  input block160_a,
  input block161_A_hi,
  input block161_B_hi,
  input block163_bump_right,
  input block163_ground,
  input [6:0] block164_in_hi,
  input [3:0] block167_d_hi,
  input block168_p1f,
  input block169_b,
  input [6:0] block172_d_hi,
  input block173_a,
  input block173_b,
  input block174_k,
  input [6:0] block175_d_hi,
  input [98:0] block176_in_hi,
  input block177_fan_on,
  input [1:0] block178_in_hi,
  input block179_p1d,
  input block179_p1e,
  input block179_p2b,
  input block179_p2c,
  input block179_p2d,
  input [30:0] block180_in_hi,
  input [1:0] block182_a_hi,
  input [6:0] block184_d_hi,
  input block187_load,
  input [510:0] block187_data_hi,
  input block190_a,
  input [98:0] block191_in_hi,
  input block193_bump_left,
  input block193_bump_right,
  input block193_dig,
  input block194_a,
  input block195_b,
  input block196_j,
  input block200_a,
  input [6:0] block202_a_hi,
  input [7:0] block202_b,
  input block203_a,
  input block204_k,
  input [510:0] block206_data_hi,
  input block208_p1f,
  input [15:0] block209_a,
  input [14:0] block209_b_hi,
  input [14:0] block209_c_hi,
  input [14:0] block209_d_hi,
  input [14:0] block209_e_hi,
  input [14:0] block209_f_hi,
  input [15:0] block209_h,
  input [15:0] block209_i,
  input [2:0] block209_sel_hi,
  input [6:0] block211_in_hi,
  input [7:0] block213_a_hi,
  input [15:0] block213_b,
  input [14:0] block213_d_hi,
  input [14:0] block213_e_hi,
  input [15:0] block213_f,
  input [14:0] block213_h_hi,
  input [14:0] block213_i_hi,
  input [2:0] block213_sel_hi,
  input [510:0] block216_data_hi,
  input block217_bump_left,
  input block217_bump_right,
  input block219_bump_right,
  input block219_dig,
  input [30:0] block220_in_hi,
  input [6:0] block221_in_hi,
  input block222_a,
  input block222_c,
  input [6:0] block223_in_hi,
  input block225_d,
  input block226_a,
  input block226_b,
  input [1:0] block227_B,
  input [14:0] block232_a_hi,
  input [14:0] block232_b_hi,
  input [14:0] block232_c_hi,
  input [14:0] block232_d_hi,
  input [15:0] block232_e,
  input [14:0] block232_f_hi,
  input [14:0] block232_g_hi,
  input [15:0] block232_h,
  input [15:0] block232_i,
  input [2:0] block232_sel_hi,
  input block233_fan_on,
  input [1:0] block234_a_hi,
  input [1:0] block234_b_hi,
  input [4:0] block237_code_hi,
  input block238_x3,
  input block239_predict_taken,
  input [31:0] block239_train_history,
  input [6:0] block243_in_hi,
  input [14:0] block244_b_hi,
  input [14:0] block244_c_hi,
  input [14:0] block244_d_hi,
  input [15:0] block244_e,
  input [14:0] block244_f_hi,
  input [14:0] block244_g_hi,
  input [14:0] block244_h_hi,
  input [14:0] block244_i_hi,
  input [2:0] block244_sel_hi,
  input [6:0] block245_b_hi,
  input [98:0] block246_in_hi,
  input block247_x,
  input block249_load,
  input [495:0] block249_data_hi,
  input [6:0] block252_d_hi,
  input block253_b,
  input [6:0] block254_in_hi,
  input [1:0] block257_a_hi,
  input [6:0] block259_d_hi,
  input block260_bump_right,
  input block260_ground,
  input [2:0] block263_in_hi,
  input [6:0] block264_d_hi,
  input [30:0] block266_in_hi,
  input block268_c,
  input [1:0] block269_a_hi,
  input [1:0] block269_b_hi,
  input block270_bump_right,
  input [1:0] block271_data0_hi,
  input [2:0] block271_data1_hi,
  input [2:0] block271_data2_hi,
  input [3:0] block271_data4,
  input [3:0] block271_data5,
  input block272_b,
  input block275_dig,
  input [6:0] block276_code_hi,
  input [511:0] block277_data,
  input [3:0] block279_d_hi,
  input block280_c,
  input block280_d,
  input [6:0] block281_d_hi,
  input block284_load,
  input [503:0] block284_data_hi,
  input block285_load,
  input [479:0] block285_data_hi,
  input block286_b,
  input [246:0] block288_in_hi,
  input [3:0] block290_in_hi,
  input block292_x3,
  input [6:0] block294_in_hi,
  input block295_c,
  input [2:0] block297_in_hi,
  input [6:0] block298_in_hi,
  input block299_a,
  input [6:0] block300_in_hi,
  input [503:0] block301_data_hi,
  input block302_cin,
  input [7:0] block306_a,
  input [6:0] block306_b_hi,
  input [30:0] block308_in_hi,
  input block309_b,
  input block311_too_hot,
  input [1:0] block312_sel_hi,
  input [3:0] block312_data0,
  input [2:0] block312_data1_hi,
  input [2:0] block312_data2_hi,
  input [3:0] block312_data3,
  input [2:0] block312_data5_hi,
  input [30:0] block316_in_hi,
  input block317_c,
  input block318_c,
  input [510:0] block319_data_hi,
  input block320_a,
  input [6:0] block321_in_hi,
  input [2:0] block322_in_hi,
  input block323_a,
  input block324_load,
  input [510:0] block324_data_hi,
  input block325_c,
  input [503:0] block326_data_hi,
  input [3:0] block327_data0,
  input [2:0] block327_data1_hi,
  input [2:0] block327_data2_hi,
  input [2:0] block327_data3_hi,
  input [2:0] block327_data5_hi,
  input block330_p1a,
  input block330_p2d,
  input [6:0] block331_d_hi,
  input [1:0] block332_a_hi,
  input [1015:0] block333_in_hi,
  input [6:0] block336_in_hi,
  input [2:0] block337_in_hi,
  input block338_predict_valid,
  input block338_predict_taken,
  input block338_train_mispredicted,
  input [31:0] block338_train_history,
  input block339_load,
  input [510:0] block339_data_hi,
  input [6:0] block340_in_hi,
  input [1:0] block341_sel_hi,
  input [3:0] block341_data1,
  input [3:0] block341_data3,
  input [2:0] block341_data4_hi,
  input [3:0] block342_a_hi,
  input [6:0] block342_b_hi,
  input [7:0] block342_c,
  input [6:0] block342_d_hi,
  input block343_x3,
  input block344_bump_left,
  input block344_bump_right,
  input block344_ground,
  input [6:0] block345_d_hi,
  input [6:0] block346_b_hi,
  input [6:0] block347_d_hi,
  input [1015:0] block348_in_hi,
  input [6:0] block348_sel_hi,
  input block350_c,
  input [6:0] block351_code_hi,
  input [1:0] block353_sel_hi,
  input [2:0] block353_data0_hi,
  input [2:0] block353_data1_hi,
  input [3:0] block353_data5,
  input [5:0] block355_in_hi,
  input block356_b,
  input block356_d,
  input block357_b,
  input block357_d,
  input [98:0] block358_in_hi,
  input block360_in3,
  input [6:0] block361_code_hi,
  input [2:0] block363_in_hi,
  input block364_in,
  input block365_bump_right,
  input [1:0] block366_a_hi,
  input [1:0] block367_sel_hi,
  input [2:0] block367_data1_hi,
  input [2:0] block367_data2_hi,
  input [2:0] block367_data5_hi,
  input [3:0] block368_a_hi,
  input [7:0] block368_b,
  input [7:0] block368_d,
  input [510:0] block370_data_hi,
  input [15:0] block371_a,
  input [15:0] block371_c,
  input [14:0] block371_d_hi,
  input [14:0] block371_e_hi,
  input [14:0] block371_f_hi,
  input [14:0] block371_g_hi,
  input [14:0] block371_h_hi,
  input [14:0] block371_i_hi,
  input [83:0] block372_in_hi,
  input block374_b,
  input [6:0] block375_d_hi,
  input [2:0] block376_in_hi,
  input [2:0] block377_a,
  input [1:0] block377_b_hi,
  input [1:0] block378_a_hi,
  input [6:0] block379_a_hi,
  input [7:0] block379_b,
  input [5:0] block379_c_hi,
  input [7:0] block379_d,
  input [6:0] block380_d_hi,
  input [6:0] block381_code_hi,
  input [4:0] block382_d_hi,
  input [1:0] block383_a_hi,
  input block385_a,
  input block387_too_hot,
  input block388_cin,
  input [6:0] block389_a_hi,
  input [7:0] block389_b,
  input [6:0] block389_c_hi,
  input [6:0] block389_d_hi,
  input [2:0] block390_in_hi,
  input [83:0] block391_in_hi,
  input block392_predict_valid,
  input [30:0] block392_train_history_hi,
  input [6:0] block393_d_hi,
  input [6:0] block396_d_hi,
  input block397_predict_taken,
  input block397_train_taken,
  input [30:0] block397_train_history_hi,
  input [2:0] block399_in_hi,
  input [1:0] block400_in_hi,
  input block401_state_hi,
  input [253:0] block402_in_hi,
  input [97:0] block404_in_hi,
  input [154:0] block405_in_hi,
  input block407_b_hi,
  input block408_bump_left,
  input block408_bump_right,
  input block408_ground,
  input block410_a,
  input block411_A_hi,
  input block411_B_hi,
  input block412_b,
  input block413_a,
  input [6:0] block414_d_hi,
  input block415_bump_right,
  input block415_dig,
  input block416_c,
  input [98:0] block420_in_hi,
  input [30:0] block421_train_history_hi,
  input block422_a,
  input [14:0] block423_a_hi,
  input [15:0] block423_b,
  input [14:0] block423_c_hi,
  input [14:0] block423_d_hi,
  input [15:0] block423_e,
  input [14:0] block423_f_hi,
  input [14:0] block423_g_hi,
  input [15:0] block423_h,
  input [14:0] block423_i_hi,
  input [3:0] block423_sel,
  input block424_B_hi,
  input block425_in3,
  input [98:0] block426_in_hi,
  input [1:0] block427_in_hi,
  input [253:0] block430_in_hi,
  input block432_a,
  input block432_d,
  input [6:0] block433_in_hi,
  input [6:0] block435_a_hi,
  input [7:0] block435_b,
  input block436_a,
  input [6:0] block437_in_hi,
  input block438_d,
  input [11:0] block439_b_hi,
  input [12:0] block439_c_hi,
  input [15:0] block439_d,
  input [14:0] block439_e_hi,
  input [15:0] block439_f,
  input [14:0] block439_g_hi,
  input [14:0] block439_i_hi,
  input [3:0] block439_sel,
  input block28_mode,
  input block28_too_cold,
  input block28_fan_on,
  input block67_bump_right,
  input block67_ground,
  input [7:0] block114_in,
  input block122_bump_left,
  input block122_bump_right,
  input block122_ground,
  input block194_b,
  input block219_bump_left,
  input block219_ground,
  input block251_in,
  input block352_in,
  input [3:0] block386_in,
  input [7:0] block418_in,
  output block27_walk_left,
  output block27_walk_right,
  output block65_z,
  output block66_aaah,
  output [24:0] block112_out,
  output block120_digging,
  output block121_out,
  output block218_out_always_ff,
  output block250_z,
  output [3:0] block351_out,
  output [15:0] block383_q,
  output [24:0] block417_out,
  output block440_f
);

  wire [99:0] block1_out_both;
  wire [99:0] block1_out_any;
  wire [99:0] block1_out_different;
  wire [2:0] block2_out_or_bitwise;
  wire block2_out_or_logical;
  wire [5:0] block2_out_not;
  wire block3_walk_left;
  wire block3_walk_right;
  wire block3_aaah;
  wire block3_digging;
  wire block4_Q;
  wire block5_q;
  wire [7:0] block6_min;
  wire block7_out;
  wire block8_out;
  wire [99:0] block9_out_both;
  wire [99:0] block9_out_any;
  wire [99:0] block9_out_different;
  wire block10_walk_left;
  wire block10_walk_right;
  wire block10_aaah;
  wire [15:0] block11_q;
  wire [99:0] block12_out;
  wire block13_out;
  wire [7:0] block14_min;
  wire [1:0] block15_next_state;
  wire block15_out;
  wire block16_out_xor;
  wire block17_walk_left;
  wire block17_walk_right;
  wire block17_aaah;
  wire [511:0] block18_q;
  wire [1:0] block19_next_state;
  wire block19_out;
  wire block20_out;
  wire [7:0] block21_q;
  wire [7:0] block22_q;
  wire [7:0] block23_out;
  wire block24_f;
  wire block25_out_and;
  wire block25_out_or;
  wire block25_out_xor;
  wire block25_out_nand;
  wire block25_out_nor;
  wire block25_out_xnor;
  wire block25_out_anotb;
  wire block26_out;
  wire block26_out_n;
  wire block27_aaah;
  wire block28_heater;
  wire block28_aircon;
  wire block28_fan;
  wire block29_walk_left;
  wire block29_walk_right;
  wire block29_aaah;
  wire block29_digging;
  wire block30_f;
  wire [3:0] block31_out;
  wire [31:0] block32_predict_history;
  wire [2:0] block33_pos;
  wire [7:0] block34_out;
  wire block35_q;
  wire block35_state;
  wire block36_out_and;
  wire block36_out_or;
  wire block36_out_xor;
  wire block36_out_nand;
  wire block36_out_nor;
  wire block36_out_xnor;
  wire block36_out_anotb;
  wire block37_f;
  wire block38_out;
  wire block39_f;
  wire block40_f;
  wire [31:0] block41_out;
  wire block42_q;
  wire block42_state;
  wire [99:0] block43_out;
  wire block44_p1y;
  wire block44_p2y;
  wire [1:0] block45_out;
  wire [1:0] block46_pos;
  wire [31:0] block47_predict_history;
  wire [1:0] block48_out;
  wire [99:0] block49_out_both;
  wire [99:0] block49_out_any;
  wire [99:0] block49_out_different;
  wire [7:0] block50_out;
  wire block51_out_xor;
  wire block52_f;
  wire block53_heater;
  wire block53_aircon;
  wire block53_fan;
  wire block54_z;
  wire [99:0] block55_out;
  wire block56_out;
  wire block56_out_n;
  wire [2:0] block57_out_or_bitwise;
  wire block57_out_or_logical;
  wire [5:0] block57_out_not;
  wire block58_f;
  wire block59_walk_left;
  wire block59_walk_right;
  wire block59_aaah;
  wire block59_digging;
  wire block60_out_xor;
  wire [2:0] block61_out_or_bitwise;
  wire block61_out_or_logical;
  wire [5:0] block61_out_not;
  wire block62_out_xor;
  wire [31:0] block63_out;
  wire block64_z;
  wire block66_walk_left;
  wire block66_walk_right;
  wire block66_digging;
  wire block67_walk_left;
  wire block67_walk_right;
  wire block67_aaah;
  wire block67_digging;
  wire block68_out_assign;
  wire block68_out_always_comb;
  wire block68_out_always_ff;
  wire [511:0] block69_q;
  wire [3:0] block70_out;
  wire block71_out;
  wire block72_out_assign;
  wire block72_out_alwaysblock;
  wire block73_p1y;
  wire block73_p2y;
  wire block74_z;
  wire block75_f;
  wire block76_out;
  wire [7:0] block77_q;
  wire block78_q;
  wire [7:0] block79_min;
  wire block80_done;
  wire block81_out;
  wire block82_z;
  wire [99:0] block83_out;
  wire block84_out_xor;
  wire block85_walk_left;
  wire block85_walk_right;
  wire block85_aaah;
  wire block85_digging;
  wire block86_Q;
  wire [1:0] block87_next_state;
  wire block87_out;
  wire block88_out;
  wire [1:0] block89_next_state;
  wire block89_out;
  wire block90_out;
  wire block91_out;
  wire [31:0] block92_predict_history;
  wire block93_Q;
  wire block94_z;
  wire block95_out;
  wire block96_heater;
  wire block96_aircon;
  wire block96_fan;
  wire [7:0] block97_q;
  wire [99:0] block98_out_both;
  wire [99:0] block98_out_any;
  wire [99:0] block98_out_different;
  wire block99_q;
  wire block100_out;
  wire [2:0] block101_pos;
  wire [3:0] block102_out;
  wire [7:0] block103_s;
  wire block103_overflow;
  wire [2:0] block104_out_or_bitwise;
  wire block104_out_or_logical;
  wire [5:0] block104_out_not;
  wire [3:0] block105_out;
  wire block105_valid;
  wire block106_out_assign;
  wire block106_out_always_comb;
  wire block106_out_always_ff;
  wire [3:0] block107_out;
  wire [7:0] block108_q;
  wire block109_heater;
  wire block109_aircon;
  wire block109_fan;
  wire [7:0] block110_min;
  wire block111_out_and;
  wire block111_out_or;
  wire block111_out_xor;
  wire [7:0] block113_s;
  wire block113_overflow;
  wire [2:0] block114_pos;
  wire block115_out;
  wire [7:0] block116_out;
  wire block117_z;
  wire block118_q;
  wire [3:0] block119_q;
  wire block120_walk_left;
  wire block120_walk_right;
  wire block120_aaah;
  wire block122_walk_left;
  wire block122_walk_right;
  wire block122_aaah;
  wire block122_digging;
  wire block123_out;
  wire block124_walk_left;
  wire block124_walk_right;
  wire [15:0] block125_out;
  wire block126_p1y;
  wire block126_p2y;
  wire block127_q;
  wire block128_Q;
  wire [3:0] block129_out;
  wire [1:0] block130_pos;
  wire [3:0] block131_out;
  wire block132_out_xor;
  wire block133_q;
  wire [3:0] block134_out;
  wire block135_q;
  wire block135_state;
  wire [3:0] block136_q;
  wire block137_f;
  wire block138_f;
  wire [7:0] block139_q;
  wire block140_out_assign;
  wire block140_out_always_comb;
  wire block140_out_always_ff;
  wire [1:0] block141_next_state;
  wire block141_out;
  wire [31:0] block142_out;
  wire [7:0] block143_out;
  wire block144_walk_left;
  wire block144_walk_right;
  wire block144_aaah;
  wire block144_digging;
  wire block145_out;
  wire block145_out_n;
  wire [3:0] block146_q;
  wire [511:0] block147_q;
  wire [3:0] block148_out;
  wire block148_valid;
  wire block149_out;
  wire [1:0] block150_next_state;
  wire block150_out;
  wire [1:0] block151_out;
  wire [7:0] block152_out;
  wire [3:0] block153_out;
  wire block154_z;
  wire block155_walk_left;
  wire block155_walk_right;
  wire block155_aaah;
  wire block156_p1y;
  wire block156_p2y;
  wire block157_walk_left;
  wire block157_walk_right;
  wire [7:0] block158_out;
  wire block159_Q;
  wire block160_out_assign;
  wire block160_out_alwaysblock;
  wire block161_z;
  wire block162_out;
  wire block163_walk_left;
  wire block163_walk_right;
  wire block163_aaah;
  wire block164_done;
  wire block165_cout;
  wire block165_sum;
  wire [3:0] block166_q;
  wire [7:0] block167_q;
  wire block168_p1y;
  wire block168_p2y;
  wire block169_out_and;
  wire block169_out_or;
  wire block169_out_xor;
  wire block169_out_nand;
  wire block169_out_nor;
  wire block169_out_xnor;
  wire block169_out_anotb;
  wire block170_z;
  wire block171_z;
  wire [7:0] block172_q;
  wire block173_cout;
  wire block173_sum;
  wire block174_Q;
  wire [7:0] block175_q;
  wire [99:0] block176_out_both;
  wire [99:0] block176_out_any;
  wire [99:0] block176_out_different;
  wire block177_heater;
  wire block177_aircon;
  wire block177_fan;
  wire [1:0] block178_out;
  wire block179_p1y;
  wire block179_p2y;
  wire [31:0] block180_out;
  wire block181_z;
  wire [15:0] block182_q;
  wire block183_out;
  wire [7:0] block184_q;
  wire block185_q;
  wire block186_q;
  wire [511:0] block187_q;
  wire block188_out_and;
  wire block188_out_or;
  wire block188_out_xor;
  wire block189_walk_left;
  wire block189_walk_right;
  wire block190_out_assign;
  wire block190_out_always_comb;
  wire block190_out_always_ff;
  wire [99:0] block191_out_both;
  wire [99:0] block191_out_any;
  wire [99:0] block191_out_different;
  wire block192_out;
  wire block193_walk_left;
  wire block193_walk_right;
  wire block193_aaah;
  wire block193_digging;
  wire block194_q;
  wire block194_state;
  wire block195_out;
  wire block195_out_n;
  wire block196_Q;
  wire block197_cout;
  wire block197_sum;
  wire block198_z;
  wire block199_walk_left;
  wire block199_walk_right;
  wire block200_out_assign;
  wire block200_out_always_comb;
  wire block200_out_always_ff;
  wire block201_q;
  wire [7:0] block202_s;
  wire block202_overflow;
  wire block203_out;
  wire block203_out_n;
  wire block204_Q;
  wire block205_walk_left;
  wire block205_walk_right;
  wire [511:0] block206_q;
  wire block207_f;
  wire block208_p1y;
  wire block208_p2y;
  wire [15:0] block209_out;
  wire block210_f;
  wire [31:0] block211_out;
  wire [7:0] block212_out;
  wire [15:0] block213_out;
  wire block214_out_and;
  wire block214_out_or;
  wire block214_out_xor;
  wire block215_out;
  wire [511:0] block216_q;
  wire block217_walk_left;
  wire block217_walk_right;
  wire block217_aaah;
  wire block217_digging;
  wire block218_out_assign;
  wire block218_out_always_comb;
  wire block219_walk_left;
  wire block219_walk_right;
  wire block219_aaah;
  wire block219_digging;
  wire [31:0] block220_out;
  wire [7:0] block221_out;
  wire block222_out;
  wire [7:0] block223_out;
  wire [3:0] block224_out;
  wire block224_valid;
  wire block225_q;
  wire [24:0] block226_out;
  wire block227_z;
  wire block228_out_assign;
  wire block228_out_alwaysblock;
  wire block229_q;
  wire block230_out_and;
  wire block230_out_or;
  wire block230_out_xor;
  wire block230_out_nand;
  wire block230_out_nor;
  wire block230_out_xnor;
  wire block230_out_anotb;
  wire block231_out;
  wire [15:0] block232_out;
  wire block233_heater;
  wire block233_aircon;
  wire block233_fan;
  wire [2:0] block234_out_or_bitwise;
  wire block234_out_or_logical;
  wire [5:0] block234_out_not;
  wire [3:0] block235_q;
  wire block236_out_and;
  wire block236_out_or;
  wire block236_out_xor;
  wire [3:0] block237_out;
  wire block237_valid;
  wire block238_f;
  wire [31:0] block239_predict_history;
  wire block240_q;
  wire block240_state;
  wire [31:0] block241_out;
  wire block242_walk_left;
  wire block242_walk_right;
  wire block243_done;
  wire [15:0] block244_out;
  wire [7:0] block245_s;
  wire block245_overflow;
  wire [99:0] block246_out;
  wire block247_z;
  wire [15:0] block248_q;
  wire [511:0] block249_q;
  wire block251_out;
  wire [7:0] block252_q;
  wire block253_out;
  wire [2:0] block254_pos;
  wire block255_out;
  wire block256_z;
  wire [15:0] block257_q;
  wire block258_out_assign;
  wire block258_out_always_comb;
  wire block258_out_always_ff;
  wire [7:0] block259_q;
  wire block260_walk_left;
  wire block260_walk_right;
  wire block260_aaah;
  wire block261_out_and;
  wire block261_out_or;
  wire block261_out_xor;
  wire block261_out_nand;
  wire block261_out_nor;
  wire block261_out_xnor;
  wire block261_out_anotb;
  wire block262_q;
  wire [1:0] block263_pos;
  wire [7:0] block264_q;
  wire block265_q;
  wire block265_state;
  wire [31:0] block266_out;
  wire block267_out;
  wire block268_out;
  wire block268_out_n;
  wire [2:0] block269_out_or_bitwise;
  wire block269_out_or_logical;
  wire [5:0] block269_out_not;
  wire block270_walk_left;
  wire block270_walk_right;
  wire [3:0] block271_out;
  wire block272_q;
  wire block273_out;
  wire block274_out;
  wire block275_walk_left;
  wire block275_walk_right;
  wire block275_aaah;
  wire block275_digging;
  wire [3:0] block276_out;
  wire block276_valid;
  wire [511:0] block277_q;
  wire [99:0] block278_out;
  wire [7:0] block279_q;
  wire block280_out;
  wire [7:0] block281_q;
  wire block282_z;
  wire [31:0] block283_out;
  wire [511:0] block284_q;
  wire [511:0] block285_q;
  wire block286_out;
  wire [7:0] block287_out;
  wire [7:0] block288_out;
  wire [3:0] block289_q;
  wire [31:0] block290_out;
  wire [31:0] block291_out;
  wire block292_f;
  wire block293_cout;
  wire block293_sum;
  wire block294_done;
  wire block295_out;
  wire block295_out_n;
  wire block296_walk_left;
  wire block296_walk_right;
  wire block296_aaah;
  wire block297_out_and;
  wire block297_out_or;
  wire block297_out_xor;
  wire block298_done;
  wire block299_out_and;
  wire block299_out_or;
  wire block299_out_xor;
  wire block299_out_nand;
  wire block299_out_nor;
  wire block299_out_xnor;
  wire block299_out_anotb;
  wire [7:0] block300_out;
  wire [511:0] block301_q;
  wire block302_cout;
  wire block302_sum;
  wire block303_out_and;
  wire block303_out_or;
  wire block303_out_xor;
  wire block303_out_nand;
  wire block303_out_nor;
  wire block303_out_xnor;
  wire block303_out_anotb;
  wire block304_out;
  wire block305_out;
  wire [7:0] block306_s;
  wire block306_overflow;
  wire block307_z;
  wire [31:0] block308_out;
  wire [24:0] block309_out;
  wire block310_out;
  wire block311_heater;
  wire block311_aircon;
  wire block311_fan;
  wire [3:0] block312_out;
  wire block313_out;
  wire block314_z;
  wire [3:0] block315_q;
  wire [31:0] block316_out;
  wire block317_q;
  wire [24:0] block318_out;
  wire [511:0] block319_q;
  wire block320_q;
  wire block321_done;
  wire [1:0] block322_pos;
  wire block323_out_assign;
  wire block323_out_alwaysblock;
  wire [511:0] block324_q;
  wire block325_out;
  wire [511:0] block326_q;
  wire [3:0] block327_out;
  wire block328_z;
  wire block329_out;
  wire block330_p1y;
  wire block330_p2y;
  wire [7:0] block331_q;
  wire [15:0] block332_q;
  wire [3:0] block333_out;
  wire block334_walk_left;
  wire block334_walk_right;
  wire block334_aaah;
  wire block335_out;
  wire block336_done;
  wire block337_out_and;
  wire block337_out_or;
  wire block337_out_xor;
  wire [31:0] block338_predict_history;
  wire [511:0] block339_q;
  wire [31:0] block340_out;
  wire [3:0] block341_out;
  wire [7:0] block342_min;
  wire block343_f;
  wire block344_walk_left;
  wire block344_walk_right;
  wire block344_aaah;
  wire block344_digging;
  wire [7:0] block345_q;
  wire [7:0] block346_s;
  wire block346_overflow;
  wire [7:0] block347_q;
  wire [3:0] block348_out;
  wire [31:0] block349_out;
  wire block350_q;
  wire block351_valid;
  wire block352_out;
  wire [3:0] block353_out;
  wire [1:0] block354_out;
  wire [31:0] block355_out;
  wire [24:0] block356_out;
  wire block357_out;
  wire [99:0] block358_out_both;
  wire [99:0] block358_out_any;
  wire [99:0] block358_out_different;
  wire block359_done;
  wire block360_out;
  wire [3:0] block361_out;
  wire block361_valid;
  wire block362_cout;
  wire block362_sum;
  wire [1:0] block363_pos;
  wire [1:0] block364_next_state;
  wire block364_out;
  wire block365_walk_left;
  wire block365_walk_right;
  wire [15:0] block366_q;
  wire [3:0] block367_out;
  wire [7:0] block368_min;
  wire block369_q;
  wire block369_state;
  wire [511:0] block370_q;
  wire [15:0] block371_out;
  wire [99:0] block372_out;
  wire block373_out_and;
  wire block373_out_or;
  wire block373_out_xor;
  wire block373_out_nand;
  wire block373_out_nor;
  wire block373_out_xnor;
  wire block373_out_anotb;
  wire block374_out_assign;
  wire block374_out_alwaysblock;
  wire [7:0] block375_q;
  wire [1:0] block376_pos;
  wire [2:0] block377_out_or_bitwise;
  wire block377_out_or_logical;
  wire [5:0] block377_out_not;
  wire [15:0] block378_q;
  wire [7:0] block379_min;
  wire [7:0] block380_q;
  wire [3:0] block381_out;
  wire block381_valid;
  wire [7:0] block382_q;
  wire [7:0] block384_s;
  wire block384_overflow;
  wire block385_out_assign;
  wire block385_out_alwaysblock;
  wire block386_out_and;
  wire block386_out_or;
  wire block386_out_xor;
  wire block387_heater;
  wire block387_aircon;
  wire block387_fan;
  wire block388_cout;
  wire block388_sum;
  wire [7:0] block389_min;
  wire [1:0] block390_pos;
  wire [99:0] block391_out;
  wire [31:0] block392_predict_history;
  wire [7:0] block393_q;
  wire block394_out;
  wire block395_cout;
  wire block395_sum;
  wire [7:0] block396_q;
  wire [31:0] block397_predict_history;
  wire [2:0] block398_pos;
  wire block399_out_and;
  wire block399_out_or;
  wire block399_out_xor;
  wire [1:0] block400_out;
  wire [1:0] block401_next_state;
  wire block401_out;
  wire [7:0] block402_out;
  wire [1:0] block403_out;
  wire [99:0] block404_out_both;
  wire [99:0] block404_out_any;
  wire [99:0] block404_out_different;
  wire [7:0] block405_out;
  wire block406_z;
  wire [2:0] block407_out_or_bitwise;
  wire block407_out_or_logical;
  wire [5:0] block407_out_not;
  wire block408_walk_left;
  wire block408_walk_right;
  wire block408_aaah;
  wire block408_digging;
  wire [1:0] block409_pos;
  wire block410_out_assign;
  wire block410_out_alwaysblock;
  wire block411_z;
  wire [24:0] block412_out;
  wire block413_out;
  wire [7:0] block414_q;
  wire block415_walk_left;
  wire block415_walk_right;
  wire block415_aaah;
  wire block415_digging;
  wire block416_out;
  wire [2:0] block418_pos;
  wire block419_out;
  wire block420_out_xor;
  wire [31:0] block421_predict_history;
  wire block422_out_assign;
  wire block422_out_always_comb;
  wire block422_out_always_ff;
  wire [15:0] block423_out;
  wire block424_z;
  wire block425_out;
  wire block426_out_xor;
  wire [1:0] block427_out;
  wire block428_out;
  wire block429_out_assign;
  wire block429_out_alwaysblock;
  wire [7:0] block430_out;
  wire [3:0] block431_q;
  wire block432_out;
  wire block432_out_n;
  wire [2:0] block433_pos;
  wire block434_out;
  wire [7:0] block435_s;
  wire block435_overflow;
  wire block436_q;
  wire block436_state;
  wire [2:0] block437_pos;
  wire [24:0] block438_out;
  wire [15:0] block439_out;

  ref_block1 u1 (
    .in(block1_in),
    .out_both(block1_out_both),
    .out_any(block1_out_any),
    .out_different(block1_out_different)
  );

  ref_block2 u2 (
    .a(block2_a),
    .b(block1_out_any[2:0]),
    .out_or_bitwise(block2_out_or_bitwise),
    .out_or_logical(block2_out_or_logical),
    .out_not(block2_out_not)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .bump_left(block1_out_different[0]),
    .bump_right(block2_out_not[0]),
    .ground(block2_out_or_logical),
    .dig(block3_dig),
    .walk_left(block3_walk_left),
    .walk_right(block3_walk_right),
    .aaah(block3_aaah),
    .digging(block3_digging)
  );

  ref_block4 u4 (
    .clk(clk),
    .j(block4_j),
    .k(block3_walk_right),
    .Q(block4_Q)
  );

  ref_block5 u5 (
    .a(block3_walk_left),
    .b(block3_digging),
    .c(block4_Q),
    .d(block2_out_or_bitwise[0]),
    .q(block5_q)
  );

  ref_block6 u6 (
    .a(block1_out_both[7:0]),
    .b(block6_b),
    .c({block6_c_hi, block5_q}),
    .d({block6_d_hi, block3_aaah}),
    .min(block6_min)
  );

  ref_block7 u7 (
    .a(block6_min[0]),
    .b(block3_walk_left),
    .c(block7_c),
    .out(block7_out)
  );

  ref_block8 u8 (
    .a(block7_out),
    .b(block8_b),
    .c(block6_min[0]),
    .out(block8_out)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_out}),
    .out_both(block9_out_both),
    .out_any(block9_out_any),
    .out_different(block9_out_different)
  );

  ref_block10 u10 (
    .clk(clk),
    .areset(reset),
    .bump_left(block10_bump_left),
    .bump_right(block9_out_different[0]),
    .ground(block10_ground),
    .walk_left(block10_walk_left),
    .walk_right(block10_walk_right),
    .aaah(block10_aaah)
  );

  ref_block11 u11 (
    .a(block9_out_both[2:0]),
    .q(block11_q)
  );

  ref_block12 u12 (
    .in({block12_in_hi, block10_walk_right}),
    .out(block12_out)
  );

  ref_block13 u13 (
    .a(block13_a),
    .b(block13_b),
    .c(block11_q[0]),
    .d(block9_out_any[0]),
    .out(block13_out)
  );

  ref_block14 u14 (
    .a(block14_a),
    .b({block14_b_hi, block10_aaah}),
    .c(block14_c),
    .d(block14_d),
    .min(block14_min)
  );

  ref_block15 u15 (
    .in(block15_in),
    .state({block15_state_hi, block13_out}),
    .next_state(block15_next_state),
    .out(block15_out)
  );

  ref_block16 u16 (
    .in({block16_in_hi, block15_next_state}),
    .out_and(),
    .out_or(),
    .out_xor(block16_out_xor)
  );

  ref_block17 u17 (
    .clk(clk),
    .areset(reset),
    .bump_left(block15_out),
    .bump_right(block14_min[0]),
    .ground(block12_out[0]),
    .walk_left(block17_walk_left),
    .walk_right(block17_walk_right),
    .aaah(block17_aaah)
  );

  ref_block18 u18 (
    .clk(clk),
    .load(block17_walk_right),
    .data({block18_data_hi, block17_walk_left}),
    .q(block18_q)
  );

  ref_block19 u19 (
    .in(block19_in),
    .state({block19_state_hi, block17_aaah}),
    .next_state(block19_next_state),
    .out(block19_out)
  );

  ref_block20 u20 (
    .clk(clk),
    .reset(reset),
    .in(block10_walk_left),
    .out(block20_out)
  );

  ref_block21 u21 (
    .clk(clk),
    .areset(reset),
    .d({block21_d_hi, block16_out_xor}),
    .q(block21_q)
  );

  ref_block22 u22 (
    .clk(clk),
    .areset(reset),
    .d({block22_d_hi, block20_out}),
    .q(block22_q)
  );

  ref_block23 u23 (
    .in({block23_in_hi, block19_next_state}),
    .out(block23_out)
  );

  ref_block24 u24 (
    .x3(block19_out),
    .x2(block18_q[0]),
    .x1(block22_q[0]),
    .f(block24_f)
  );

  ref_block25 u25 (
    .a(block25_a),
    .b(block23_out[0]),
    .out_and(block25_out_and),
    .out_or(block25_out_or),
    .out_xor(block25_out_xor),
    .out_nand(block25_out_nand),
    .out_nor(block25_out_nor),
    .out_xnor(block25_out_xnor),
    .out_anotb(block25_out_anotb)
  );

  ref_block26 u26 (
    .a(block25_out_xor),
    .b(block25_out_or),
    .c(block26_c),
    .d(block25_out_and),
    .out(block26_out),
    .out_n(block26_out_n)
  );

  ref_block27 u27 (
    .clk(clk),
    .areset(reset),
    .bump_left(block24_f),
    .bump_right(block26_out_n),
    .ground(block27_ground),
    .walk_left(block27_walk_left),
    .walk_right(block27_walk_right),
    .aaah(block27_aaah)
  );

  ref_block28 u28 (
    .mode(block28_mode),
    .too_cold(block28_too_cold),
    .too_hot(block28_too_hot),
    .fan_on(block28_fan_on),
    .heater(block28_heater),
    .aircon(block28_aircon),
    .fan(block28_fan)
  );

  ref_block29 u29 (
    .clk(clk),
    .areset(reset),
    .bump_left(block26_out),
    .bump_right(block28_heater),
    .ground(block29_ground),
    .dig(block29_dig),
    .walk_left(block29_walk_left),
    .walk_right(block29_walk_right),
    .aaah(block29_aaah),
    .digging(block29_digging)
  );

  ref_block30 u30 (
    .x3(block28_fan),
    .x2(block28_aircon),
    .x1(block25_out_anotb),
    .f(block30_f)
  );

  ref_block31 u31 (
    .in(block31_in),
    .sel({block31_sel_hi, block29_walk_left}),
    .out(block31_out)
  );

  ref_block32 u32 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block25_out_xnor),
    .predict_taken(block21_q[0]),
    .train_mispredicted(block32_train_mispredicted),
    .train_taken(block29_digging),
    .train_history(block32_train_history),
    .predict_history(block32_predict_history)
  );

  ref_block33 u33 (
    .in({block33_in_hi, block29_walk_right}),
    .pos(block33_pos)
  );

  ref_block34 u34 (
    .in({block34_in_hi, block33_pos}),
    .out(block34_out)
  );

  ref_block35 u35 (
    .clk(clk),
    .a(block35_a),
    .b(block29_aaah),
    .q(block35_q),
    .state(block35_state)
  );

  ref_block36 u36 (
    .a(block27_aaah),
    .b(block32_predict_history[0]),
    .out_and(block36_out_and),
    .out_or(block36_out_or),
    .out_xor(block36_out_xor),
    .out_nand(block36_out_nand),
    .out_nor(block36_out_nor),
    .out_xnor(block36_out_xnor),
    .out_anotb(block36_out_anotb)
  );

  ref_block37 u37 (
    .x({block37_x_hi, block36_out_or}),
    .f(block37_f)
  );

  ref_block38 u38 (
    .clk(clk),
    .reset(reset),
    .in(block34_out[0]),
    .out(block38_out)
  );

  ref_block39 u39 (
    .x3(block39_x3),
    .x2(block36_out_nand),
    .x1(block35_q),
    .f(block39_f)
  );

  ref_block40 u40 (
    .x({block40_x_hi, block36_out_nor}),
    .f(block40_f)
  );

  ref_block41 u41 (
    .in({block41_in_hi, block40_f}),
    .out(block41_out)
  );

  ref_block42 u42 (
    .clk(clk),
    .a(block42_a),
    .b(block39_f),
    .q(block42_q),
    .state(block42_state)
  );

  ref_block43 u43 (
    .in({block43_in_hi, block36_out_xnor}),
    .out(block43_out)
  );

  ref_block44 u44 (
    .p1a(block44_p1a),
    .p1b(block44_p1b),
    .p1c(block44_p1c),
    .p1d(block42_q),
    .p1e(block44_p1e),
    .p1f(block36_out_and),
    .p2a(block38_out),
    .p2b(block44_p2b),
    .p2c(block36_out_anotb),
    .p2d(block44_p2d),
    .p1y(block44_p1y),
    .p2y(block44_p2y)
  );

  ref_block45 u45 (
    .in({block45_in_hi, block44_p2y}),
    .out(block45_out)
  );

  ref_block46 u46 (
    .in({block46_in_hi, block44_p1y}),
    .pos(block46_pos)
  );

  ref_block47 u47 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block47_predict_valid),
    .predict_taken(block46_pos[0]),
    .train_mispredicted(block41_out[0]),
    .train_taken(block36_out_xor),
    .train_history({block47_train_history_hi, block35_state}),
    .predict_history(block47_predict_history)
  );

  ref_block48 u48 (
    .in({block48_in_hi, block45_out}),
    .out(block48_out)
  );

  ref_block49 u49 (
    .in({block49_in_hi, block37_f}),
    .out_both(block49_out_both),
    .out_any(block49_out_any),
    .out_different(block49_out_different)
  );

  ref_block50 u50 (
    .in({block50_in_hi, block42_state}),
    .out(block50_out)
  );

  ref_block51 u51 (
    .in(block49_out_both),
    .out_and(),
    .out_or(),
    .out_xor(block51_out_xor)
  );

  ref_block52 u52 (
    .x(block49_out_any[3:0]),
    .f(block52_f)
  );

  ref_block53 u53 (
    .mode(block53_mode),
    .too_cold(block25_out_nand),
    .too_hot(block48_out[0]),
    .fan_on(block31_out[0]),
    .heater(block53_heater),
    .aircon(block53_aircon),
    .fan(block53_fan)
  );

  ref_block54 u54 (
    .x(block53_fan),
    .y(block53_heater),
    .z(block54_z)
  );

  ref_block55 u55 (
    .in({block55_in_hi, block54_z}),
    .out(block55_out)
  );

  ref_block56 u56 (
    .a(block50_out[0]),
    .b(block56_b),
    .c(block56_c),
    .d(block56_d),
    .out(block56_out),
    .out_n(block56_out_n)
  );

  ref_block57 u57 (
    .a(block43_out[2:0]),
    .b(block55_out[2:0]),
    .out_or_bitwise(block57_out_or_bitwise),
    .out_or_logical(block57_out_or_logical),
    .out_not(block57_out_not)
  );

  ref_block58 u58 (
    .x({block58_x_hi, block57_out_or_bitwise}),
    .f(block58_f)
  );

  ref_block59 u59 (
    .clk(clk),
    .areset(reset),
    .bump_left(block56_out),
    .bump_right(block59_bump_right),
    .ground(block53_aircon),
    .dig(block59_dig),
    .walk_left(block59_walk_left),
    .walk_right(block59_walk_right),
    .aaah(block59_aaah),
    .digging(block59_digging)
  );

  ref_block60 u60 (
    .in({block60_in_hi, block58_f}),
    .out_and(),
    .out_or(),
    .out_xor(block60_out_xor)
  );

  ref_block61 u61 (
    .a(block49_out_different[2:0]),
    .b({block61_b_hi, block59_walk_left}),
    .out_or_bitwise(block61_out_or_bitwise),
    .out_or_logical(block61_out_or_logical),
    .out_not(block61_out_not)
  );

  ref_block62 u62 (
    .in({block62_in_hi, block57_out_not}),
    .out_and(),
    .out_or(),
    .out_xor(block62_out_xor)
  );

  ref_block63 u63 (
    .in({block63_in_hi, block62_out_xor}),
    .out(block63_out)
  );

  ref_block64 u64 (
    .clk(clk),
    .x(block30_f),
    .z(block64_z)
  );

  ref_block65 u65 (
    .x(block63_out[0]),
    .y(block65_y),
    .z(block65_z)
  );

  ref_block66 u66 (
    .clk(clk),
    .areset(reset),
    .bump_left(block64_z),
    .bump_right(block61_out_not[0]),
    .ground(block57_out_or_logical),
    .dig(block59_walk_right),
    .walk_left(block66_walk_left),
    .walk_right(block66_walk_right),
    .aaah(block66_aaah),
    .digging(block66_digging)
  );

  ref_block67 u67 (
    .clk(clk),
    .areset(reset),
    .bump_left(block67_bump_left),
    .bump_right(block67_bump_right),
    .ground(block67_ground),
    .dig(block67_dig),
    .walk_left(block67_walk_left),
    .walk_right(block67_walk_right),
    .aaah(block67_aaah),
    .digging(block67_digging)
  );

  ref_block68 u68 (
    .clk(clk),
    .a(block47_predict_history[0]),
    .b(block61_out_or_logical),
    .out_assign(block68_out_assign),
    .out_always_comb(block68_out_always_comb),
    .out_always_ff(block68_out_always_ff)
  );

  ref_block69 u69 (
    .clk(clk),
    .load(block67_walk_right),
    .data({block69_data_hi, block67_walk_left}),
    .q(block69_q)
  );

  ref_block70 u70 (
    .sel({block70_sel_hi, block60_out_xor}),
    .data0(block70_data0),
    .data1(block70_data1),
    .data2({block70_data2_hi, block59_digging}),
    .data3({block70_data3_hi, block59_aaah}),
    .data4(block70_data4),
    .data5({block70_data5_hi, block52_f}),
    .out(block70_out)
  );

  ref_block71 u71 (
    .in1(block71_in1),
    .in2(block67_aaah),
    .in3(block71_in3),
    .out(block71_out)
  );

  ref_block72 u72 (
    .a(block72_a),
    .b(block66_walk_left),
    .out_assign(block72_out_assign),
    .out_alwaysblock(block72_out_alwaysblock)
  );

  ref_block73 u73 (
    .p1a(block73_p1a),
    .p1b(block73_p1b),
    .p1c(block56_out_n),
    .p1d(block68_out_assign),
    .p1e(block68_out_always_comb),
    .p1f(block70_out[0]),
    .p2a(block73_p2a),
    .p2b(block67_digging),
    .p2c(block72_out_alwaysblock),
    .p2d(block73_p2d),
    .p1y(block73_p1y),
    .p2y(block73_p2y)
  );

  ref_block74 u74 (
    .x(block72_out_assign),
    .y(block51_out_xor),
    .z(block74_z)
  );

  ref_block75 u75 (
    .x({block75_x_hi, block73_p2y}),
    .f(block75_f)
  );

  ref_block76 u76 (
    .a(block76_a),
    .b(block71_out),
    .c(block75_f),
    .d(block66_walk_right),
    .out(block76_out)
  );

  ref_block77 u77 (
    .clk(clk),
    .areset(reset),
    .d({block77_d_hi, block68_out_always_ff}),
    .q(block77_q)
  );

  ref_block78 u78 (
    .a(block76_out),
    .b(block78_b),
    .c(block77_q[0]),
    .d(block78_d),
    .q(block78_q)
  );

  ref_block79 u79 (
    .a({block79_a_hi, block61_out_or_bitwise}),
    .b(block79_b),
    .c({block79_c_hi, block78_q}),
    .d(block79_d),
    .min(block79_min)
  );

  ref_block80 u80 (
    .clk(clk),
    .reset(reset),
    .in({block80_in_hi, block73_p1y}),
    .done(block80_done)
  );

  ref_block81 u81 (
    .a(block81_a),
    .b(block81_b),
    .c(block74_z),
    .out(block81_out)
  );

  ref_block82 u82 (
    .A({block82_A_hi, block80_done}),
    .B({block82_B_hi, block66_digging}),
    .z(block82_z)
  );

  ref_block83 u83 (
    .in({block83_in_hi, block79_min}),
    .out(block83_out)
  );

  ref_block84 u84 (
    .in({block84_in_hi, block82_z}),
    .out_and(),
    .out_or(),
    .out_xor(block84_out_xor)
  );

  ref_block85 u85 (
    .clk(clk),
    .areset(reset),
    .bump_left(block84_out_xor),
    .bump_right(block81_out),
    .ground(block85_ground),
    .dig(block83_out[0]),
    .walk_left(block85_walk_left),
    .walk_right(block85_walk_right),
    .aaah(block85_aaah),
    .digging(block85_digging)
  );

  ref_block86 u86 (
    .clk(clk),
    .j(block85_aaah),
    .k(block69_q[0]),
    .Q(block86_Q)
  );

  ref_block87 u87 (
    .in(block87_in),
    .state({block87_state_hi, block85_walk_left}),
    .next_state(block87_next_state),
    .out(block87_out)
  );

  ref_block88 u88 (
    .a(block88_a),
    .b(block87_next_state[0]),
    .c(block86_Q),
    .d(block88_d),
    .out(block88_out)
  );

  ref_block89 u89 (
    .in(block88_out),
    .state(block89_state),
    .next_state(block89_next_state),
    .out(block89_out)
  );

  ref_block90 u90 (
    .in1(block85_walk_right),
    .in2(block89_out),
    .in3(block90_in3),
    .out(block90_out)
  );

  ref_block91 u91 (
    .a(block90_out),
    .b(block89_next_state[0]),
    .c(block85_digging),
    .d(block87_out),
    .out(block91_out)
  );

  ref_block92 u92 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block91_out),
    .predict_taken(block90_out),
    .train_mispredicted(block25_out_or),
    .train_taken(block29_aaah),
    .train_history(block1_out_both[31:0]),
    .predict_history(block92_predict_history)
  );

  ref_block93 u93 (
    .clk(clk),
    .j(block92_predict_history[0]),
    .k(block72_out_alwaysblock),
    .Q(block93_Q)
  );

  ref_block94 u94 (
    .A({block94_A_hi, block93_Q}),
    .B({block94_B_hi, block24_f}),
    .z(block94_z)
  );

  ref_block95 u95 (
    .clk(clk),
    .areset(reset),
    .in(block94_z),
    .out(block95_out)
  );

  ref_block96 u96 (
    .mode(block95_out),
    .too_cold(block36_out_or),
    .too_hot(block23_out[0]),
    .fan_on(block9_out_any[0]),
    .heater(block96_heater),
    .aircon(block96_aircon),
    .fan(block96_fan)
  );

  ref_block97 u97 (
    .clk(clk),
    .reset(reset),
    .d({block97_d_hi, block96_fan}),
    .q(block97_q)
  );

  ref_block98 u98 (
    .in({block98_in_hi, block97_q}),
    .out_both(block98_out_both),
    .out_any(block98_out_any),
    .out_different(block98_out_different)
  );

  ref_block99 u99 (
    .a(block99_a),
    .b(block96_aircon),
    .c(block96_heater),
    .d(block99_d),
    .q(block99_q)
  );

  ref_block100 u100 (
    .clk(clk),
    .areset(reset),
    .in(block99_q),
    .out(block100_out)
  );

  ref_block101 u101 (
    .in({block101_in_hi, block100_out}),
    .pos(block101_pos)
  );

  ref_block102 u102 (
    .in({block102_in_hi, block98_out_any}),
    .sel(block102_sel),
    .out(block102_out)
  );

  ref_block103 u103 (
    .a(block98_out_both[7:0]),
    .b({block103_b_hi, block101_pos}),
    .s(block103_s),
    .overflow(block103_overflow)
  );

  ref_block104 u104 (
    .a({block104_a_hi, block103_overflow}),
    .b(block104_b),
    .out_or_bitwise(block104_out_or_bitwise),
    .out_or_logical(block104_out_or_logical),
    .out_not(block104_out_not)
  );

  ref_block105 u105 (
    .code({block105_code_hi, block104_out_or_logical}),
    .out(block105_out),
    .valid(block105_valid)
  );

  ref_block106 u106 (
    .clk(clk),
    .a(block104_out_or_bitwise[0]),
    .b(block106_b),
    .out_assign(block106_out_assign),
    .out_always_comb(block106_out_always_comb),
    .out_always_ff(block106_out_always_ff)
  );

  ref_block107 u107 (
    .in({block107_in_hi, block106_out_always_ff}),
    .sel({block107_sel_hi, block104_out_not}),
    .out(block107_out)
  );

  ref_block108 u108 (
    .clk(clk),
    .reset(reset),
    .d({block108_d_hi, block106_out_always_comb}),
    .q(block108_q)
  );

  ref_block109 u109 (
    .mode(block107_out[0]),
    .too_cold(block105_out[0]),
    .too_hot(block105_valid),
    .fan_on(block98_out_different[0]),
    .heater(block109_heater),
    .aircon(block109_aircon),
    .fan(block109_fan)
  );

  ref_block110 u110 (
    .a(block110_a),
    .b(block108_q),
    .c(block110_c),
    .d(block103_s),
    .min(block110_min)
  );

  ref_block111 u111 (
    .in({block111_in_hi, block109_fan}),
    .out_and(block111_out_and),
    .out_or(block111_out_or),
    .out_xor(block111_out_xor)
  );

  ref_block112 u112 (
    .a(block111_out_xor),
    .b(block110_min[0]),
    .c(block109_heater),
    .d(block111_out_and),
    .e(block109_aircon),
    .out(block112_out)
  );

  ref_block113 u113 (
    .a(block113_a),
    .b({block113_b_hi, block111_out_or}),
    .s(block113_s),
    .overflow(block113_overflow)
  );

  ref_block114 u114 (
    .in(block114_in),
    .pos(block114_pos)
  );

  ref_block115 u115 (
    .a(block106_out_assign),
    .b(block113_s[0]),
    .c(block115_c),
    .out(block115_out)
  );

  ref_block116 u116 (
    .in({block116_in_hi, block114_pos}),
    .out(block116_out)
  );

  ref_block117 u117 (
    .clk(clk),
    .x(block115_out),
    .z(block117_z)
  );

  ref_block118 u118 (
    .a(block116_out[0]),
    .b(block117_z),
    .c(block113_overflow),
    .d(block102_out[0]),
    .q(block118_q)
  );

  ref_block119 u119 (
    .clk(clk),
    .reset(reset),
    .q(block119_q)
  );

  ref_block120 u120 (
    .clk(clk),
    .areset(reset),
    .bump_left(block120_bump_left),
    .bump_right(block118_q),
    .ground(block120_ground),
    .dig(block120_dig),
    .walk_left(block120_walk_left),
    .walk_right(block120_walk_right),
    .aaah(block120_aaah),
    .digging(block120_digging)
  );

  ref_block121 u121 (
    .clk(clk),
    .areset(reset),
    .in(block120_walk_left),
    .out(block121_out)
  );

  ref_block122 u122 (
    .clk(clk),
    .areset(reset),
    .bump_left(block122_bump_left),
    .bump_right(block122_bump_right),
    .ground(block122_ground),
    .dig(block122_dig),
    .walk_left(block122_walk_left),
    .walk_right(block122_walk_right),
    .aaah(block122_aaah),
    .digging(block122_digging)
  );

  ref_block123 u123 (
    .clk(clk),
    .areset(reset),
    .in(block120_aaah),
    .out(block123_out)
  );

  ref_block124 u124 (
    .clk(clk),
    .areset(reset),
    .bump_left(block124_bump_left),
    .bump_right(block122_aaah),
    .walk_left(block124_walk_left),
    .walk_right(block124_walk_right)
  );

  ref_block125 u125 (
    .a({block125_a_hi, block122_walk_right}),
    .b({block125_b_hi, block124_walk_right}),
    .c(block125_c),
    .d(block125_d),
    .e(block125_e),
    .f({block125_f_hi, block119_q}),
    .g({block125_g_hi, block122_digging}),
    .h(block125_h),
    .i({block125_i_hi, block122_walk_left}),
    .sel(block125_sel),
    .out(block125_out)
  );

  ref_block126 u126 (
    .p1a(block124_walk_left),
    .p1b(block123_out),
    .p1c(block125_out[0]),
    .p1d(block126_p1d),
    .p1e(block14_min[0]),
    .p1f(block25_out_nor),
    .p2a(block126_p2a),
    .p2b(block1_out_both[0]),
    .p2c(block126_p2c),
    .p2d(block111_out_xor),
    .p1y(block126_p1y),
    .p2y(block126_p2y)
  );

  ref_block127 u127 (
    .a(block126_p2y),
    .b(block126_p1y),
    .c(block92_predict_history[0]),
    .d(block42_state),
    .q(block127_q)
  );

  ref_block128 u128 (
    .clk(clk),
    .j(block127_q),
    .k(block108_q[0]),
    .Q(block128_Q)
  );

  ref_block129 u129 (
    .sel(block129_sel),
    .data0({block129_data0_hi, block128_Q}),
    .data1({block129_data1_hi, block58_f}),
    .data2({block129_data2_hi, block26_out}),
    .data3({block129_data3_hi, block72_out_assign}),
    .data4({block129_data4_hi, block15_out}),
    .data5({block129_data5_hi, block36_out_xor}),
    .out(block129_out)
  );

  ref_block130 u130 (
    .in(block129_out),
    .pos(block130_pos)
  );

  ref_block131 u131 (
    .in({block131_in_hi, block130_pos}),
    .sel(block131_sel),
    .out(block131_out)
  );

  ref_block132 u132 (
    .in({block132_in_hi, block131_out}),
    .out_and(),
    .out_or(),
    .out_xor(block132_out_xor)
  );

  ref_block133 u133 (
    .a(block132_out_xor),
    .b(block133_b),
    .c(block30_f),
    .d(block28_heater),
    .q(block133_q)
  );

  ref_block134 u134 (
    .in(block134_in),
    .sel({block134_sel_hi, block133_q}),
    .out(block134_out)
  );

  ref_block135 u135 (
    .clk(clk),
    .a(block134_out[0]),
    .b(block42_state),
    .q(block135_q),
    .state(block135_state)
  );

  ref_block136 u136 (
    .clk(clk),
    .reset(reset),
    .q(block136_q)
  );

  ref_block137 u137 (
    .x3(block137_x3),
    .x2(block137_x2),
    .x1(block135_q),
    .f(block137_f)
  );

  ref_block138 u138 (
    .x({block138_x_hi, block135_state}),
    .f(block138_f)
  );

  ref_block139 u139 (
    .clk(clk),
    .reset(reset),
    .d({block139_d_hi, block137_f}),
    .q(block139_q)
  );

  ref_block140 u140 (
    .clk(clk),
    .a(block138_f),
    .b(block140_b),
    .out_assign(block140_out_assign),
    .out_always_comb(block140_out_always_comb),
    .out_always_ff(block140_out_always_ff)
  );

  ref_block141 u141 (
    .in(block141_in),
    .state({block141_state_hi, block140_out_assign}),
    .next_state(block141_next_state),
    .out(block141_out)
  );

  ref_block142 u142 (
    .in({block142_in_hi, block141_out}),
    .out(block142_out)
  );

  ref_block143 u143 (
    .in({block143_in_hi, block140_out_always_ff}),
    .out(block143_out)
  );

  ref_block144 u144 (
    .clk(clk),
    .areset(reset),
    .bump_left(block144_bump_left),
    .bump_right(block136_q[0]),
    .ground(block143_out[0]),
    .dig(block144_dig),
    .walk_left(block144_walk_left),
    .walk_right(block144_walk_right),
    .aaah(block144_aaah),
    .digging(block144_digging)
  );

  ref_block145 u145 (
    .a(block141_next_state[0]),
    .b(block145_b),
    .c(block144_walk_right),
    .d(block144_walk_left),
    .out(block145_out),
    .out_n(block145_out_n)
  );

  ref_block146 u146 (
    .clk(clk),
    .reset(reset),
    .q(block146_q)
  );

  ref_block147 u147 (
    .clk(clk),
    .load(block140_out_always_comb),
    .data({block147_data_hi, block144_digging}),
    .q(block147_q)
  );

  ref_block148 u148 (
    .code({block148_code_hi, block145_out_n}),
    .out(block148_out),
    .valid(block148_valid)
  );

  ref_block149 u149 (
    .in1(block139_q[0]),
    .in2(block145_out),
    .in3(block149_in3),
    .out(block149_out)
  );

  ref_block150 u150 (
    .in(block146_q[0]),
    .state({block150_state_hi, block148_valid}),
    .next_state(block150_next_state),
    .out(block150_out)
  );

  ref_block151 u151 (
    .in(block142_out[2:0]),
    .out(block151_out)
  );

  ref_block152 u152 (
    .in({block152_in_hi, block148_out}),
    .out(block152_out)
  );

  ref_block153 u153 (
    .in(block153_in),
    .sel({block153_sel_hi, block150_out}),
    .out(block153_out)
  );

  ref_block154 u154 (
    .A(block152_out[1:0]),
    .B({block154_B_hi, block144_aaah}),
    .z(block154_z)
  );

  ref_block155 u155 (
    .clk(clk),
    .areset(reset),
    .bump_left(block150_next_state[0]),
    .bump_right(block147_q[0]),
    .ground(block154_z),
    .walk_left(block155_walk_left),
    .walk_right(block155_walk_right),
    .aaah(block155_aaah)
  );

  ref_block156 u156 (
    .p1a(block155_walk_left),
    .p1b(block155_aaah),
    .p1c(block156_p1c),
    .p1d(block156_p1d),
    .p1e(block156_p1e),
    .p1f(block153_out[0]),
    .p2a(block155_walk_right),
    .p2b(block149_out),
    .p2c(block151_out[0]),
    .p2d(block19_out),
    .p1y(block156_p1y),
    .p2y(block156_p2y)
  );

  ref_block157 u157 (
    .clk(clk),
    .areset(reset),
    .bump_left(block156_p1y),
    .bump_right(block157_bump_right),
    .walk_left(block157_walk_left),
    .walk_right(block157_walk_right)
  );

  ref_block158 u158 (
    .in({block158_in_hi, block157_walk_left}),
    .out(block158_out)
  );

  ref_block159 u159 (
    .clk(clk),
    .j(block158_out[0]),
    .k(block159_k),
    .Q(block159_Q)
  );

  ref_block160 u160 (
    .a(block160_a),
    .b(block156_p2y),
    .out_assign(block160_out_assign),
    .out_alwaysblock(block160_out_alwaysblock)
  );

  ref_block161 u161 (
    .A({block161_A_hi, block157_walk_right}),
    .B({block161_B_hi, block159_Q}),
    .z(block161_z)
  );

  ref_block162 u162 (
    .a(block161_z),
    .b(block160_out_assign),
    .c(block160_out_alwaysblock),
    .d(block5_q),
    .out(block162_out)
  );

  ref_block163 u163 (
    .clk(clk),
    .areset(reset),
    .bump_left(block162_out),
    .bump_right(block163_bump_right),
    .ground(block163_ground),
    .walk_left(block163_walk_left),
    .walk_right(block163_walk_right),
    .aaah(block163_aaah)
  );

  ref_block164 u164 (
    .clk(clk),
    .reset(reset),
    .in({block164_in_hi, block163_walk_left}),
    .done(block164_done)
  );

  ref_block165 u165 (
    .a(block164_done),
    .b(block163_walk_right),
    .cin(block163_aaah),
    .cout(block165_cout),
    .sum(block165_sum)
  );

  ref_block166 u166 (
    .clk(clk),
    .reset(reset),
    .q(block166_q)
  );

  ref_block167 u167 (
    .clk(clk),
    .reset(reset),
    .d({block167_d_hi, block166_q}),
    .q(block167_q)
  );

  ref_block168 u168 (
    .p1a(block167_q[0]),
    .p1b(block165_sum),
    .p1c(block165_cout),
    .p1d(block64_z),
    .p1e(block2_out_or_bitwise[0]),
    .p1f(block168_p1f),
    .p2a(block99_q),
    .p2b(block118_q),
    .p2c(block156_p2y),
    .p2d(block111_out_and),
    .p1y(block168_p1y),
    .p2y(block168_p2y)
  );

  ref_block169 u169 (
    .a(block168_p1y),
    .b(block169_b),
    .out_and(block169_out_and),
    .out_or(block169_out_or),
    .out_xor(block169_out_xor),
    .out_nand(block169_out_nand),
    .out_nor(block169_out_nor),
    .out_xnor(block169_out_xnor),
    .out_anotb(block169_out_anotb)
  );

  ref_block170 u170 (
    .x(block169_out_nand),
    .y(block169_out_or),
    .z(block170_z)
  );

  ref_block171 u171 (
    .clk(clk),
    .x(block168_p2y),
    .z(block171_z)
  );

  ref_block172 u172 (
    .clk(clk),
    .reset(reset),
    .d({block172_d_hi, block169_out_anotb}),
    .q(block172_q)
  );

  ref_block173 u173 (
    .a(block173_a),
    .b(block173_b),
    .cin(block169_out_xnor),
    .cout(block173_cout),
    .sum(block173_sum)
  );

  ref_block174 u174 (
    .clk(clk),
    .j(block169_out_and),
    .k(block174_k),
    .Q(block174_Q)
  );

  ref_block175 u175 (
    .clk(clk),
    .reset(reset),
    .d({block175_d_hi, block171_z}),
    .q(block175_q)
  );

  ref_block176 u176 (
    .in({block176_in_hi, block173_sum}),
    .out_both(block176_out_both),
    .out_any(block176_out_any),
    .out_different(block176_out_different)
  );

  ref_block177 u177 (
    .mode(block173_cout),
    .too_cold(block169_out_nor),
    .too_hot(block176_out_different[0]),
    .fan_on(block177_fan_on),
    .heater(block177_heater),
    .aircon(block177_aircon),
    .fan(block177_fan)
  );

  ref_block178 u178 (
    .in({block178_in_hi, block169_out_xor}),
    .out(block178_out)
  );

  ref_block179 u179 (
    .p1a(block170_z),
    .p1b(block172_q[0]),
    .p1c(block175_q[0]),
    .p1d(block179_p1d),
    .p1e(block179_p1e),
    .p1f(block177_aircon),
    .p2a(block176_out_any[0]),
    .p2b(block179_p2b),
    .p2c(block179_p2c),
    .p2d(block179_p2d),
    .p1y(block179_p1y),
    .p2y(block179_p2y)
  );

  ref_block180 u180 (
    .in({block180_in_hi, block179_p1y}),
    .out(block180_out)
  );

  ref_block181 u181 (
    .clk(clk),
    .x(block177_heater),
    .z(block181_z)
  );

  ref_block182 u182 (
    .a({block182_a_hi, block179_p2y}),
    .q(block182_q)
  );

  ref_block183 u183 (
    .a(block177_fan),
    .b(block178_out[0]),
    .c(block174_Q),
    .d(block180_out[0]),
    .out(block183_out)
  );

  ref_block184 u184 (
    .clk(clk),
    .areset(reset),
    .d({block184_d_hi, block181_z}),
    .q(block184_q)
  );

  ref_block185 u185 (
    .a(block183_out),
    .b(block176_out_both[0]),
    .c(block184_q[0]),
    .d(block182_q[0]),
    .q(block185_q)
  );

  ref_block186 u186 (
    .a(block185_q),
    .b(block91_out),
    .c(block183_out),
    .d(block5_q),
    .q(block186_q)
  );

  ref_block187 u187 (
    .clk(clk),
    .load(block187_load),
    .data({block187_data_hi, block186_q}),
    .q(block187_q)
  );

  ref_block188 u188 (
    .in(block187_q[3:0]),
    .out_and(block188_out_and),
    .out_or(block188_out_or),
    .out_xor(block188_out_xor)
  );

  ref_block189 u189 (
    .clk(clk),
    .areset(reset),
    .bump_left(block188_out_and),
    .bump_right(block188_out_xor),
    .walk_left(block189_walk_left),
    .walk_right(block189_walk_right)
  );

  ref_block190 u190 (
    .clk(clk),
    .a(block190_a),
    .b(block189_walk_right),
    .out_assign(block190_out_assign),
    .out_always_comb(block190_out_always_comb),
    .out_always_ff(block190_out_always_ff)
  );

  ref_block191 u191 (
    .in({block191_in_hi, block190_out_assign}),
    .out_both(block191_out_both),
    .out_any(block191_out_any),
    .out_different(block191_out_different)
  );

  ref_block192 u192 (
    .clk(clk),
    .reset(reset),
    .in(block188_out_or),
    .out(block192_out)
  );

  ref_block193 u193 (
    .clk(clk),
    .areset(reset),
    .bump_left(block193_bump_left),
    .bump_right(block193_bump_right),
    .ground(block190_out_always_ff),
    .dig(block193_dig),
    .walk_left(block193_walk_left),
    .walk_right(block193_walk_right),
    .aaah(block193_aaah),
    .digging(block193_digging)
  );

  ref_block194 u194 (
    .clk(clk),
    .a(block194_a),
    .b(block194_b),
    .q(block194_q),
    .state(block194_state)
  );

  ref_block195 u195 (
    .a(block193_walk_left),
    .b(block195_b),
    .c(block194_state),
    .d(block193_aaah),
    .out(block195_out),
    .out_n(block195_out_n)
  );

  ref_block196 u196 (
    .clk(clk),
    .j(block196_j),
    .k(block194_q),
    .Q(block196_Q)
  );

  ref_block197 u197 (
    .a(block193_digging),
    .b(block189_walk_left),
    .cin(block195_out_n),
    .cout(block197_cout),
    .sum(block197_sum)
  );

  ref_block198 u198 (
    .x(block195_out),
    .y(block191_out_different[0]),
    .z(block198_z)
  );

  ref_block199 u199 (
    .clk(clk),
    .areset(reset),
    .bump_left(block197_sum),
    .bump_right(block190_out_always_comb),
    .walk_left(block199_walk_left),
    .walk_right(block199_walk_right)
  );

  ref_block200 u200 (
    .clk(clk),
    .a(block200_a),
    .b(block193_walk_right),
    .out_assign(block200_out_assign),
    .out_always_comb(block200_out_always_comb),
    .out_always_ff(block200_out_always_ff)
  );

  ref_block201 u201 (
    .a(block198_z),
    .b(block200_out_always_ff),
    .c(block199_walk_left),
    .d(block196_Q),
    .q(block201_q)
  );

  ref_block202 u202 (
    .a({block202_a_hi, block199_walk_right}),
    .b(block202_b),
    .s(block202_s),
    .overflow(block202_overflow)
  );

  ref_block203 u203 (
    .a(block203_a),
    .b(block201_q),
    .c(block200_out_always_comb),
    .d(block202_s[0]),
    .out(block203_out),
    .out_n(block203_out_n)
  );

  ref_block204 u204 (
    .clk(clk),
    .j(block197_cout),
    .k(block204_k),
    .Q(block204_Q)
  );

  ref_block205 u205 (
    .clk(clk),
    .areset(reset),
    .bump_left(block191_out_both[0]),
    .bump_right(block200_out_assign),
    .walk_left(block205_walk_left),
    .walk_right(block205_walk_right)
  );

  ref_block206 u206 (
    .clk(clk),
    .load(block205_walk_right),
    .data({block206_data_hi, block204_Q}),
    .q(block206_q)
  );

  ref_block207 u207 (
    .x(block206_q[3:0]),
    .f(block207_f)
  );

  ref_block208 u208 (
    .p1a(block192_out),
    .p1b(block207_f),
    .p1c(block205_walk_left),
    .p1d(block203_out_n),
    .p1e(block203_out),
    .p1f(block208_p1f),
    .p2a(block202_overflow),
    .p2b(block156_p2y),
    .p2c(block199_walk_left),
    .p2d(block164_done),
    .p1y(block208_p1y),
    .p2y(block208_p2y)
  );

  ref_block209 u209 (
    .a(block209_a),
    .b({block209_b_hi, block208_p2y}),
    .c({block209_c_hi, block208_p1y}),
    .d({block209_d_hi, block205_walk_right}),
    .e({block209_e_hi, block78_q}),
    .f({block209_f_hi, block144_walk_left}),
    .g(block9_out_different[15:0]),
    .h(block209_h),
    .i(block209_i),
    .sel({block209_sel_hi, block85_walk_left}),
    .out(block209_out)
  );

  ref_block210 u210 (
    .x(block209_out[3:0]),
    .f(block210_f)
  );

  ref_block211 u211 (
    .in({block211_in_hi, block210_f}),
    .out(block211_out)
  );

  ref_block212 u212 (
    .in(block211_out[7:0]),
    .out(block212_out)
  );

  ref_block213 u213 (
    .a({block213_a_hi, block212_out}),
    .b(block213_b),
    .c(block180_out[15:0]),
    .d({block213_d_hi, block135_state}),
    .e({block213_e_hi, block207_f}),
    .f(block213_f),
    .g(block49_out_any[15:0]),
    .h({block213_h_hi, block64_z}),
    .i({block213_i_hi, block120_walk_right}),
    .sel({block213_sel_hi, block198_z}),
    .out(block213_out)
  );

  ref_block214 u214 (
    .in(block213_out[3:0]),
    .out_and(block214_out_and),
    .out_or(block214_out_or),
    .out_xor(block214_out_xor)
  );

  ref_block215 u215 (
    .clk(clk),
    .reset(reset),
    .in(block214_out_or),
    .out(block215_out)
  );

  ref_block216 u216 (
    .clk(clk),
    .load(block215_out),
    .data({block216_data_hi, block214_out_and}),
    .q(block216_q)
  );

  ref_block217 u217 (
    .clk(clk),
    .areset(reset),
    .bump_left(block217_bump_left),
    .bump_right(block217_bump_right),
    .ground(block214_out_xor),
    .dig(block216_q[0]),
    .walk_left(block217_walk_left),
    .walk_right(block217_walk_right),
    .aaah(block217_aaah),
    .digging(block217_digging)
  );

  ref_block218 u218 (
    .clk(clk),
    .a(block217_walk_left),
    .b(block217_aaah),
    .out_assign(block218_out_assign),
    .out_always_comb(block218_out_always_comb),
    .out_always_ff(block218_out_always_ff)
  );

  ref_block219 u219 (
    .clk(clk),
    .areset(reset),
    .bump_left(block219_bump_left),
    .bump_right(block219_bump_right),
    .ground(block219_ground),
    .dig(block219_dig),
    .walk_left(block219_walk_left),
    .walk_right(block219_walk_right),
    .aaah(block219_aaah),
    .digging(block219_digging)
  );

  ref_block220 u220 (
    .in({block220_in_hi, block218_out_assign}),
    .out(block220_out)
  );

  ref_block221 u221 (
    .in({block221_in_hi, block217_walk_right}),
    .out(block221_out)
  );

  ref_block222 u222 (
    .a(block222_a),
    .b(block219_walk_left),
    .c(block222_c),
    .d(block219_walk_right),
    .out(block222_out)
  );

  ref_block223 u223 (
    .in({block223_in_hi, block222_out}),
    .out(block223_out)
  );

  ref_block224 u224 (
    .code(block220_out[7:0]),
    .out(block224_out),
    .valid(block224_valid)
  );

  ref_block225 u225 (
    .a(block224_valid),
    .b(block221_out[0]),
    .c(block218_out_always_comb),
    .d(block225_d),
    .q(block225_q)
  );

  ref_block226 u226 (
    .a(block226_a),
    .b(block226_b),
    .c(block225_q),
    .d(block219_aaah),
    .e(block219_digging),
    .out(block226_out)
  );

  ref_block227 u227 (
    .A(block223_out[1:0]),
    .B(block227_B),
    .z(block227_z)
  );

  ref_block228 u228 (
    .a(block226_out[0]),
    .b(block224_out[0]),
    .out_assign(block228_out_assign),
    .out_alwaysblock(block228_out_alwaysblock)
  );

  ref_block229 u229 (
    .a(block228_out_alwaysblock),
    .b(block228_out_assign),
    .c(block227_z),
    .d(block60_out_xor),
    .q(block229_q)
  );

  ref_block230 u230 (
    .a(block229_q),
    .b(block179_p2y),
    .out_and(block230_out_and),
    .out_or(block230_out_or),
    .out_xor(block230_out_xor),
    .out_nand(block230_out_nand),
    .out_nor(block230_out_nor),
    .out_xnor(block230_out_xnor),
    .out_anotb(block230_out_anotb)
  );

  ref_block231 u231 (
    .clk(clk),
    .reset(reset),
    .in(block230_out_and),
    .out(block231_out)
  );

  ref_block232 u232 (
    .a({block232_a_hi, block230_out_anotb}),
    .b({block232_b_hi, block231_out}),
    .c({block232_c_hi, block230_out_nor}),
    .d({block232_d_hi, block230_out_xnor}),
    .e(block232_e),
    .f({block232_f_hi, block230_out_nand}),
    .g({block232_g_hi, block230_out_or}),
    .h(block232_h),
    .i(block232_i),
    .sel({block232_sel_hi, block230_out_xor}),
    .out(block232_out)
  );

  ref_block233 u233 (
    .mode(block232_out[0]),
    .too_cold(block41_out[0]),
    .too_hot(block52_f),
    .fan_on(block233_fan_on),
    .heater(block233_heater),
    .aircon(block233_aircon),
    .fan(block233_fan)
  );

  ref_block234 u234 (
    .a({block234_a_hi, block233_aircon}),
    .b({block234_b_hi, block233_fan}),
    .out_or_bitwise(block234_out_or_bitwise),
    .out_or_logical(block234_out_or_logical),
    .out_not(block234_out_not)
  );

  ref_block235 u235 (
    .clk(clk),
    .reset(reset),
    .q(block235_q)
  );

  ref_block236 u236 (
    .in(block235_q),
    .out_and(block236_out_and),
    .out_or(block236_out_or),
    .out_xor(block236_out_xor)
  );

  ref_block237 u237 (
    .code({block237_code_hi, block234_out_or_bitwise}),
    .out(block237_out),
    .valid(block237_valid)
  );

  ref_block238 u238 (
    .x3(block238_x3),
    .x2(block237_out[0]),
    .x1(block236_out_or),
    .f(block238_f)
  );

  ref_block239 u239 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block234_out_not[0]),
    .predict_taken(block239_predict_taken),
    .train_mispredicted(block237_valid),
    .train_taken(block236_out_xor),
    .train_history(block239_train_history),
    .predict_history(block239_predict_history)
  );

  ref_block240 u240 (
    .clk(clk),
    .a(block236_out_and),
    .b(block234_out_or_logical),
    .q(block240_q),
    .state(block240_state)
  );

  ref_block241 u241 (
    .in(block239_predict_history),
    .out(block241_out)
  );

  ref_block242 u242 (
    .clk(clk),
    .areset(reset),
    .bump_left(block233_heater),
    .bump_right(block240_state),
    .walk_left(block242_walk_left),
    .walk_right(block242_walk_right)
  );

  ref_block243 u243 (
    .clk(clk),
    .reset(reset),
    .in({block243_in_hi, block238_f}),
    .done(block243_done)
  );

  ref_block244 u244 (
    .a(block241_out[15:0]),
    .b({block244_b_hi, block240_q}),
    .c({block244_c_hi, block242_walk_left}),
    .d({block244_d_hi, block243_done}),
    .e(block244_e),
    .f({block244_f_hi, block242_walk_right}),
    .g({block244_g_hi, block20_out}),
    .h({block244_h_hi, block228_out_alwaysblock}),
    .i({block244_i_hi, block58_f}),
    .sel({block244_sel_hi, block154_z}),
    .out(block244_out)
  );

  ref_block245 u245 (
    .a(block244_out[7:0]),
    .b({block245_b_hi, block59_digging}),
    .s(block245_s),
    .overflow(block245_overflow)
  );

  ref_block246 u246 (
    .in({block246_in_hi, block245_overflow}),
    .out(block246_out)
  );

  ref_block247 u247 (
    .x(block247_x),
    .y(block245_s[0]),
    .z(block247_z)
  );

  ref_block248 u248 (
    .a(block246_out[2:0]),
    .q(block248_q)
  );

  ref_block249 u249 (
    .clk(clk),
    .load(block249_load),
    .data({block249_data_hi, block248_q}),
    .q(block249_q)
  );

  ref_block250 u250 (
    .clk(clk),
    .x(block249_q[0]),
    .z(block250_z)
  );

  ref_block251 u251 (
    .clk(clk),
    .reset(reset),
    .in(block251_in),
    .out(block251_out)
  );

  ref_block252 u252 (
    .clk(clk),
    .areset(reset),
    .d({block252_d_hi, block247_z}),
    .q(block252_q)
  );

  ref_block253 u253 (
    .a(block251_out),
    .b(block253_b),
    .c(block252_q[0]),
    .out(block253_out)
  );

  ref_block254 u254 (
    .in({block254_in_hi, block253_out}),
    .pos(block254_pos)
  );

  ref_block255 u255 (
    .in1(block254_pos[0]),
    .in2(block205_walk_right),
    .in3(block199_walk_left),
    .out(block255_out)
  );

  ref_block256 u256 (
    .x(block255_out),
    .y(block242_walk_left),
    .z(block256_z)
  );

  ref_block257 u257 (
    .a({block257_a_hi, block256_z}),
    .q(block257_q)
  );

  ref_block258 u258 (
    .clk(clk),
    .a(block257_q[0]),
    .b(block222_out),
    .out_assign(block258_out_assign),
    .out_always_comb(block258_out_always_comb),
    .out_always_ff(block258_out_always_ff)
  );

  ref_block259 u259 (
    .clk(clk),
    .reset(reset),
    .d({block259_d_hi, block258_out_always_ff}),
    .q(block259_q)
  );

  ref_block260 u260 (
    .clk(clk),
    .areset(reset),
    .bump_left(block258_out_assign),
    .bump_right(block260_bump_right),
    .ground(block260_ground),
    .walk_left(block260_walk_left),
    .walk_right(block260_walk_right),
    .aaah(block260_aaah)
  );

  ref_block261 u261 (
    .a(block260_walk_right),
    .b(block259_q[0]),
    .out_and(block261_out_and),
    .out_or(block261_out_or),
    .out_xor(block261_out_xor),
    .out_nand(block261_out_nand),
    .out_nor(block261_out_nor),
    .out_xnor(block261_out_xnor),
    .out_anotb(block261_out_anotb)
  );

  ref_block262 u262 (
    .a(block258_out_always_comb),
    .b(block261_out_xor),
    .c(block261_out_anotb),
    .d(block261_out_or),
    .q(block262_q)
  );

  ref_block263 u263 (
    .in({block263_in_hi, block261_out_and}),
    .pos(block263_pos)
  );

  ref_block264 u264 (
    .clk(clk),
    .reset(reset),
    .d({block264_d_hi, block261_out_nand}),
    .q(block264_q)
  );

  ref_block265 u265 (
    .clk(clk),
    .a(block264_q[0]),
    .b(block260_walk_left),
    .q(block265_q),
    .state(block265_state)
  );

  ref_block266 u266 (
    .in({block266_in_hi, block260_aaah}),
    .out(block266_out)
  );

  ref_block267 u267 (
    .clk(clk),
    .areset(reset),
    .in(block262_q),
    .out(block267_out)
  );

  ref_block268 u268 (
    .a(block265_q),
    .b(block267_out),
    .c(block268_c),
    .d(block261_out_nor),
    .out(block268_out),
    .out_n(block268_out_n)
  );

  ref_block269 u269 (
    .a({block269_a_hi, block261_out_xnor}),
    .b({block269_b_hi, block268_out}),
    .out_or_bitwise(block269_out_or_bitwise),
    .out_or_logical(block269_out_or_logical),
    .out_not(block269_out_not)
  );

  ref_block270 u270 (
    .clk(clk),
    .areset(reset),
    .bump_left(block269_out_or_bitwise[0]),
    .bump_right(block270_bump_right),
    .walk_left(block270_walk_left),
    .walk_right(block270_walk_right)
  );

  ref_block271 u271 (
    .sel(block269_out_not[2:0]),
    .data0({block271_data0_hi, block263_pos}),
    .data1({block271_data1_hi, block269_out_or_logical}),
    .data2({block271_data2_hi, block270_walk_right}),
    .data3(block266_out[3:0]),
    .data4(block271_data4),
    .data5(block271_data5),
    .out(block271_out)
  );

  ref_block272 u272 (
    .a(block268_out_n),
    .b(block272_b),
    .c(block265_state),
    .d(block270_walk_left),
    .q(block272_q)
  );

  ref_block273 u273 (
    .a(block272_q),
    .b(block271_out[0]),
    .c(block260_walk_left),
    .d(block85_walk_right),
    .out(block273_out)
  );

  ref_block274 u274 (
    .a(block273_out),
    .b(block36_out_and),
    .c(block177_heater),
    .d(block104_out_or_logical),
    .out(block274_out)
  );

  ref_block275 u275 (
    .clk(clk),
    .areset(reset),
    .bump_left(block274_out),
    .bump_right(block57_out_or_logical),
    .ground(block130_pos[0]),
    .dig(block275_dig),
    .walk_left(block275_walk_left),
    .walk_right(block275_walk_right),
    .aaah(block275_aaah),
    .digging(block275_digging)
  );

  ref_block276 u276 (
    .code({block276_code_hi, block275_walk_right}),
    .out(block276_out),
    .valid(block276_valid)
  );

  ref_block277 u277 (
    .clk(clk),
    .load(block275_digging),
    .data(block277_data),
    .q(block277_q)
  );

  ref_block278 u278 (
    .in(block277_q[99:0]),
    .out(block278_out)
  );

  ref_block279 u279 (
    .clk(clk),
    .areset(reset),
    .d({block279_d_hi, block276_out}),
    .q(block279_q)
  );

  ref_block280 u280 (
    .a(block275_walk_left),
    .b(block276_valid),
    .c(block280_c),
    .d(block280_d),
    .out(block280_out)
  );

  ref_block281 u281 (
    .clk(clk),
    .reset(reset),
    .d({block281_d_hi, block280_out}),
    .q(block281_q)
  );

  ref_block282 u282 (
    .clk(clk),
    .x(block275_aaah),
    .z(block282_z)
  );

  ref_block283 u283 (
    .in(block278_out[7:0]),
    .out(block283_out)
  );

  ref_block284 u284 (
    .clk(clk),
    .load(block284_load),
    .data({block284_data_hi, block279_q}),
    .q(block284_q)
  );

  ref_block285 u285 (
    .clk(clk),
    .load(block285_load),
    .data({block285_data_hi, block283_out}),
    .q(block285_q)
  );

  ref_block286 u286 (
    .a(block282_z),
    .b(block286_b),
    .c(block281_q[0]),
    .d(block285_q[0]),
    .out(block286_out)
  );

  ref_block287 u287 (
    .in(block284_q[254:0]),
    .out(block287_out)
  );

  ref_block288 u288 (
    .in({block288_in_hi, block287_out}),
    .out(block288_out)
  );

  ref_block289 u289 (
    .clk(clk),
    .reset(reset),
    .q(block289_q)
  );

  ref_block290 u290 (
    .in({block290_in_hi, block289_q}),
    .out(block290_out)
  );

  ref_block291 u291 (
    .in(block290_out[7:0]),
    .out(block291_out)
  );

  ref_block292 u292 (
    .x3(block292_x3),
    .x2(block286_out),
    .x1(block288_out[0]),
    .f(block292_f)
  );

  ref_block293 u293 (
    .a(block292_f),
    .b(block291_out[0]),
    .cin(block150_next_state[0]),
    .cout(block293_cout),
    .sum(block293_sum)
  );

  ref_block294 u294 (
    .clk(clk),
    .reset(reset),
    .in({block294_in_hi, block293_cout}),
    .done(block294_done)
  );

  ref_block295 u295 (
    .a(block293_sum),
    .b(block294_done),
    .c(block295_c),
    .d(block217_walk_right),
    .out(block295_out),
    .out_n(block295_out_n)
  );

  ref_block296 u296 (
    .clk(clk),
    .areset(reset),
    .bump_left(block295_out_n),
    .bump_right(block295_out),
    .ground(block242_walk_left),
    .walk_left(block296_walk_left),
    .walk_right(block296_walk_right),
    .aaah(block296_aaah)
  );

  ref_block297 u297 (
    .in({block297_in_hi, block296_aaah}),
    .out_and(block297_out_and),
    .out_or(block297_out_or),
    .out_xor(block297_out_xor)
  );

  ref_block298 u298 (
    .clk(clk),
    .reset(reset),
    .in({block298_in_hi, block297_out_and}),
    .done(block298_done)
  );

  ref_block299 u299 (
    .a(block299_a),
    .b(block297_out_xor),
    .out_and(block299_out_and),
    .out_or(block299_out_or),
    .out_xor(block299_out_xor),
    .out_nand(block299_out_nand),
    .out_nor(block299_out_nor),
    .out_xnor(block299_out_xnor),
    .out_anotb(block299_out_anotb)
  );

  ref_block300 u300 (
    .in({block300_in_hi, block298_done}),
    .out(block300_out)
  );

  ref_block301 u301 (
    .clk(clk),
    .load(block296_walk_left),
    .data({block301_data_hi, block300_out}),
    .q(block301_q)
  );

  ref_block302 u302 (
    .a(block299_out_or),
    .b(block297_out_or),
    .cin(block302_cin),
    .cout(block302_cout),
    .sum(block302_sum)
  );

  ref_block303 u303 (
    .a(block299_out_anotb),
    .b(block301_q[0]),
    .out_and(block303_out_and),
    .out_or(block303_out_or),
    .out_xor(block303_out_xor),
    .out_nand(block303_out_nand),
    .out_nor(block303_out_nor),
    .out_xnor(block303_out_xnor),
    .out_anotb(block303_out_anotb)
  );

  ref_block304 u304 (
    .in1(block296_walk_right),
    .in2(block302_cout),
    .in3(block299_out_xor),
    .out(block304_out)
  );

  ref_block305 u305 (
    .clk(clk),
    .areset(reset),
    .in(block303_out_and),
    .out(block305_out)
  );

  ref_block306 u306 (
    .a(block306_a),
    .b({block306_b_hi, block303_out_xor}),
    .s(block306_s),
    .overflow(block306_overflow)
  );

  ref_block307 u307 (
    .clk(clk),
    .x(block299_out_nor),
    .z(block307_z)
  );

  ref_block308 u308 (
    .in({block308_in_hi, block306_overflow}),
    .out(block308_out)
  );

  ref_block309 u309 (
    .a(block303_out_anotb),
    .b(block309_b),
    .c(block304_out),
    .d(block307_z),
    .e(block299_out_xnor),
    .out(block309_out)
  );

  ref_block310 u310 (
    .clk(clk),
    .areset(reset),
    .in(block303_out_or),
    .out(block310_out)
  );

  ref_block311 u311 (
    .mode(block303_out_xnor),
    .too_cold(block308_out[0]),
    .too_hot(block311_too_hot),
    .fan_on(block303_out_nand),
    .heater(block311_heater),
    .aircon(block311_aircon),
    .fan(block311_fan)
  );

  ref_block312 u312 (
    .sel({block312_sel_hi, block311_fan}),
    .data0(block312_data0),
    .data1({block312_data1_hi, block311_aircon}),
    .data2({block312_data2_hi, block299_out_and}),
    .data3(block312_data3),
    .data4(block309_out[3:0]),
    .data5({block312_data5_hi, block310_out}),
    .out(block312_out)
  );

  ref_block313 u313 (
    .clk(clk),
    .areset(reset),
    .in(block312_out[0]),
    .out(block313_out)
  );

  ref_block314 u314 (
    .clk(clk),
    .x(block306_s[0]),
    .z(block314_z)
  );

  ref_block315 u315 (
    .clk(clk),
    .reset(reset),
    .q(block315_q)
  );

  ref_block316 u316 (
    .in({block316_in_hi, block314_z}),
    .out(block316_out)
  );

  ref_block317 u317 (
    .a(block315_q[0]),
    .b(block299_out_nand),
    .c(block317_c),
    .d(block313_out),
    .q(block317_q)
  );

  ref_block318 u318 (
    .a(block311_heater),
    .b(block305_out),
    .c(block318_c),
    .d(block316_out[0]),
    .e(block303_out_nor),
    .out(block318_out)
  );

  ref_block319 u319 (
    .clk(clk),
    .load(block302_sum),
    .data({block319_data_hi, block317_q}),
    .q(block319_q)
  );

  ref_block320 u320 (
    .a(block320_a),
    .b(block318_out[0]),
    .c(block319_q[0]),
    .d(block226_out[0]),
    .q(block320_q)
  );

  ref_block321 u321 (
    .clk(clk),
    .reset(reset),
    .in({block321_in_hi, block320_q}),
    .done(block321_done)
  );

  ref_block322 u322 (
    .in({block322_in_hi, block321_done}),
    .pos(block322_pos)
  );

  ref_block323 u323 (
    .a(block323_a),
    .b(block322_pos[0]),
    .out_assign(block323_out_assign),
    .out_alwaysblock(block323_out_alwaysblock)
  );

  ref_block324 u324 (
    .clk(clk),
    .load(block324_load),
    .data({block324_data_hi, block323_out_assign}),
    .q(block324_q)
  );

  ref_block325 u325 (
    .a(block324_q[0]),
    .b(block323_out_alwaysblock),
    .c(block325_c),
    .d(block206_q[0]),
    .out(block325_out)
  );

  ref_block326 u326 (
    .clk(clk),
    .load(block325_out),
    .data({block326_data_hi, block288_out}),
    .q(block326_q)
  );

  ref_block327 u327 (
    .sel(block326_q[2:0]),
    .data0(block327_data0),
    .data1({block327_data1_hi, block303_out_and}),
    .data2({block327_data2_hi, block29_aaah}),
    .data3({block327_data3_hi, block126_p1y}),
    .data4(block113_s[3:0]),
    .data5({block327_data5_hi, block66_walk_right}),
    .out(block327_out)
  );

  ref_block328 u328 (
    .x(block327_out[0]),
    .y(block258_out_assign),
    .z(block328_z)
  );

  ref_block329 u329 (
    .a(block328_z),
    .b(block190_out_always_comb),
    .c(block258_out_always_ff),
    .out(block329_out)
  );

  ref_block330 u330 (
    .p1a(block330_p1a),
    .p1b(block329_out),
    .p1c(block87_out),
    .p1d(block109_fan),
    .p1e(block195_out_n),
    .p1f(block217_digging),
    .p2a(block25_out_or),
    .p2b(block19_next_state[0]),
    .p2c(block290_out[0]),
    .p2d(block330_p2d),
    .p1y(block330_p1y),
    .p2y(block330_p2y)
  );

  ref_block331 u331 (
    .clk(clk),
    .reset(reset),
    .d({block331_d_hi, block330_p1y}),
    .q(block331_q)
  );

  ref_block332 u332 (
    .a({block332_a_hi, block330_p2y}),
    .q(block332_q)
  );

  ref_block333 u333 (
    .in({block333_in_hi, block331_q}),
    .sel(block332_q[7:0]),
    .out(block333_out)
  );

  ref_block334 u334 (
    .clk(clk),
    .areset(reset),
    .bump_left(block333_out[0]),
    .bump_right(block218_out_assign),
    .ground(block2_out_or_logical),
    .walk_left(block334_walk_left),
    .walk_right(block334_walk_right),
    .aaah(block334_aaah)
  );

  ref_block335 u335 (
    .clk(clk),
    .reset(reset),
    .in(block334_walk_left),
    .out(block335_out)
  );

  ref_block336 u336 (
    .clk(clk),
    .reset(reset),
    .in({block336_in_hi, block334_aaah}),
    .done(block336_done)
  );

  ref_block337 u337 (
    .in({block337_in_hi, block336_done}),
    .out_and(block337_out_and),
    .out_or(block337_out_or),
    .out_xor(block337_out_xor)
  );

  ref_block338 u338 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block338_predict_valid),
    .predict_taken(block338_predict_taken),
    .train_mispredicted(block338_train_mispredicted),
    .train_taken(block337_out_or),
    .train_history(block338_train_history),
    .predict_history(block338_predict_history)
  );

  ref_block339 u339 (
    .clk(clk),
    .load(block339_load),
    .data({block339_data_hi, block337_out_and}),
    .q(block339_q)
  );

  ref_block340 u340 (
    .in({block340_in_hi, block334_walk_right}),
    .out(block340_out)
  );

  ref_block341 u341 (
    .sel({block341_sel_hi, block335_out}),
    .data0(block340_out[3:0]),
    .data1(block341_data1),
    .data2(block338_predict_history[3:0]),
    .data3(block341_data3),
    .data4({block341_data4_hi, block337_out_xor}),
    .data5(block339_q[3:0]),
    .out(block341_out)
  );

  ref_block342 u342 (
    .a({block342_a_hi, block341_out}),
    .b({block342_b_hi, block293_cout}),
    .c(block342_c),
    .d({block342_d_hi, block118_q}),
    .min(block342_min)
  );

  ref_block343 u343 (
    .x3(block343_x3),
    .x2(block342_min[0]),
    .x1(block280_out),
    .f(block343_f)
  );

  ref_block344 u344 (
    .clk(clk),
    .areset(reset),
    .bump_left(block344_bump_left),
    .bump_right(block344_bump_right),
    .ground(block344_ground),
    .dig(block343_f),
    .walk_left(block344_walk_left),
    .walk_right(block344_walk_right),
    .aaah(block344_aaah),
    .digging(block344_digging)
  );

  ref_block345 u345 (
    .clk(clk),
    .areset(reset),
    .d({block345_d_hi, block344_walk_left}),
    .q(block345_q)
  );

  ref_block346 u346 (
    .a(block345_q),
    .b({block346_b_hi, block344_aaah}),
    .s(block346_s),
    .overflow(block346_overflow)
  );

  ref_block347 u347 (
    .clk(clk),
    .reset(reset),
    .d({block347_d_hi, block344_digging}),
    .q(block347_q)
  );

  ref_block348 u348 (
    .in({block348_in_hi, block346_s}),
    .sel({block348_sel_hi, block346_overflow}),
    .out(block348_out)
  );

  ref_block349 u349 (
    .in(block347_q),
    .out(block349_out)
  );

  ref_block350 u350 (
    .a(block344_walk_right),
    .b(block348_out[0]),
    .c(block350_c),
    .d(block349_out[0]),
    .q(block350_q)
  );

  ref_block351 u351 (
    .code({block351_code_hi, block350_q}),
    .out(block351_out),
    .valid(block351_valid)
  );

  ref_block352 u352 (
    .clk(clk),
    .reset(reset),
    .in(block352_in),
    .out(block352_out)
  );

  ref_block353 u353 (
    .sel({block353_sel_hi, block352_out}),
    .data0({block353_data0_hi, block351_valid}),
    .data1({block353_data1_hi, block207_f}),
    .data2(block319_q[3:0]),
    .data3(block119_q),
    .data4(block176_out_different[3:0]),
    .data5(block353_data5),
    .out(block353_out)
  );

  ref_block354 u354 (
    .in(block353_out[2:0]),
    .out(block354_out)
  );

  ref_block355 u355 (
    .in({block355_in_hi, block354_out}),
    .out(block355_out)
  );

  ref_block356 u356 (
    .a(block355_out[0]),
    .b(block356_b),
    .c(block233_aircon),
    .d(block356_d),
    .e(block213_out[0]),
    .out(block356_out)
  );

  ref_block357 u357 (
    .a(block356_out[0]),
    .b(block357_b),
    .c(block219_walk_left),
    .d(block357_d),
    .out(block357_out)
  );

  ref_block358 u358 (
    .in({block358_in_hi, block357_out}),
    .out_both(block358_out_both),
    .out_any(block358_out_any),
    .out_different(block358_out_different)
  );

  ref_block359 u359 (
    .clk(clk),
    .reset(reset),
    .in(block358_out_different[7:0]),
    .done(block359_done)
  );

  ref_block360 u360 (
    .in1(block359_done),
    .in2(block358_out_both[0]),
    .in3(block360_in3),
    .out(block360_out)
  );

  ref_block361 u361 (
    .code({block361_code_hi, block360_out}),
    .out(block361_out),
    .valid(block361_valid)
  );

  ref_block362 u362 (
    .a(block358_out_any[0]),
    .b(block361_out[0]),
    .cin(block361_valid),
    .cout(block362_cout),
    .sum(block362_sum)
  );

  ref_block363 u363 (
    .in({block363_in_hi, block362_sum}),
    .pos(block363_pos)
  );

  ref_block364 u364 (
    .in(block364_in),
    .state(block363_pos),
    .next_state(block364_next_state),
    .out(block364_out)
  );

  ref_block365 u365 (
    .clk(clk),
    .areset(reset),
    .bump_left(block364_next_state[0]),
    .bump_right(block365_bump_right),
    .walk_left(block365_walk_left),
    .walk_right(block365_walk_right)
  );

  ref_block366 u366 (
    .a({block366_a_hi, block364_out}),
    .q(block366_q)
  );

  ref_block367 u367 (
    .sel({block367_sel_hi, block365_walk_left}),
    .data0(block366_q[3:0]),
    .data1({block367_data1_hi, block362_cout}),
    .data2({block367_data2_hi, block365_walk_right}),
    .data3(block23_out[3:0]),
    .data4(block104_out_not[3:0]),
    .data5({block367_data5_hi, block188_out_xor}),
    .out(block367_out)
  );

  ref_block368 u368 (
    .a({block368_a_hi, block367_out}),
    .b(block368_b),
    .c(block244_out[7:0]),
    .d(block368_d),
    .min(block368_min)
  );

  ref_block369 u369 (
    .clk(clk),
    .a(block368_min[0]),
    .b(block3_walk_left),
    .q(block369_q),
    .state(block369_state)
  );

  ref_block370 u370 (
    .clk(clk),
    .load(block369_q),
    .data({block370_data_hi, block369_state}),
    .q(block370_q)
  );

  ref_block371 u371 (
    .a(block371_a),
    .b(block370_q[15:0]),
    .c(block371_c),
    .d({block371_d_hi, block76_out}),
    .e({block371_e_hi, block177_aircon}),
    .f({block371_f_hi, block240_state}),
    .g({block371_g_hi, block344_walk_left}),
    .h({block371_h_hi, block17_walk_right}),
    .i({block371_i_hi, block217_digging}),
    .sel(block356_out[3:0]),
    .out(block371_out)
  );

  ref_block372 u372 (
    .in({block372_in_hi, block371_out}),
    .out(block372_out)
  );

  ref_block373 u373 (
    .a(block372_out[0]),
    .b(block30_f),
    .out_and(block373_out_and),
    .out_or(block373_out_or),
    .out_xor(block373_out_xor),
    .out_nand(block373_out_nand),
    .out_nor(block373_out_nor),
    .out_xnor(block373_out_xnor),
    .out_anotb(block373_out_anotb)
  );

  ref_block374 u374 (
    .a(block373_out_xnor),
    .b(block374_b),
    .out_assign(block374_out_assign),
    .out_alwaysblock(block374_out_alwaysblock)
  );

  ref_block375 u375 (
    .clk(clk),
    .reset(reset),
    .d({block375_d_hi, block374_out_assign}),
    .q(block375_q)
  );

  ref_block376 u376 (
    .in({block376_in_hi, block373_out_anotb}),
    .pos(block376_pos)
  );

  ref_block377 u377 (
    .a(block377_a),
    .b({block377_b_hi, block373_out_xor}),
    .out_or_bitwise(block377_out_or_bitwise),
    .out_or_logical(block377_out_or_logical),
    .out_not(block377_out_not)
  );

  ref_block378 u378 (
    .a({block378_a_hi, block373_out_nor}),
    .q(block378_q)
  );

  ref_block379 u379 (
    .a({block379_a_hi, block374_out_alwaysblock}),
    .b(block379_b),
    .c({block379_c_hi, block376_pos}),
    .d(block379_d),
    .min(block379_min)
  );

  ref_block380 u380 (
    .clk(clk),
    .reset(reset),
    .d({block380_d_hi, block373_out_nand}),
    .q(block380_q)
  );

  ref_block381 u381 (
    .code({block381_code_hi, block373_out_or}),
    .out(block381_out),
    .valid(block381_valid)
  );

  ref_block382 u382 (
    .clk(clk),
    .areset(reset),
    .d({block382_d_hi, block377_out_or_bitwise}),
    .q(block382_q)
  );

  ref_block383 u383 (
    .a({block383_a_hi, block377_out_or_logical}),
    .q(block383_q)
  );

  ref_block384 u384 (
    .a(block382_q),
    .b(block380_q),
    .s(block384_s),
    .overflow(block384_overflow)
  );

  ref_block385 u385 (
    .a(block385_a),
    .b(block373_out_and),
    .out_assign(block385_out_assign),
    .out_alwaysblock(block385_out_alwaysblock)
  );

  ref_block386 u386 (
    .in(block386_in),
    .out_and(block386_out_and),
    .out_or(block386_out_or),
    .out_xor(block386_out_xor)
  );

  ref_block387 u387 (
    .mode(block384_overflow),
    .too_cold(block384_s[0]),
    .too_hot(block387_too_hot),
    .fan_on(block375_q[0]),
    .heater(block387_heater),
    .aircon(block387_aircon),
    .fan(block387_fan)
  );

  ref_block388 u388 (
    .a(block387_heater),
    .b(block377_out_not[0]),
    .cin(block388_cin),
    .cout(block388_cout),
    .sum(block388_sum)
  );

  ref_block389 u389 (
    .a({block389_a_hi, block387_aircon}),
    .b(block389_b),
    .c({block389_c_hi, block387_fan}),
    .d({block389_d_hi, block385_out_assign}),
    .min(block389_min)
  );

  ref_block390 u390 (
    .in({block390_in_hi, block388_cout}),
    .pos(block390_pos)
  );

  ref_block391 u391 (
    .in({block391_in_hi, block378_q}),
    .out(block391_out)
  );

  ref_block392 u392 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block392_predict_valid),
    .predict_taken(block386_out_and),
    .train_mispredicted(block381_valid),
    .train_taken(block390_pos[0]),
    .train_history({block392_train_history_hi, block386_out_xor}),
    .predict_history(block392_predict_history)
  );

  ref_block393 u393 (
    .clk(clk),
    .reset(reset),
    .d({block393_d_hi, block388_sum}),
    .q(block393_q)
  );

  ref_block394 u394 (
    .a(block389_min[0]),
    .b(block392_predict_history[0]),
    .c(block379_min[0]),
    .d(block386_out_or),
    .out(block394_out)
  );

  ref_block395 u395 (
    .a(block381_out[0]),
    .b(block385_out_alwaysblock),
    .cin(block391_out[0]),
    .cout(block395_cout),
    .sum(block395_sum)
  );

  ref_block396 u396 (
    .clk(clk),
    .reset(reset),
    .d({block396_d_hi, block395_cout}),
    .q(block396_q)
  );

  ref_block397 u397 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block393_q[0]),
    .predict_taken(block397_predict_taken),
    .train_mispredicted(block396_q[0]),
    .train_taken(block397_train_taken),
    .train_history({block397_train_history_hi, block395_sum}),
    .predict_history(block397_predict_history)
  );

  ref_block398 u398 (
    .in(block397_predict_history[7:0]),
    .pos(block398_pos)
  );

  ref_block399 u399 (
    .in({block399_in_hi, block394_out}),
    .out_and(block399_out_and),
    .out_or(block399_out_or),
    .out_xor(block399_out_xor)
  );

  ref_block400 u400 (
    .in({block400_in_hi, block399_out_and}),
    .out(block400_out)
  );

  ref_block401 u401 (
    .in(block399_out_or),
    .state({block401_state_hi, block399_out_xor}),
    .next_state(block401_next_state),
    .out(block401_out)
  );

  ref_block402 u402 (
    .in({block402_in_hi, block401_out}),
    .out(block402_out)
  );

  ref_block403 u403 (
    .in(block398_pos),
    .out(block403_out)
  );

  ref_block404 u404 (
    .in({block404_in_hi, block403_out}),
    .out_both(block404_out_both),
    .out_any(block404_out_any),
    .out_different(block404_out_different)
  );

  ref_block405 u405 (
    .in({block405_in_hi, block404_out_different}),
    .out(block405_out)
  );

  ref_block406 u406 (
    .A(block401_next_state),
    .B(block404_out_any[1:0]),
    .z(block406_z)
  );

  ref_block407 u407 (
    .a(block404_out_both[2:0]),
    .b({block407_b_hi, block400_out}),
    .out_or_bitwise(block407_out_or_bitwise),
    .out_or_logical(block407_out_or_logical),
    .out_not(block407_out_not)
  );

  ref_block408 u408 (
    .clk(clk),
    .areset(reset),
    .bump_left(block408_bump_left),
    .bump_right(block408_bump_right),
    .ground(block408_ground),
    .dig(block407_out_or_logical),
    .walk_left(block408_walk_left),
    .walk_right(block408_walk_right),
    .aaah(block408_aaah),
    .digging(block408_digging)
  );

  ref_block409 u409 (
    .in(block405_out[3:0]),
    .pos(block409_pos)
  );

  ref_block410 u410 (
    .a(block410_a),
    .b(block406_z),
    .out_assign(block410_out_assign),
    .out_alwaysblock(block410_out_alwaysblock)
  );

  ref_block411 u411 (
    .A({block411_A_hi, block408_walk_left}),
    .B({block411_B_hi, block408_digging}),
    .z(block411_z)
  );

  ref_block412 u412 (
    .a(block411_z),
    .b(block412_b),
    .c(block410_out_alwaysblock),
    .d(block407_out_not[0]),
    .e(block407_out_or_bitwise[0]),
    .out(block412_out)
  );

  ref_block413 u413 (
    .a(block413_a),
    .b(block412_out[0]),
    .c(block408_walk_right),
    .d(block409_pos[0]),
    .out(block413_out)
  );

  ref_block414 u414 (
    .clk(clk),
    .reset(reset),
    .d({block414_d_hi, block413_out}),
    .q(block414_q)
  );

  ref_block415 u415 (
    .clk(clk),
    .areset(reset),
    .bump_left(block414_q[0]),
    .bump_right(block415_bump_right),
    .ground(block408_aaah),
    .dig(block415_dig),
    .walk_left(block415_walk_left),
    .walk_right(block415_walk_right),
    .aaah(block415_aaah),
    .digging(block415_digging)
  );

  ref_block416 u416 (
    .a(block415_aaah),
    .b(block415_walk_left),
    .c(block416_c),
    .out(block416_out)
  );

  ref_block417 u417 (
    .a(block415_walk_right),
    .b(block402_out[0]),
    .c(block410_out_assign),
    .d(block416_out),
    .e(block415_digging),
    .out(block417_out)
  );

  ref_block418 u418 (
    .in(block418_in),
    .pos(block418_pos)
  );

  ref_block419 u419 (
    .a(block418_pos[0]),
    .b(block388_sum),
    .c(block263_pos[0]),
    .d(block36_out_anotb),
    .out(block419_out)
  );

  ref_block420 u420 (
    .in({block420_in_hi, block419_out}),
    .out_and(),
    .out_or(),
    .out_xor(block420_out_xor)
  );

  ref_block421 u421 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block420_out_xor),
    .predict_taken(block362_sum),
    .train_mispredicted(block224_valid),
    .train_taken(block1_out_different[0]),
    .train_history({block421_train_history_hi, block144_aaah}),
    .predict_history(block421_predict_history)
  );

  ref_block422 u422 (
    .clk(clk),
    .a(block422_a),
    .b(block421_predict_history[0]),
    .out_assign(block422_out_assign),
    .out_always_comb(block422_out_always_comb),
    .out_always_ff(block422_out_always_ff)
  );

  ref_block423 u423 (
    .a({block423_a_hi, block422_out_always_ff}),
    .b(block423_b),
    .c({block423_c_hi, block422_out_assign}),
    .d({block423_d_hi, block422_out_always_comb}),
    .e(block423_e),
    .f({block423_f_hi, block373_out_nand}),
    .g({block423_g_hi, block128_Q}),
    .h(block423_h),
    .i({block423_i_hi, block408_aaah}),
    .sel(block423_sel),
    .out(block423_out)
  );

  ref_block424 u424 (
    .A(block423_out[1:0]),
    .B({block424_B_hi, block373_out_or}),
    .z(block424_z)
  );

  ref_block425 u425 (
    .in1(block424_z),
    .in2(block152_out[0]),
    .in3(block425_in3),
    .out(block425_out)
  );

  ref_block426 u426 (
    .in({block426_in_hi, block425_out}),
    .out_and(),
    .out_or(),
    .out_xor(block426_out_xor)
  );

  ref_block427 u427 (
    .in({block427_in_hi, block426_out_xor}),
    .out(block427_out)
  );

  ref_block428 u428 (
    .a(block427_out[0]),
    .b(block410_out_alwaysblock),
    .c(block191_out_any[0]),
    .out(block428_out)
  );

  ref_block429 u429 (
    .a(block428_out),
    .b(block66_walk_left),
    .out_assign(block429_out_assign),
    .out_alwaysblock(block429_out_alwaysblock)
  );

  ref_block430 u430 (
    .in({block430_in_hi, block429_out_alwaysblock}),
    .out(block430_out)
  );

  ref_block431 u431 (
    .clk(clk),
    .reset(reset),
    .q(block431_q)
  );

  ref_block432 u432 (
    .a(block432_a),
    .b(block429_out_assign),
    .c(block431_q[0]),
    .d(block432_d),
    .out(block432_out),
    .out_n(block432_out_n)
  );

  ref_block433 u433 (
    .in({block433_in_hi, block432_out_n}),
    .pos(block433_pos)
  );

  ref_block434 u434 (
    .in1(block430_out[0]),
    .in2(block432_out),
    .in3(block433_pos[0]),
    .out(block434_out)
  );

  ref_block435 u435 (
    .a({block435_a_hi, block434_out}),
    .b(block435_b),
    .s(block435_s),
    .overflow(block435_overflow)
  );

  ref_block436 u436 (
    .clk(clk),
    .a(block436_a),
    .b(block435_s[0]),
    .q(block436_q),
    .state(block436_state)
  );

  ref_block437 u437 (
    .in({block437_in_hi, block436_state}),
    .pos(block437_pos)
  );

  ref_block438 u438 (
    .a(block437_pos[0]),
    .b(block436_q),
    .c(block435_overflow),
    .d(block438_d),
    .e(block120_walk_right),
    .out(block438_out)
  );

  ref_block439 u439 (
    .a(block438_out[15:0]),
    .b({block439_b_hi, block289_q}),
    .c({block439_c_hi, block407_out_or_bitwise}),
    .d(block439_d),
    .e({block439_e_hi, block72_out_assign}),
    .f(block439_f),
    .g({block439_g_hi, block193_aaah}),
    .h(block246_out[15:0]),
    .i({block439_i_hi, block261_out_anotb}),
    .sel(block439_sel),
    .out(block439_out)
  );

  ref_block440 u440 (
    .x3(block439_out[0]),
    .x2(block230_out_nand),
    .x1(block285_q[0]),
    .f(block440_f)
  );

endmodule
