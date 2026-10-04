module ref_block1 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire a0 = in[0];
  wire a1 = in[1];
  wire a2 = in[2];
  wire a3 = in[3];

  wire p01 = a0 & a1;
  wire p23 = a2 & a3;
  assign out_and = p01 & p23;

  wire s01 = a0 | a1;
  wire s23 = a2 | a3;
  assign out_or = s01 | s23;

  wire x01 = a0 ^ a1;
  wire x23 = a2 ^ a3;
  assign out_xor = x01 ^ x23;

endmodule

module ref_block2 (
  input  logic [7:0] code,
  output logic [3:0] out,
  output logic       valid
);

  logic [3:0] value;
  logic       hit;

  always_comb begin
    value = 4'd0;
    hit   = 1'b0;
    case (code)
      8'h45: begin value = 4'd0; hit = 1'b1; end
      8'h16: begin value = 4'd1; hit = 1'b1; end
      8'h1e: begin value = 4'd2; hit = 1'b1; end
      8'h26: begin value = 4'd3; hit = 1'b1; end
      8'h25: begin value = 4'd4; hit = 1'b1; end
      8'h2e: begin value = 4'd5; hit = 1'b1; end
      8'h36: begin value = 4'd6; hit = 1'b1; end
      8'h3d: begin value = 4'd7; hit = 1'b1; end
      8'h3e: begin value = 4'd8; hit = 1'b1; end
      8'h46: begin value = 4'd9; hit = 1'b1; end
      default: begin value = 4'd0; hit = 1'b0; end
    endcase
  end

  assign out   = value;
  assign valid = hit;

endmodule

module ref_block3 (
  input [31:0] in,
  output [31:0] out
);

  wire [31:0] swapped;
  genvar g;

  generate
    for (g = 0; g < 4; g = g + 1) begin : byteswap
      assign swapped[g*8 +: 8] = in[31 - g*8 -: 8];
    end
  endgenerate

  assign out = swapped;

endmodule

module ref_block4 (
  input  logic mode,
  input  logic too_cold,
  input  logic too_hot,
  input  logic fan_on,
  output logic heater,
  output logic aircon,
  output logic fan
);

  logic heat_demand;
  logic cool_demand;

  always_comb begin
    case (mode)
      1'b1: begin
        heat_demand = too_cold;
        cool_demand = 1'b0;
      end
      1'b0: begin
        heat_demand = 1'b0;
        cool_demand = too_hot;
      end
      default: begin
        heat_demand = 1'b0;
        cool_demand = 1'b0;
      end
    endcase
  end

  assign heater = heat_demand;
  assign aircon = cool_demand;
  assign fan    = heat_demand | cool_demand | fan_on;

endmodule

module ref_block5 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire match_high;
  wire match_low;

  assign match_high = (A[1] & B[1]) | (~A[1] & ~B[1]);
  assign match_low  = (A[0] & B[0]) | (~A[0] & ~B[0]);
  assign z = match_high & match_low;

endmodule

module ref_block6 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire parity;
  wire not_a;

  assign not_a = ~a;
  assign parity = b ^ c ^ d;
  assign q = not_a ^ parity;

endmodule

module ref_block7 (
  input  logic mode,
  input  logic too_cold,
  input  logic too_hot,
  input  logic fan_on,
  output logic heater,
  output logic aircon,
  output logic fan
);

  logic active;

  always_comb begin
    active = mode ? too_cold : too_hot;
    fan    = active | fan_on;
    heater = mode & too_cold;
    aircon = ~mode & too_hot;
  end

endmodule

module ref_block8 (
  input  logic [99:0] in,
  output logic        out_and,
  output logic        out_or,
  output logic        out_xor
);

  logic and_red, or_red, xor_red;

  always_comb begin
    and_red = 1'b1;
    or_red  = 1'b0;
    xor_red = 1'b0;
    for (int i = 0; i < 100; i++) begin
      and_red &= in[i];
      or_red  |= in[i];
      xor_red ^= in[i];
    end
  end

  assign out_and = and_red;
  assign out_or  = or_red;
  assign out_xor = xor_red;

endmodule

module ref_block9 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [1023:0] shifted;
  assign shifted = in >> (sel * 4);
  assign out = shifted[3:0];

endmodule

module ref_block10 (
  input  logic [7:0] a,
  input  logic [7:0] b,
  output logic [7:0] s,
  output logic       overflow
);

  logic [8:0] sum_ext;
  logic       sign_a, sign_b, sign_s;

  assign sum_ext = a + b;
  assign s       = sum_ext[7:0];

  assign sign_a  = a[7];
  assign sign_b  = b[7];
  assign sign_s  = s[7];

  assign overflow = (sign_a == sign_b) && (sign_a != sign_s);

endmodule

module ref_block11 (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  wire h_req = mode && too_cold;
  wire c_req = !mode && too_hot;

  assign heater = h_req;
  assign aircon = c_req;
  assign fan = h_req || c_req || fan_on;

endmodule

module ref_block12 (
  input  logic [99:0] in,
  output logic [99:0] out
);

  logic [99:0] rev;

  always_comb begin
    for (int k = 0; k < 100; k++) begin
      rev[k] = in[99 - k];
    end
  end

  assign out = rev;

endmodule

module ref_block13 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  wire [2:0] x = a | b;
  wire [2:0] y = ~a;
  wire [2:0] z = ~b;

  assign out_or_bitwise = x;
  assign out_or_logical = (x != 3'b000);
  assign out_not = {z, y};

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

  logic [31:0] hist_reg;
  logic [31:0] next_hist;

  assign predict_history = hist_reg;

  always_comb begin
    if (train_mispredicted)
      next_hist = {train_history, train_taken};
    else if (predict_valid)
      next_hist = {hist_reg, predict_taken};
    else
      next_hist = hist_reg;
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      hist_reg <= 32'd0;
    else
      hist_reg <= next_hist;
  end

endmodule

module ref_block15 (
  input [7:0] in,
  output [31:0] out
);

  wire sign;
  wire [23:0] extension;
  wire [31:0] result;

  assign sign = in[7];
  assign extension = {24{sign}};
  assign result = {extension, in};
  assign out = result;

endmodule

module ref_block16
(
  input  logic a,
  input  logic b,
  input  logic c,
  input  logic d,
  output logic out,
  output logic out_n
);

  logic and_left;
  logic and_right;

  always_comb begin
    case ({a, b})
      2'b11: and_left = 1'b1;
      default: and_left = 1'b0;
    endcase
  end

  always_comb begin
    case ({c, d})
      2'b11: and_right = 1'b1;
      default: and_right = 1'b0;
    endcase
  end

  always_comb begin
    case ({and_left, and_right})
      2'b00: out = 1'b0;
      default: out = 1'b1;
    endcase
  end

  always_comb out_n = ~out;

endmodule

module ref_block17 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire w1 = a ^ b;
  wire w2 = c ^ d;
  wire w3 = w1 ^ w2;

  assign q = ~w3;

endmodule

module ref_block18 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] sum_result;
  wire carry_out;
  wire sign_a, sign_b, sign_s;

  assign sign_a = a[7];
  assign sign_b = b[7];
  assign {carry_out, sum_result} = a + b;
  assign s = sum_result;
  assign sign_s = sum_result[7];
  assign overflow = (sign_a == sign_b) && (sign_a != sign_s);

endmodule

module ref_block19 (
  input in,
  input [1:0] state,
  output [1:0] next_state,
  output out
);

  assign out = state[1] & state[0];

  assign next_state[0] = in;
  assign next_state[1] = in ? (state[1] & ~state[0]) : state[0];

endmodule

module ref_block20 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  wire [1:0] ns_a, ns_b, ns_c, ns_d;
  wire       sel_a, sel_b, sel_c, sel_d;

  assign ns_a = in ? 2'b01 : 2'b00;
  assign ns_b = in ? 2'b01 : 2'b10;
  assign ns_c = in ? 2'b11 : 2'b00;
  assign ns_d = in ? 2'b01 : 2'b10;

  assign sel_a = (state == 2'b00);
  assign sel_b = (state == 2'b01);
  assign sel_c = (state == 2'b10);
  assign sel_d = (state == 2'b11);

  always_comb begin
    case (1'b1)
      sel_a: next_state = ns_a;
      sel_b: next_state = ns_b;
      sel_c: next_state = ns_c;
      sel_d: next_state = ns_d;
      default: next_state = 2'b00;
    endcase
  end

  assign out = sel_d;

endmodule

module ref_block21 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  always @(posedge clk) begin
    case (reset)
      1'b1: q <= 8'b00000000;
      default: q <= d;
    endcase
  end

endmodule

module ref_block22 (
  input  [7:0] code,
  output [3:0] out,
  output       valid
);

  assign valid = (code == 8'h45) ||
                 (code == 8'h16) ||
                 (code == 8'h1e) ||
                 (code == 8'h26) ||
                 (code == 8'h25) ||
                 (code == 8'h2e) ||
                 (code == 8'h36) ||
                 (code == 8'h3d) ||
                 (code == 8'h3e) ||
                 (code == 8'h46);

  assign out = (code == 8'h45) ? 4'd0 :
               (code == 8'h16) ? 4'd1 :
               (code == 8'h1e) ? 4'd2 :
               (code == 8'h26) ? 4'd3 :
               (code == 8'h25) ? 4'd4 :
               (code == 8'h2e) ? 4'd5 :
               (code == 8'h36) ? 4'd6 :
               (code == 8'h3d) ? 4'd7 :
               (code == 8'h3e) ? 4'd8 :
               (code == 8'h46) ? 4'd9 :
               4'd0;

endmodule

module ref_block23 (
  input [2:0] a,
  output [15:0] q
);

  assign q = a[2] ? (a[1] ? (a[0] ? 16'h2F19 : 16'hC526)
                          : (a[0] ? 16'h64CE : 16'h2066))
                  : (a[1] ? (a[0] ? 16'h5A0E : 16'h27D4)
                          : (a[0] ? 16'hAEE0 : 16'h1232));

endmodule

module ref_block24 (
  input [2:0] a,
  output [15:0] q
);
  wire [15:0] w0 = 16'd4658;
  wire [15:0] w1 = 16'd44768;
  wire [15:0] w2 = 16'd10196;
  wire [15:0] w3 = 16'd23054;
  wire [15:0] w4 = 16'd8294;
  wire [15:0] w5 = 16'd25806;
  wire [15:0] w6 = 16'd50470;
  wire [15:0] w7 = 16'd12057;
  assign q = (a == 3'd0) ? w0 :
             (a == 3'd1) ? w1 :
             (a == 3'd2) ? w2 :
             (a == 3'd3) ? w3 :
             (a == 3'd4) ? w4 :
             (a == 3'd5) ? w5 :
             (a == 3'd6) ? w6 : w7;
endmodule

module ref_block25 (
  input  logic [7:0] in,
  output logic [7:0] out
);

  logic [7:0] rev;

  always_comb begin
    for (int i = 0; i < 8; i++) begin
      rev[i] = in[7 - i];
    end
  end

  assign out = rev;

endmodule

module ref_block26 (
  input  [99:0] in,
  output [99:0] out
);

  genvar idx;
  generate
    for (idx = 0; idx < 100; idx = idx + 1) begin : rev_bits
      assign out[idx] = in[99 - idx];
    end
  endgenerate

endmodule

module ref_block27 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  localparam GOING_L = 1'b0;
  localparam GOING_R = 1'b1;

  logic heading;
  logic heading_nxt;

  always_comb begin
    case (heading)
      GOING_L: heading_nxt = bump_left ? GOING_R : GOING_L;
      default: heading_nxt = bump_right ? GOING_L : GOING_R;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      heading <= GOING_L;
    else
      heading <= heading_nxt;
  end

  assign walk_left = ~heading;
  assign walk_right = heading;

endmodule

module ref_block28 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb out = $countones(in);

endmodule

module ref_block29 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  output walk_left,
  output walk_right,
  output aaah
);

  localparam [1:0] S_L = 2'b00;
  localparam [1:0] S_R = 2'b01;
  localparam [1:0] S_FL = 2'b10;
  localparam [1:0] S_FR = 2'b11;

  reg [1:0] cur;
  reg [1:0] nxt;

  always_comb begin
    case (cur)
      S_L:  nxt = ground ? (bump_left ? S_R : S_L) : S_FL;
      S_R:  nxt = ground ? (bump_right ? S_L : S_R) : S_FR;
      S_FL: nxt = ground ? S_L : S_FL;
      S_FR: nxt = ground ? S_R : S_FR;
      default: nxt = S_L;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S_L;
    else
      cur <= nxt;
  end

  assign walk_left  = (cur == S_L);
  assign walk_right = (cur == S_R);
  assign aaah       = (cur == S_FL) | (cur == S_FR);

endmodule

module ref_block30 (
  input [7:0] in,
  output [31:0] out
);

  wire sign;
  assign sign = in[7];

  assign out = { sign, sign, sign, sign, sign, sign, sign, sign,
                 sign, sign, sign, sign, sign, sign, sign, sign,
                 sign, sign, sign, sign, sign, sign, sign, sign,
                 in };

endmodule

module ref_block31 (
  input clk,
  input reset,
  output [3:0] q
);

  reg [3:0] count_val;

  always_ff @(posedge clk) begin
    count_val <= reset ? 4'b0000 : (count_val + 4'b0001);
  end

  assign q = count_val;

endmodule

module ref_block32 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  wire [4:0] vec = {a, b, c, d, e};

  genvar i;
  genvar j;
  generate
    for (i = 0; i < 5; i = i + 1) begin : row
      for (j = 0; j < 5; j = j + 1) begin : col
        assign out[i*5 + j] = vec[i] ~^ vec[j];
      end
    end
  endgenerate

endmodule

module ref_block33 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire t1 = ~c & ~b;
  wire t2 = ~d & ~a;
  wire t3 = a & c & d;
  wire t4 = b & c & d;

  assign out = t1 | t2 | t3 | t4;

endmodule

module ref_block34 (
  input in,
  input [1:0] state,
  output [1:0] next_state,
  output out
);

  logic [1:0] nxt;

  always_comb begin
    case (state)
      2'b00: nxt = in ? 2'b01 : 2'b00;
      2'b01: nxt = in ? 2'b01 : 2'b10;
      2'b10: nxt = in ? 2'b11 : 2'b00;
      2'b11: nxt = in ? 2'b01 : 2'b10;
    endcase
  end

  assign next_state = nxt;
  assign out = (state == 2'b11);

endmodule

module ref_block35 (
  input  [7:0] in,
  output logic [31:0] out
);

  always_comb begin
    out[7:0] = in;
    out[31:8] = in[7] ? 24'hFFFFFF : 24'h000000;
  end

endmodule

module ref_block36 (
  input  logic a,
  input  logic b,
  input  logic c,
  input  logic d,
  output logic out,
  output logic out_n
);

  logic and_ab;
  logic and_cd;

  assign and_ab = a & b;
  assign and_cd = c & d;
  assign out    = and_ab | and_cd;
  assign out_n  = ~out;

endmodule

module ref_block37 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] nxt;
  assign nxt = {q[510:0], 1'b0} ^ {1'b0, q[511:1]};

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      1'b0: q <= nxt;
    endcase
  end

endmodule

module ref_block38 (
  input [7:0] in,
  output [31:0] out
);
  logic [31:0] widened;
  always_comb begin
    widened[7:0] = in;
    widened[31:8] = {24{in[7]}};
  end
  assign out = widened;
endmodule

module ref_block39 (
  input a,
  input b,
  input c,
  output out
);

  logic n0, n1, n2;

  assign n0 = ~a;
  assign n1 = ~b;
  assign n2 = ~c;
  assign out = ~(n0 & n1 & n2);

endmodule

module ref_block40 (
  input [2:0] in,
  output [1:0] out
);

  wire [1:0] p01 = in[0] + in[1];
  wire [1:0] p   = p01 + in[2];

  assign out = p;

endmodule

module ref_block41 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire p1, p2, p3;
  assign p1 = a ^ b;
  assign p2 = p1 ^ c;
  assign p3 = p2 ^ d;
  assign q = ~p3;

endmodule

module ref_block42 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  reg [1:0] current_state;
  reg [1:0] next_state;

  wire bit3 = in[3];

  always @(*) begin
    if (current_state == 2'b00 || current_state == 2'b11) begin
      next_state = bit3 ? 2'b01 : 2'b00;
    end else if (current_state == 2'b01) begin
      next_state = 2'b10;
    end else begin
      next_state = 2'b11;
    end
  end

  always @(posedge clk) begin
    if (reset) begin
      current_state <= 2'b00;
    end else begin
      current_state <= next_state;
    end
  end

  assign done = (current_state == 2'b11);

endmodule

module ref_block43 (
  input clk,
  input in,
  input reset,
  output out
);

  typedef enum logic [1:0] {
    ST_0, ST_1, ST_2, ST_3
  } state_t;

  state_t curr_st;

  always_ff @(posedge clk) begin
    if (reset) begin
      curr_st <= ST_0;
    end else begin
      if (in) begin
        if (curr_st == ST_0) curr_st <= ST_1;
        else if (curr_st == ST_1) curr_st <= ST_1;
        else if (curr_st == ST_2) curr_st <= ST_3;
        else if (curr_st == ST_3) curr_st <= ST_1;
      end else begin
        if (curr_st == ST_0) curr_st <= ST_0;
        else if (curr_st == ST_1) curr_st <= ST_2;
        else if (curr_st == ST_2) curr_st <= ST_0;
        else if (curr_st == ST_3) curr_st <= ST_2;
      end
    end
  end

  assign out = (curr_st == ST_3);

endmodule

module ref_block44 (
  input  logic a,
  input  logic b,
  input  logic c,
  input  logic d,
  output logic q
);

  logic ab_or;
  logic cd_or;
  logic combined;

  always_comb begin
    case ({a, b, c, d})
      4'b0000: combined = 1'b0;
      4'b0001: combined = 1'b0;
      4'b0010: combined = 1'b0;
      4'b0011: combined = 1'b0;
      4'b0100: combined = 1'b0;
      4'b0101: combined = 1'b1;
      4'b0110: combined = 1'b1;
      4'b0111: combined = 1'b1;
      4'b1000: combined = 1'b0;
      4'b1001: combined = 1'b1;
      4'b1010: combined = 1'b1;
      4'b1011: combined = 1'b1;
      4'b1100: combined = 1'b0;
      4'b1101: combined = 1'b1;
      4'b1110: combined = 1'b1;
      4'b1111: combined = 1'b1;
      default: combined = 1'b0;
    endcase
  end

  assign ab_or = a | b;
  assign cd_or = c | d;
  assign q = combined;

endmodule

module ref_block45 (
  input  logic [1:0] A,
  input  logic [1:0] B,
  output logic       z
);

  logic eq_high, eq_low;

  assign eq_high = (A[1] == B[1]);
  assign eq_low  = (A[0] == B[0]);
  assign z       = eq_high & eq_low;

endmodule

module ref_block46 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  always @(*) begin
    if (state == 2'b00)
      next_state = in ? 2'b01 : 2'b00;
    else if (state == 2'b01)
      next_state = in ? 2'b01 : 2'b10;
    else if (state == 2'b10)
      next_state = in ? 2'b11 : 2'b00;
    else
      next_state = in ? 2'b01 : 2'b10;
  end

  assign out = state[1] & state[0];

endmodule

module ref_block47 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  logic y;
  always_comb begin
    case ({a, b, c, d})
      4'b0000, 4'b0001, 4'b0010, 4'b0100, 4'b0110,
      4'b0111, 4'b1000, 4'b1001, 4'b1011, 4'b1111: y = 1'b1;
      default: y = 1'b0;
    endcase
  end
  assign out = y;
endmodule

module ref_block48 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  reg going_right;

  always @(posedge clk or posedge areset) begin
    if (areset)
      going_right <= 1'b0;
    else if (going_right)
      going_right <= bump_right ? 1'b0 : 1'b1;
    else
      going_right <= bump_left ? 1'b1 : 1'b0;
  end

  assign walk_left = ~going_right;
  assign walk_right = going_right;

endmodule

module ref_block49 (
  input clk,
  input in,
  input reset,
  output out
);

  localparam [1:0] S0 = 2'b00;
  localparam [1:0] S1 = 2'b01;
  localparam [1:0] S2 = 2'b10;
  localparam [1:0] S3 = 2'b11;

  reg [1:0] cur;
  reg [1:0] nxt;

  always_comb begin
    case (cur)
      S0: nxt = in ? S1 : S0;
      S1: nxt = in ? S1 : S2;
      S2: nxt = in ? S3 : S0;
      S3: nxt = in ? S1 : S2;
      default: nxt = S0;
    endcase
  end

  always @(posedge clk) begin
    if (reset)
      cur <= S0;
    else
      cur <= nxt;
  end

  assign out = (cur == S3);

endmodule

module ref_block50 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  localparam LEFT = 1'b0;
  localparam RIGHT = 1'b1;

  wire go_left;
  wire go_right;

  assign go_left  = bump_left  ? RIGHT : LEFT;
  assign go_right = bump_right ? LEFT  : RIGHT;

  reg pos;

  always @(posedge clk or posedge areset) begin
    if (areset)
      pos <= LEFT;
    else
      pos <= (pos == LEFT) ? go_left : go_right;
  end

  assign walk_left  = (pos == LEFT);
  assign walk_right = (pos == RIGHT);

endmodule

module ref_block51 (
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

  localparam S_L = 3'd0, S_R = 3'd1, S_FL = 3'd2,
             S_FR = 3'd3, S_DL = 3'd4, S_DR = 3'd5, S_X = 3'd6;

  reg [2:0] cur, nxt;
  reg [4:0] cnt;

  always_comb begin
    nxt = cur;
    case (cur)
      S_L: begin
        if (!ground) nxt = S_FL;
        else if (dig) nxt = S_DL;
        else if (bump_left) nxt = S_R;
      end
      S_R: begin
        if (!ground) nxt = S_FR;
        else if (dig) nxt = S_DR;
        else if (bump_right) nxt = S_L;
      end
      S_FL: nxt = ground ? ((cnt >= 5'd20) ? S_X : S_L) : S_FL;
      S_FR: nxt = ground ? ((cnt >= 5'd20) ? S_X : S_R) : S_FR;
      S_DL: nxt = ground ? S_DL : S_FL;
      S_DR: nxt = ground ? S_DR : S_FR;
      S_X: nxt = S_X;
      default: nxt = cur;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset) cur <= S_L;
    else cur <= nxt;
  end

  always_ff @(posedge clk) begin
    if ((cur == S_FL) || (cur == S_FR)) begin
      if (cnt != 5'd20) cnt <= cnt + 1'b1;
    end else begin
      cnt <= 5'd0;
    end
  end

  assign walk_left = (cur == S_L);
  assign walk_right = (cur == S_R);
  assign aaah = (cur == S_FL) || (cur == S_FR);
  assign digging = (cur == S_DL) || (cur == S_DR);

endmodule

module ref_block52 (
  input a,
  input b,
  input c,
  output out
);

  logic [7:0] lut;

  always_comb begin
    case ({a, b, c})
      3'b000: lut = 8'b00000001;
      3'b001: lut = 8'b00000010;
      3'b010: lut = 8'b00000100;
      3'b011: lut = 8'b00001000;
      3'b100: lut = 8'b00010000;
      3'b101: lut = 8'b00100000;
      3'b110: lut = 8'b01000000;
      3'b111: lut = 8'b10000000;
    endcase
  end

  assign out = |lut[7:1];

endmodule

module ref_block53 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter S0=0, S1=1, S2=2, S3=3;

  always_comb begin
    if (state == S0)
      next_state = in ? S1 : S0;
    else if (state == S1)
      next_state = in ? S1 : S2;
    else if (state == S2)
      next_state = in ? S3 : S0;
    else
      next_state = in ? S1 : S2;
  end

  assign out = (state == S3);

endmodule

module ref_block54 (
  input  [7:0] a,
  input  [7:0] b,
  output [7:0] s,
  output       overflow
);

  assign s = a + b;
  assign overflow = (a[7] == b[7]) & (s[7] != a[7]);

endmodule

module ref_block55 (
  input [2:0] in,
  output [1:0] out
);

  wire [1:0] a = {1'b0, in[2]};
  wire [1:0] b = {1'b0, in[1]};
  wire [1:0] c = {1'b0, in[0]};

  assign out = a + b + c;

endmodule

module ref_block56 (
  input [7:0] code,
  output [3:0] out,
  output valid
);

  reg [3:0] digit;
  reg hit;

  always @(*) begin
    digit = 4'd0;
    hit = 1'b1;
    case (code)
      8'h45: digit = 4'd0;
      8'h16: digit = 4'd1;
      8'h1e: digit = 4'd2;
      8'h26: digit = 4'd3;
      8'h25: digit = 4'd4;
      8'h2e: digit = 4'd5;
      8'h36: digit = 4'd6;
      8'h3d: digit = 4'd7;
      8'h3e: digit = 4'd8;
      8'h46: digit = 4'd9;
      default: hit = 1'b0;
    endcase
  end

  assign out = digit;
  assign valid = hit;

endmodule

module ref_block57 (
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

  localparam LEFT  = 3'd0;
  localparam RIGHT = 3'd1;
  localparam FALL_L = 3'd2;
  localparam FALL_R = 3'd3;
  localparam DIG_L  = 3'd4;
  localparam DIG_R  = 3'd5;

  reg [2:0] cur;
  reg [2:0] nxt;

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= LEFT;
    else
      cur <= nxt;
  end

  always @* begin
    case (cur)
      LEFT: begin
        if (!ground)
          nxt = FALL_L;
        else if (dig)
          nxt = DIG_L;
        else if (bump_left)
          nxt = RIGHT;
        else
          nxt = LEFT;
      end
      RIGHT: begin
        if (!ground)
          nxt = FALL_R;
        else if (dig)
          nxt = DIG_R;
        else if (bump_right)
          nxt = LEFT;
        else
          nxt = RIGHT;
      end
      FALL_L: nxt = ground ? LEFT  : FALL_L;
      FALL_R: nxt = ground ? RIGHT : FALL_R;
      DIG_L:  nxt = ground ? DIG_L  : FALL_L;
      DIG_R:  nxt = ground ? DIG_R  : FALL_R;
      default: nxt = LEFT;
    endcase
  end

  wire falling = (cur == FALL_L) | (cur == FALL_R);
  wire digging_w = (cur == DIG_L) | (cur == DIG_R);

  assign walk_left  = (cur == LEFT);
  assign walk_right = (cur == RIGHT);
  assign aaah       = falling;
  assign digging    = digging_w;

endmodule

module ref_block58 (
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

  wire na, nb;
  assign na = ~a;
  assign nb = ~b;

  assign out_and    = ~(na | nb);
  assign out_or     = ~(na & nb);
  assign out_xor    = (a & nb) | (na & b);
  assign out_nand   = na | nb;
  assign out_nor    = na & nb;
  assign out_xnor   = (a & b) | (na & nb);
  assign out_anotb  = a & nb;

endmodule

module ref_block59 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  reg [99:0] acc_and;
  reg [99:0] acc_or;
  reg [99:0] acc_xor;

  integer idx;

  always @(*) begin
    acc_and[0] = in[0];
    acc_or[0] = in[0];
    acc_xor[0] = in[0];
    for (idx = 1; idx < 100; idx = idx + 1) begin
      acc_and[idx] = acc_and[idx-1] & in[idx];
      acc_or[idx] = acc_or[idx-1] | in[idx];
      acc_xor[idx] = acc_xor[idx-1] ^ in[idx];
    end
  end

  assign out_and = acc_and[99];
  assign out_or = acc_or[99];
  assign out_xor = acc_xor[99];

endmodule

module ref_block60 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  reg [1:0] current_state, next_state;
  localparam IDLE = 2'd0, SECOND = 2'd1, THIRD = 2'd2, COMPLETE = 2'd3;

  always @(*) begin
    case (current_state)
      IDLE:     next_state = in[3] ? SECOND : IDLE;
      SECOND:   next_state = THIRD;
      THIRD:    next_state = COMPLETE;
      COMPLETE: next_state = in[3] ? SECOND : IDLE;
      default:  next_state = IDLE;
    endcase
  end

  always @(posedge clk) begin
    if (reset)
      current_state <= IDLE;
    else
      current_state <= next_state;
  end

  assign done = (current_state == COMPLETE);

endmodule

module ref_block61 (
  input  clk,
  input  a,
  input  b,
  output out_assign,
  output out_always_comb,
  output out_always_ff
);

  wire xor_result;
  assign xor_result = a ^ b;
  assign out_assign  = xor_result;

  reg comb_xor;
  reg flop_q;

  always @* begin
    case ({a, b})
      2'b00: comb_xor = 1'b0;
      2'b01: comb_xor = 1'b1;
      2'b10: comb_xor = 1'b1;
      2'b11: comb_xor = 1'b0;
    endcase
  end

  assign out_always_comb = comb_xor;

  always @(posedge clk) begin
    flop_q <= xor_result;
  end

  assign out_always_ff = flop_q;

endmodule

module ref_block62 (
  input  logic clk,
  input  logic areset,
  input  logic bump_left,
  input  logic bump_right,
  output logic walk_left,
  output logic walk_right
);

  typedef enum logic { LEFT = 1'b0, RIGHT = 1'b1 } state_t;
  state_t state, nxt_state;

  always_comb begin
    nxt_state = state;
    case (state)
      LEFT  : if (bump_left)  nxt_state = RIGHT;
      RIGHT : if (bump_right) nxt_state = LEFT;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      state <= LEFT;
    else
      state <= nxt_state;
  end

  assign walk_left  = (state == LEFT);
  assign walk_right = (state == RIGHT);

endmodule

module ref_block63 (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  assign out = (a & b) | (c & d);
  assign out_n = !((a & b) | (c & d));

endmodule

module ref_block64 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  wire [2:0] bit_or_ab;
  wire any_a;
  wire any_b;
  wire [2:0] inv_a;
  wire [2:0] inv_b;

  assign bit_or_ab = a | b;
  assign any_a = |a;
  assign any_b = |b;
  assign inv_a = ~a;
  assign inv_b = ~b;

  assign out_or_bitwise = bit_or_ab;
  assign out_or_logical = any_a | any_b;
  assign out_not = {inv_b, inv_a};

endmodule

module ref_block65 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out[24] = (a == a);
  assign out[23] = (a == b);
  assign out[22] = (a == c);
  assign out[21] = (a == d);
  assign out[20] = (a == e);
  assign out[19] = (b == a);
  assign out[18] = (b == b);
  assign out[17] = (b == c);
  assign out[16] = (b == d);
  assign out[15] = (b == e);
  assign out[14] = (c == a);
  assign out[13] = (c == b);
  assign out[12] = (c == c);
  assign out[11] = (c == d);
  assign out[10] = (c == e);
  assign out[9]  = (d == a);
  assign out[8]  = (d == b);
  assign out[7]  = (d == c);
  assign out[6]  = (d == d);
  assign out[5]  = (d == e);
  assign out[4]  = (e == a);
  assign out[3]  = (e == b);
  assign out[2]  = (e == c);
  assign out[1]  = (e == d);
  assign out[0]  = (e == e);

endmodule

module ref_block66 (
  input x3,
  input x2,
  input x1,
  output f
);

  logic f_comb;
  always_comb begin
    case ({x3, x2, x1})
      3'b010: f_comb = 1'b1;
      3'b011: f_comb = 1'b1;
      3'b101: f_comb = 1'b1;
      3'b111: f_comb = 1'b1;
      default: f_comb = 1'b0;
    endcase
  end

  assign f = f_comb;

endmodule

module ref_block67 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] total;
  wire sign_a = a[7];
  wire sign_b = b[7];
  wire sign_s = s[7];

  assign total = a + b;
  assign s = total[7:0];
  assign overflow = (sign_a == sign_b) && (sign_a != sign_s);

endmodule

module ref_block68 (
  input clk,
  input in,
  input reset,
  output out
);

  localparam S0 = 2'b00, S1 = 2'b01, S2 = 2'b11, S3 = 2'b10;
  reg [1:0] cur;

  always @(posedge clk) begin
    if (reset)
      cur <= S0;
    else begin
      case (cur)
        S0: cur <= in ? S1 : S0;
        S1: cur <= in ? S1 : S2;
        S2: cur <= in ? S3 : S0;
        S3: cur <= in ? S1 : S2;
      endcase
    end
  end

  assign out = cur[1] & ~cur[0];

endmodule

module ref_block69 (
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

  typedef enum logic [2:0] {
    ST_WALK_L,
    ST_WALK_R,
    ST_FALL_L,
    ST_FALL_R,
    ST_DIG_L,
    ST_DIG_R
  } state_t;

  state_t current_state, next_state;

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      current_state <= ST_WALK_L;
    end else begin
      current_state <= next_state;
    end
  end

  always_comb begin
    next_state = current_state;
    case (current_state)
      ST_WALK_L: begin
        if (~ground) next_state = ST_FALL_L;
        else if (dig) next_state = ST_DIG_L;
        else if (bump_left) next_state = ST_WALK_R;
      end
      ST_WALK_R: begin
        if (~ground) next_state = ST_FALL_R;
        else if (dig) next_state = ST_DIG_R;
        else if (bump_right) next_state = ST_WALK_L;
      end
      ST_FALL_L: begin
        if (ground) next_state = ST_WALK_L;
      end
      ST_FALL_R: begin
        if (ground) next_state = ST_WALK_R;
      end
      ST_DIG_L: begin
        if (~ground) next_state = ST_FALL_L;
      end
      ST_DIG_R: begin
        if (~ground) next_state = ST_FALL_R;
      end
      default: next_state = ST_WALK_L;
    endcase
  end

  assign walk_left  = (current_state == ST_WALK_L);
  assign walk_right = (current_state == ST_WALK_R);
  assign aaah       = (current_state == ST_FALL_L) | (current_state == ST_FALL_R);
  assign digging    = (current_state == ST_DIG_L) | (current_state == ST_DIG_R);

endmodule

module ref_block70 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  logic y;

  always_comb begin
    case ({a, b, c, d})
      4'b0000: y = 1'b1;
      4'b0100: y = 1'b1;
      4'b1000: y = 1'b1;
      4'b0001: y = 1'b1;
      4'b1001: y = 1'b1;
      4'b0111: y = 1'b1;
      4'b1111: y = 1'b1;
      4'b1011: y = 1'b1;
      4'b0010: y = 1'b1;
      4'b0110: y = 1'b1;
      default: y = 1'b0;
    endcase
  end

  assign out = y;

endmodule

module ref_block71 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] left_shift  = {q[510:0], 1'b0};
  wire [511:0] right_shift = {1'b0, q[511:1]};
  wire [511:0] evolved     = left_shift ^ right_shift;

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      default: q <= evolved;
    endcase
  end

endmodule

module ref_block72 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);
  wire [9:0] base = {sel, 2'b00};
  assign out = in[base +: 4];
endmodule

module ref_block73 (
  input in1,
  input in2,
  input in3,
  output out
);
  wire stage_one;
  wire stage_two;
  assign stage_one = !(in1 ^ in2);
  assign stage_two = stage_one ^ in3;
  assign out = stage_two;
endmodule

module ref_block74 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  wire [2:0] bitwise_result;
  wire       logical_result;
  wire [5:0] inverted_concat;

  assign bitwise_result = a | b;
  assign logical_result = (a != 3'b000) || (b != 3'b000);
  assign inverted_concat = {~b, ~a};

  assign out_or_bitwise = bitwise_result;
  assign out_or_logical = logical_result;
  assign out_not        = inverted_concat;

endmodule

module ref_block75 (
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

  localparam [2:0] S_WALK_L = 3'd0;
  localparam [2:0] S_WALK_R = 3'd1;
  localparam [2:0] S_FALL_L = 3'd2;
  localparam [2:0] S_FALL_R = 3'd3;
  localparam [2:0] S_DIG_L  = 3'd4;
  localparam [2:0] S_DIG_R  = 3'd5;
  localparam [2:0] S_DEAD   = 3'd6;

  reg [2:0] cur;
  reg [2:0] nxt;
  reg [4:0] fc;

  always_comb begin
    case (cur)
      S_WALK_L: begin
        if (!ground)
          nxt = S_FALL_L;
        else if (dig)
          nxt = S_DIG_L;
        else if (bump_left)
          nxt = S_WALK_R;
        else
          nxt = S_WALK_L;
      end
      S_WALK_R: begin
        if (!ground)
          nxt = S_FALL_R;
        else if (dig)
          nxt = S_DIG_R;
        else if (bump_right)
          nxt = S_WALK_L;
        else
          nxt = S_WALK_R;
      end
      S_FALL_L: begin
        if (ground)
          nxt = (fc >= 5'd20) ? S_DEAD : S_WALK_L;
        else
          nxt = S_FALL_L;
      end
      S_FALL_R: begin
        if (ground)
          nxt = (fc >= 5'd20) ? S_DEAD : S_WALK_R;
        else
          nxt = S_FALL_R;
      end
      S_DIG_L: begin
        if (ground)
          nxt = S_DIG_L;
        else
          nxt = S_FALL_L;
      end
      S_DIG_R: begin
        if (ground)
          nxt = S_DIG_R;
        else
          nxt = S_FALL_R;
      end
      S_DEAD: begin
        nxt = S_DEAD;
      end
      default: begin
        nxt = S_WALK_L;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S_WALK_L;
    else
      cur <= nxt;
  end

  always @(posedge clk) begin
    if (cur == S_FALL_L || cur == S_FALL_R) begin
      if (fc < 5'd20)
        fc <= fc + 5'd1;
    end
    else
      fc <= 5'd0;
  end

  assign walk_left  = (cur == S_WALK_L);
  assign walk_right = (cur == S_WALK_R);
  assign aaah       = (cur == S_FALL_L) || (cur == S_FALL_R);
  assign digging    = (cur == S_DIG_L) || (cur == S_DIG_R);

endmodule

module ref_block76 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] total;
  wire same_sign;
  wire result_sign_differs;

  assign total = a + b;
  assign s = total;
  assign same_sign = (a[7] == b[7]);
  assign result_sign_differs = (a[7] != total[7]);
  assign overflow = same_sign & result_sign_differs;

endmodule

module ref_block77 (
  input a,
  input b,
  input c,
  output out
);

  wire any_two;

  assign any_two = a & b | b & c | a & c;
  assign out = a | b | c | (any_two & 1'b0);

endmodule

module ref_block78 (
  input  [7:0] in,
  output [7:0] out
);

  assign out[0] = in[7];
  assign out[1] = in[6];
  assign out[2] = in[5];
  assign out[3] = in[4];
  assign out[4] = in[3];
  assign out[5] = in[2];
  assign out[6] = in[1];
  assign out[7] = in[0];

endmodule

module ref_block79 (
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

  localparam [2:0] S_L = 3'd1, S_R = 3'd2, S_FL = 3'd3, S_FR = 3'd4, S_DL = 3'd5, S_DR = 3'd6;
  reg [2:0] cur, nxt;

  always @(*) begin
    nxt = cur;
    case (cur)
      S_L: begin
        if (!ground) nxt = S_FL;
        else if (dig) nxt = S_DL;
        else if (bump_left) nxt = S_R;
        else nxt = S_L;
      end
      S_R: begin
        if (!ground) nxt = S_FR;
        else if (dig) nxt = S_DR;
        else if (bump_right) nxt = S_L;
        else nxt = S_R;
      end
      S_FL: nxt = ground ? S_L : S_FL;
      S_FR: nxt = ground ? S_R : S_FR;
      S_DL: nxt = ground ? S_DL : S_FL;
      S_DR: nxt = ground ? S_DR : S_FR;
      default: nxt = S_L;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S_L;
    else
      cur <= nxt;
  end

  assign walk_left = (cur == S_L);
  assign walk_right = (cur == S_R);
  assign aaah = (cur == S_FL) | (cur == S_FR);
  assign digging = (cur == S_DL) | (cur == S_DR);

endmodule

module ref_block80 (
  input x3,
  input x2,
  input x1,
  output f
);

  logic [2:0] sel;
  logic out_val;

  assign sel = {x3, x2, x1};

  always_comb begin
    case (sel)
      3'b010: out_val = 1'b1;
      3'b011: out_val = 1'b1;
      3'b101: out_val = 1'b1;
      3'b111: out_val = 1'b1;
      default: out_val = 1'b0;
    endcase
  end

  assign f = out_val;

endmodule

module ref_block81 (
  input [2:0] a,
  output wire [15:0] q
);

  assign q = (a == 3'd0) ? 16'd4658 :
             (a == 3'd1) ? 16'd44768 :
             (a == 3'd2) ? 16'd10196 :
             (a == 3'd3) ? 16'd23054 :
             (a == 3'd4) ? 16'd8294 :
             (a == 3'd5) ? 16'd25806 :
             (a == 3'd6) ? 16'd50470 :
                           16'd12057;

endmodule

module ref_block82 (
  input  logic        clk,
  input  logic        reset,
  input  logic [7:0]  d,
  output logic [7:0]  q
);

  logic [7:0] state;

  always_ff @(posedge clk) begin
    if (reset)
      state <= '0;
    else
      state <= d;
  end

  assign q = state;

endmodule

module ref_block83 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire p, g;

  assign p = a ^ b;
  assign g = a & b;
  assign sum = p ^ cin;
  assign cout = g | (p & cin);

endmodule

module ref_block84 (
  input clk,
  input j,
  input k,
  output reg Q
);

  wire [1:0] jk_pair;
  reg q_next;

  assign jk_pair = {j, k};

  always @(*) begin
    case (jk_pair)
      2'b00: q_next = Q;
      2'b01: q_next = 1'b0;
      2'b10: q_next = 1'b1;
      default: q_next = ~Q;
    endcase
  end

  always @(posedge clk)
    Q <= q_next;

endmodule

module ref_block85 (
  input  logic p1a,
  input  logic p1b,
  input  logic p1c,
  input  logic p1d,
  input  logic p1e,
  input  logic p1f,
  output logic p1y,
  input  logic p2a,
  input  logic p2b,
  input  logic p2c,
  input  logic p2d,
  output logic p2y
);

  logic a1, a2, a3, a4;

  assign a1 = p1a & p1b & p1c;
  assign a2 = p1d & p1e & p1f;
  assign a3 = p2a & p2b;
  assign a4 = p2c & p2d;

  assign p1y = a1 | a2;
  assign p2y = a3 | a4;

endmodule

module ref_block86 (
  input  logic [2:0] a,
  input  logic [2:0] b,
  output logic [2:0] out_or_bitwise,
  output logic       out_or_logical,
  output logic [5:0] out_not
);

  logic [2:0] a_inv, b_inv;

  assign a_inv = ~a;
  assign b_inv = ~b;

  assign out_or_bitwise = a | b;
  assign out_or_logical = |a | |b;
  assign out_not        = {b_inv, a_inv};

endmodule

module ref_block87 (
  input  logic [2:0] a,
  output logic [15:0] q
);

  always_comb begin
    case (a)
      3'd0: q = 16'd4658;
      3'd1: q = 16'd44768;
      3'd2: q = 16'd10196;
      3'd3: q = 16'd23054;
      3'd4: q = 16'd8294;
      3'd5: q = 16'd25806;
      3'd6: q = 16'd50470;
      3'd7: q = 16'd12057;
    endcase
  end

endmodule

module ref_block88 (
  input  [3:0] in,
  output [1:0] pos
);

  assign pos = in[0] ? 2'd0 :
               in[1] ? 2'd1 :
               in[2] ? 2'd2 :
               in[3] ? 2'd3 :
                        2'd0;

endmodule

module ref_block89 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);
  assign out = in[sel * 4 +: 4];
endmodule

module ref_block90 (
  input  logic [7:0] a,
  input  logic [7:0] b,
  input  logic [7:0] c,
  input  logic [7:0] d,
  output logic [7:0] min
);

  logic [7:0] m1, m2;

  assign m1 = (a < b) ? a : b;
  assign m2 = (c < d) ? c : d;
  assign min = (m1 < m2) ? m1 : m2;

endmodule

module ref_block91 (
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

  wire both, either, differ, a_only;

  assign both = a & b;
  assign either = a | b;
  assign differ = a ^ b;
  assign a_only = a & ~b;
  assign out_and = both;
  assign out_or = either;
  assign out_xor = differ;
  assign out_nand = ~both;
  assign out_nor = ~either;
  assign out_xnor = ~differ;
  assign out_anotb = a_only;

endmodule

module ref_block92 (
  input clk,
  input [7:0] d,
  input reset,
  output logic [7:0] q
);

  wire [7:0] next_state;

  assign next_state = reset ? 8'b00110100 : d;

  always_ff @(negedge clk) begin
    q <= next_state;
  end

endmodule

module ref_block93 (
  input  x,
  input  y,
  output z
);

  logic result_val;

  always_comb begin
    case ({x, y})
      2'b10:   result_val = 1'b1;
      default: result_val = 1'b0;
    endcase
  end

  assign z = result_val;

endmodule

module ref_block94 (
  input  logic x3,
  input  logic x2,
  input  logic x1,
  output logic f
);

  logic [2:0] in_vec;
  assign in_vec = {x3, x2, x1};

  always_comb begin
    case (in_vec)
      3'b010, 3'b011, 3'b101, 3'b111: f = 1'b1;
      default:                         f = 1'b0;
    endcase
  end

endmodule

module ref_block95 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  output walk_left,
  output walk_right,
  output aaah
);

  reg facing_r;
  reg dropping;

  wire collide = facing_r ? bump_right : bump_left;

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      facing_r <= 1'b0;
      dropping <= 1'b0;
    end else if (!ground) begin
      dropping <= 1'b1;
    end else if (dropping) begin
      dropping <= 1'b0;
    end else if (collide) begin
      facing_r <= ~facing_r;
    end
  end

  assign walk_left = ~dropping & ~facing_r;
  assign walk_right = ~dropping & facing_r;
  assign aaah = dropping;

endmodule

module ref_block96 (
  input x3,
  input x2,
  input x1,
  output f
);

  wire sel_hi;
  wire sel_lo;

  assign sel_hi = x3 & x1;
  assign sel_lo = ~x3 & x2;
  assign f = sel_hi | sel_lo;

endmodule

module ref_block97 (
  input  a,
  input  b,
  output out_and,
  output out_or,
  output out_xor,
  output out_nand,
  output out_nor,
  output out_xnor,
  output out_anotb
);

  wire [1:0] ab;
  assign ab = {a, b};

  reg and_r, or_r, xor_r, nand_r, nor_r, xnor_r, anotb_r;

  always @* begin
    case (ab)
      2'b00: begin
        and_r   = 1'b0;
        or_r    = 1'b0;
        xor_r   = 1'b0;
        nand_r  = 1'b1;
        nor_r   = 1'b1;
        xnor_r  = 1'b1;
        anotb_r = 1'b0;
      end
      2'b01: begin
        and_r   = 1'b0;
        or_r    = 1'b1;
        xor_r   = 1'b1;
        nand_r  = 1'b1;
        nor_r   = 1'b0;
        xnor_r  = 1'b0;
        anotb_r = 1'b0;
      end
      2'b10: begin
        and_r   = 1'b0;
        or_r    = 1'b1;
        xor_r   = 1'b1;
        nand_r  = 1'b1;
        nor_r   = 1'b0;
        xnor_r  = 1'b0;
        anotb_r = 1'b1;
      end
      2'b11: begin
        and_r   = 1'b1;
        or_r    = 1'b1;
        xor_r   = 1'b0;
        nand_r  = 1'b0;
        nor_r   = 1'b0;
        xnor_r  = 1'b1;
        anotb_r = 1'b0;
      end
    endcase
  end

  assign out_and   = and_r;
  assign out_or    = or_r;
  assign out_xor   = xor_r;
  assign out_nand  = nand_r;
  assign out_nor   = nor_r;
  assign out_xnor  = xnor_r;
  assign out_anotb = anotb_r;

endmodule

module ref_block98 (
  input  [254:0] in,
  output [7:0]   out
);

  wire [7:0] sum_stage0 [0:84];
  wire [7:0] sum_stage1 [0:42];
  wire [7:0] sum_stage2 [0:21];
  wire [7:0] sum_stage3 [0:10];
  wire [7:0] sum_stage4 [0:5];
  wire [7:0] sum_stage5 [0:2];
  wire [7:0] sum_stage6 [0:1];
  wire [7:0] sum_stage7;

  genvar g;
  generate
    for (g = 0; g < 85; g = g + 1) begin : gen0
      assign sum_stage0[g] = {7'b0, in[3*g]} + {7'b0, in[3*g+1]} + {7'b0, in[3*g+2]};
    end
  endgenerate

  generate
    for (g = 0; g < 42; g = g + 1) begin : gen1
      assign sum_stage1[g] = sum_stage0[2*g] + sum_stage0[2*g+1];
    end
    assign sum_stage1[42] = sum_stage0[84];
  endgenerate

  generate
    for (g = 0; g < 21; g = g + 1) begin : gen2
      assign sum_stage2[g] = sum_stage1[2*g] + sum_stage1[2*g+1];
    end
    assign sum_stage2[21] = sum_stage1[42];
  endgenerate

  generate
    for (g = 0; g < 10; g = g + 1) begin : gen3
      assign sum_stage3[g] = sum_stage2[2*g] + sum_stage2[2*g+1];
    end
    assign sum_stage3[10] = sum_stage2[20] + sum_stage2[21];
  endgenerate

  generate
    for (g = 0; g < 5; g = g + 1) begin : gen4
      assign sum_stage4[g] = sum_stage3[2*g] + sum_stage3[2*g+1];
    end
    assign sum_stage4[5] = sum_stage3[10];
  endgenerate

  generate
    for (g = 0; g < 2; g = g + 1) begin : gen5
      assign sum_stage5[g] = sum_stage4[2*g] + sum_stage4[2*g+1];
    end
    assign sum_stage5[2] = sum_stage4[4] + sum_stage4[5];
  endgenerate

  generate
    for (g = 0; g < 1; g = g + 1) begin : gen6
      assign sum_stage6[g] = sum_stage5[2*g] + sum_stage5[2*g+1];
    end
    assign sum_stage6[1] = sum_stage5[2];
  endgenerate

  assign sum_stage7 = sum_stage6[0] + sum_stage6[1];
  assign out = sum_stage7;

endmodule

module ref_block99 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  wire [24:0] lhs;
  wire [24:0] rhs;

  assign lhs = {5{a, b, c, d, e}};
  assign rhs = { {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} };

  assign out = ~(lhs ^ rhs);

endmodule

module ref_block100 (
  input  [15:0] a,
  input  [15:0] b,
  input  [15:0] c,
  input  [15:0] d,
  input  [15:0] e,
  input  [15:0] f,
  input  [15:0] g,
  input  [15:0] h,
  input  [15:0] i,
  input  [3:0]  sel,
  output [15:0] out
);

  wire [15:0] lut [0:15];
  assign lut[4'h0] = a;
  assign lut[4'h1] = b;
  assign lut[4'h2] = c;
  assign lut[4'h3] = d;
  assign lut[4'h4] = e;
  assign lut[4'h5] = f;
  assign lut[4'h6] = g;
  assign lut[4'h7] = h;
  assign lut[4'h8] = i;
  assign lut[4'h9] = 16'hFFFF;
  assign lut[4'hA] = 16'hFFFF;
  assign lut[4'hB] = 16'hFFFF;
  assign lut[4'hC] = 16'hFFFF;
  assign lut[4'hD] = 16'hFFFF;
  assign lut[4'hE] = 16'hFFFF;
  assign lut[4'hF] = 16'hFFFF;

  assign out = lut[sel];

endmodule

module ref_block101 (
  input  logic a,
  input  logic b,
  output logic out_assign,
  output logic out_alwaysblock
);

  assign out_assign = a & b;

  always_comb begin
    out_alwaysblock = a & b;
  end

endmodule

module ref_block102 (
  input [2:0] a,
  output reg [15:0] q
);

  always @(*) begin
    if (a == 3'd0)
      q = 16'h1232;
    else if (a == 3'd1)
      q = 16'haee0;
    else if (a == 3'd2)
      q = 16'h27d4;
    else if (a == 3'd3)
      q = 16'h5a0e;
    else if (a == 3'd4)
      q = 16'h2066;
    else if (a == 3'd5)
      q = 16'h64ce;
    else if (a == 3'd6)
      q = 16'hc526;
    else
      q = 16'h2f19;
  end

endmodule

module ref_block103 (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire ab_term;
  wire cd_term;

  assign ab_term = a && b;
  assign cd_term = c && d;
  assign out = ab_term || cd_term;
  assign out_n = ~out;

endmodule

module ref_block104 (
  input  [2:0] a,
  input  [2:0] b,
  output [2:0] out_or_bitwise,
  output       out_or_logical,
  output [5:0] out_not
);

  wire [2:0] inv_a;
  wire [2:0] inv_b;

  assign inv_a = a ^ 3'b111;
  assign inv_b = b ^ 3'b111;

  assign out_not = {inv_b, inv_a};

  assign out_or_bitwise = ~(inv_a & inv_b);

  assign out_or_logical = (a != 3'b000) | (b != 3'b000);

endmodule

module ref_block105 (
  input  [7:0] in,
  output [7:0] out
);

  assign out[7] = in[0];
  assign out[6] = in[1];
  assign out[5] = in[2];
  assign out[4] = in[3];
  assign out[3] = in[4];
  assign out[2] = in[5];
  assign out[1] = in[6];
  assign out[0] = in[7];

endmodule

module ref_block106 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  always @(negedge clk) begin
    case (reset)
      1'b1: q <= 8'h34;
      1'b0: q <= d;
    endcase
  end

endmodule

module ref_block107 (
  input  [1023:0] in,
  input  [7:0]    sel,
  output [3:0]    out
);

  logic [3:0] mux_result;
  integer     i;

  always_comb begin
    mux_result = 4'b0;
    for (i = 0; i < 256; i = i + 1) begin
      if (sel == i) begin
        mux_result = in[i*4 +: 4];
      end
    end
  end

  assign out = mux_result;

endmodule

module ref_block108 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire bit0_match;
  wire bit1_match;

  assign bit0_match = ~(A[0] ^ B[0]);
  assign bit1_match = ~(A[1] ^ B[1]);

  assign z = bit0_match & bit1_match;

endmodule

module ref_block109 (
  input  logic a,
  input  logic b,
  input  logic cin,
  output logic cout,
  output logic sum
);

  logic [1:0] add_result;

  always_comb begin
    add_result = a + b + cin;
  end

  assign {cout, sum} = add_result;

endmodule

module ref_block110 (
  input  logic clk,
  input  logic a,
  input  logic b,
  output logic q,
  output logic state
);

  logic mem;

  always_ff @(posedge clk) begin
    mem <= (a & b) | (a & mem) | (b & mem);
  end

  assign q     = a ^ b ^ mem;
  assign state = mem;

endmodule

module ref_block111 (
  input x3,
  input x2,
  input x1,
  output f
);

  wire t0, t1, t2, t3;
  assign t0 = ~x3 & x2 & ~x1;
  assign t1 = ~x3 & x2 & x1;
  assign t2 = x3 & ~x2 & x1;
  assign t3 = x3 & x2 & x1;
  assign f  = t0 | t1 | t2 | t3;

endmodule

module ref_block112 (
  input  logic [3:0] in,
  output logic       out_and,
  output logic       out_or,
  output logic       out_xor
);

  logic and_res, or_res, xor_res;

  always_comb begin
    and_res = 1'b1;
    or_res  = 1'b0;
    xor_res = 1'b0;
    for (int i = 0; i < 4; i++) begin
      and_res &= in[i];
      or_res  |= in[i];
      xor_res ^= in[i];
    end
  end

  assign out_and = and_res;
  assign out_or  = or_res;
  assign out_xor = xor_res;

endmodule

module ref_block113 (
  input clk,
  input x,
  output z
);

  logic [2:0] q = 3'b000;
  logic [2:0] nxt;

  always_comb begin
    case (1'b1)
      1'b1: nxt = { q[2] ^ x, x & ~q[1], x | ~q[0] };
    endcase
  end

  always_ff @(posedge clk) begin
    q <= nxt;
  end

  assign z = ~(q[0] | q[1] | q[2]);

endmodule

module ref_block114 (
  input clk,
  input [7:0] d,
  input areset,
  output logic [7:0] q
);

  always_ff @(posedge clk or posedge areset) begin
    q <= areset ? 8'h00 : d;
  end

endmodule

module ref_block115 (
  input  [3:0] in,
  output reg [1:0] pos
);

  always @(*) begin
    if (in[0])
      pos = 2'd0;
    else if (in[1])
      pos = 2'd1;
    else if (in[2])
      pos = 2'd2;
    else if (in[3])
      pos = 2'd3;
    else
      pos = 2'd0;
  end

endmodule

module ref_block116 (
  input [2:0] sel,
  input [3:0] data0,
  input [3:0] data1,
  input [3:0] data2,
  input [3:0] data3,
  input [3:0] data4,
  input [3:0] data5,
  output [3:0] out
);

  wire [3:0] picked;

  assign picked = (sel == 3'd0) ? data0 :
                  (sel == 3'd1) ? data1 :
                  (sel == 3'd2) ? data2 :
                  (sel == 3'd3) ? data3 :
                  (sel == 3'd4) ? data4 :
                  (sel == 3'd5) ? data5 : 4'd0;

  assign out = picked;

endmodule

module ref_block117 (
  input a,
  input b,
  input c,
  output out
);

  wire [2:0] inputs_vec;
  assign inputs_vec = {a, b, c};

  assign out = (inputs_vec != 3'b000);

endmodule

module ref_block118 (
  input clk,
  input in,
  input reset,
  output out
);

  localparam [1:0] S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;

  logic [1:0] cur, nxt;

  always_ff @(posedge clk) begin
    if (reset)
      cur <= S0;
    else
      cur <= nxt;
  end

  always_comb begin
    case (cur)
      S0: nxt = in ? S1 : S0;
      S1: nxt = in ? S1 : S2;
      S2: nxt = in ? S3 : S0;
      default: nxt = in ? S1 : S2;
    endcase
  end

  assign out = (cur == S3);

endmodule

module ref_block119 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  logic [99:0] left_pair;
  logic [99:0] right_pair;
  logic [99:0] wrap_left;

  assign left_pair  = {1'b0, in[98:0] & in[99:1]};
  assign right_pair = {in[98:0] | in[99:1], 1'b0};
  assign wrap_left  = {in[0], in[99:1]};

  assign out_both      = left_pair;
  assign out_any       = right_pair;
  assign out_different = in ^ wrap_left;

endmodule

module ref_block120 (
  input in,
  input [1:0] state,
  output [1:0] next_state,
  output out
);

  wire [1:0] trans [0:3];
  assign trans[0] = in ? 2'b01 : 2'b00;
  assign trans[1] = in ? 2'b01 : 2'b10;
  assign trans[2] = in ? 2'b11 : 2'b00;
  assign trans[3] = in ? 2'b01 : 2'b10;

  assign next_state = trans[state];
  assign out = state[1] & state[0];

endmodule

module ref_block121 (
  input  [254:0] in,
  output [7:0]   out
);

  assign out = in[0]  + in[1]  + in[2]  + in[3]  + in[4]  + in[5]  + in[6]  + in[7]
             + in[8]  + in[9]  + in[10] + in[11] + in[12] + in[13] + in[14] + in[15]
             + in[16] + in[17] + in[18] + in[19] + in[20] + in[21] + in[22] + in[23]
             + in[24] + in[25] + in[26] + in[27] + in[28] + in[29] + in[30] + in[31]
             + in[32] + in[33] + in[34] + in[35] + in[36] + in[37] + in[38] + in[39]
             + in[40] + in[41] + in[42] + in[43] + in[44] + in[45] + in[46] + in[47]
             + in[48] + in[49] + in[50] + in[51] + in[52] + in[53] + in[54] + in[55]
             + in[56] + in[57] + in[58] + in[59] + in[60] + in[61] + in[62] + in[63]
             + in[64] + in[65] + in[66] + in[67] + in[68] + in[69] + in[70] + in[71]
             + in[72] + in[73] + in[74] + in[75] + in[76] + in[77] + in[78] + in[79]
             + in[80] + in[81] + in[82] + in[83] + in[84] + in[85] + in[86] + in[87]
             + in[88] + in[89] + in[90] + in[91] + in[92] + in[93] + in[94] + in[95]
             + in[96] + in[97] + in[98] + in[99] + in[100] + in[101] + in[102] + in[103]
             + in[104] + in[105] + in[106] + in[107] + in[108] + in[109] + in[110] + in[111]
             + in[112] + in[113] + in[114] + in[115] + in[116] + in[117] + in[118] + in[119]
             + in[120] + in[121] + in[122] + in[123] + in[124] + in[125] + in[126] + in[127]
             + in[128] + in[129] + in[130] + in[131] + in[132] + in[133] + in[134] + in[135]
             + in[136] + in[137] + in[138] + in[139] + in[140] + in[141] + in[142] + in[143]
             + in[144] + in[145] + in[146] + in[147] + in[148] + in[149] + in[150] + in[151]
             + in[152] + in[153] + in[154] + in[155] + in[156] + in[157] + in[158] + in[159]
             + in[160] + in[161] + in[162] + in[163] + in[164] + in[165] + in[166] + in[167]
             + in[168] + in[169] + in[170] + in[171] + in[172] + in[173] + in[174] + in[175]
             + in[176] + in[177] + in[178] + in[179] + in[180] + in[181] + in[182] + in[183]
             + in[184] + in[185] + in[186] + in[187] + in[188] + in[189] + in[190] + in[191]
             + in[192] + in[193] + in[194] + in[195] + in[196] + in[197] + in[198] + in[199]
             + in[200] + in[201] + in[202] + in[203] + in[204] + in[205] + in[206] + in[207]
             + in[208] + in[209] + in[210] + in[211] + in[212] + in[213] + in[214] + in[215]
             + in[216] + in[217] + in[218] + in[219] + in[220] + in[221] + in[222] + in[223]
             + in[224] + in[225] + in[226] + in[227] + in[228] + in[229] + in[230] + in[231]
             + in[232] + in[233] + in[234] + in[235] + in[236] + in[237] + in[238] + in[239]
             + in[240] + in[241] + in[242] + in[243] + in[244] + in[245] + in[246] + in[247]
             + in[248] + in[249] + in[250] + in[251] + in[252] + in[253] + in[254];

endmodule

module ref_block122 (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  reg ff_val;
  wire next_ff_val;
  wire out_q;

  assign next_ff_val = (a & b) | (a & ff_val) | (b & ff_val);
  assign out_q = a ^ b ^ ff_val;

  always_ff @(posedge clk) begin
    ff_val <= next_ff_val;
  end

  assign q = out_q;
  assign state = ff_val;

endmodule

module ref_block123 (
  input  [7:0] a,
  input  [7:0] b,
  input  [7:0] c,
  input  [7:0] d,
  output [7:0] min
);

  wire [7:0] ab_min;
  wire [7:0] cd_min;
  wire [7:0] abcd_min;

  assign ab_min    = (a < b) ? a : b;
  assign cd_min    = (c < d) ? c : d;
  assign abcd_min  = (ab_min < cd_min) ? ab_min : cd_min;
  assign min       = abcd_min;

endmodule

module ref_block124 (
  input  [31:0] in,
  output [31:0] out
);

  assign out[7:0]   = in[31:24];
  assign out[15:8]  = in[23:16];
  assign out[23:16] = in[15:8];
  assign out[31:24] = in[7:0];

endmodule

module ref_block125 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire ab_or;
  wire cd_or;

  assign ab_or = a | b;
  assign cd_or = c | d;
  assign q = ab_or & cd_or;

endmodule

module ref_block126 (
  input  logic a,
  input  logic b,
  input  logic c,
  input  logic d,
  output logic out
);

  logic term1, term2, term3, term4;

  assign term1 = ~c & ~b;
  assign term2 = ~d & ~a;
  assign term3 = a & c & d;
  assign term4 = b & c & d;

  assign out = term1 | term2 | term3 | term4;

endmodule

module ref_block127 (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  wire heat_request;
  wire cool_request;
  wire any_hvac_on;

  assign heat_request = mode & too_cold;
  assign cool_request = ~mode & too_hot;
  assign any_hvac_on = heat_request | cool_request;
  assign heater = heat_request;
  assign aircon = cool_request;
  assign fan = any_hvac_on | fan_on;

endmodule

module ref_block128 (
  input clk,
  input in,
  input reset,
  output out
);

  logic [1:0] cur, nxt;

  always_comb begin
    case (cur)
      2'b00: nxt = in ? 2'b01 : 2'b00;
      2'b01: nxt = in ? 2'b01 : 2'b10;
      2'b10: nxt = in ? 2'b11 : 2'b00;
      2'b11: nxt = in ? 2'b01 : 2'b10;
    endcase
  end

  always @(posedge clk) begin
    if (reset)
      cur <= 2'b00;
    else
      cur <= nxt;
  end

  assign out = (cur == 2'b11);

endmodule

module ref_block129 (
  input  logic        clk,
  input  logic        reset,
  input  logic [7:0]  in,
  output logic        done
);

  typedef enum logic [1:0] {
    S_BYTE1 = 2'd0,
    S_BYTE2 = 2'd1,
    S_BYTE3 = 2'd2,
    S_DONE  = 2'd3
  } state_t;

  state_t current_state, next_state;

  always_comb begin
    next_state = current_state;
    case (current_state)
      S_BYTE1: if (in[3]) next_state = S_BYTE2;
      S_BYTE2:            next_state = S_BYTE3;
      S_BYTE3:            next_state = S_DONE;
      S_DONE:  if (in[3]) next_state = S_BYTE2;
               else       next_state = S_BYTE1;
    endcase
  end

  always_ff @(posedge clk) begin
    if (reset)
      current_state <= S_BYTE1;
    else
      current_state <= next_state;
  end

  assign done = (current_state == S_DONE);

endmodule

module ref_block130 (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  logic mem;
  logic nxt;

  always_comb begin
    case ({a, b, mem})
      3'b000: nxt = 1'b0;
      3'b001: nxt = 1'b0;
      3'b010: nxt = 1'b0;
      3'b011: nxt = 1'b1;
      3'b100: nxt = 1'b0;
      3'b101: nxt = 1'b1;
      3'b110: nxt = 1'b1;
      3'b111: nxt = 1'b1;
      default: nxt = 1'b0;
    endcase
  end

  always_ff @(posedge clk) begin
    mem <= nxt;
  end

  assign state = mem;
  assign q = a ^ b ^ mem;

endmodule

module ref_block131 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] next_val;

  assign next_val = q + 4'd1;

  always @(posedge clk) begin
    case (reset)
      1'b1: q <= 4'd0;
      1'b0: q <= next_val;
    endcase
  end

endmodule

module ref_block132 (
  input  [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[3'd0] = 16'h1232;
  assign lut[3'd1] = 16'haee0;
  assign lut[3'd2] = 16'h27d4;
  assign lut[3'd3] = 16'h5a0e;
  assign lut[3'd4] = 16'h2066;
  assign lut[3'd5] = 16'h64ce;
  assign lut[3'd6] = 16'hc526;
  assign lut[3'd7] = 16'h2f19;

  assign q = lut[a];

endmodule

module ref_block133 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  logic xnor_result;

  always_comb begin
    case ({in1, in2})
      2'b00: xnor_result = 1'b1;
      2'b01: xnor_result = 1'b0;
      2'b10: xnor_result = 1'b0;
      2'b11: xnor_result = 1'b1;
    endcase
  end

  assign out = xnor_result ^ in3;

endmodule

module ref_block134 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] pad = {24{in[7]}};
  assign out = {pad, in};

endmodule

module ref_block135 (
  input [31:0] in,
  output [31:0] out
);

  wire [7:0] b0, b1, b2, b3;

  assign b0 = in[7:0];
  assign b1 = in[15:8];
  assign b2 = in[23:16];
  assign b3 = in[31:24];

  assign out[7:0]   = b3;
  assign out[15:8]  = b2;
  assign out[23:16] = b1;
  assign out[31:24] = b0;

endmodule

module ref_block136 (
  input  logic        clk,
  input  logic        areset,
  input  logic [7:0]  d,
  output logic [7:0]  q
);

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      q <= 8'd0;
    else
      q <= d;
  end

endmodule

module ref_block137 (
  input  logic [3:0] in,
  output logic [1:0] pos
);

  always_comb begin
    casez (in)
      4'b???1: pos = 2'd0;
      4'b??10: pos = 2'd1;
      4'b?100: pos = 2'd2;
      4'b1000: pos = 2'd3;
      default: pos = 2'd0;
    endcase
  end

endmodule

module ref_block138 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = in[3] & in[2] & in[1] & in[0];
  assign out_or = in[3] | in[2] | in[1] | in[0];
  assign out_xor = in[3] ^ in[2] ^ in[1] ^ in[0];

endmodule

module ref_block139 (
  input  logic in1,
  input  logic in2,
  input  logic in3,
  output logic out
);

  logic xnor_res;

  assign xnor_res = ~(in1 ^ in2);
  assign out      = xnor_res ^ in3;

endmodule

module ref_block140 (
  input  [7:0] in,
  output [2:0] pos
);

  assign pos = in[0] ? 3'd0 :
               in[1] ? 3'd1 :
               in[2] ? 3'd2 :
               in[3] ? 3'd3 :
               in[4] ? 3'd4 :
               in[5] ? 3'd5 :
               in[6] ? 3'd6 :
               in[7] ? 3'd7 :
               3'd0;

endmodule

module ref_block141 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  always_comb begin
    case (state)
      2'b00: next_state = in ? 2'b01 : 2'b00;
      2'b01: next_state = in ? 2'b01 : 2'b10;
      2'b10: next_state = in ? 2'b11 : 2'b00;
      2'b11: next_state = in ? 2'b01 : 2'b10;
    endcase
  end

  assign out = state[1] & state[0];

endmodule

module ref_block142 (
  input [254:0] in,
  output [7:0] out
);

  wire [7:0] partial_sums [0:255];

  assign partial_sums[0] = 8'd0;

  genvar idx;
  generate
    for (idx = 0; idx < 255; idx = idx + 1) begin : accumulate
      assign partial_sums[idx + 1] = partial_sums[idx] + {7'b0, in[idx]};
    end
  endgenerate

  assign out = partial_sums[255];

endmodule

module ref_block143 (
  input  [254:0] in,
  output logic [7:0] out
);

  integer idx;

  always_comb begin
    out = 8'd0;
    for (idx = 254; idx >= 0; idx = idx - 1) begin
      if (in[idx]) begin
        out = out + 8'd1;
      end
    end
  end

endmodule

module ref_block144 (
  input  logic a,
  input  logic b,
  input  logic c,
  input  logic d,
  output logic out
);

  logic [3:0] sel;

  assign sel = {a, b, c, d};

  always_comb begin
    case (sel)
      4'h0: out = 1'b0;
      4'h1: out = 1'b1;
      4'h2: out = 1'b1;
      4'h3: out = 1'b0;
      4'h4: out = 1'b1;
      4'h5: out = 1'b0;
      4'h6: out = 1'b0;
      4'h7: out = 1'b1;
      4'h8: out = 1'b1;
      4'h9: out = 1'b0;
      4'hA: out = 1'b0;
      4'hB: out = 1'b1;
      4'hC: out = 1'b0;
      4'hD: out = 1'b1;
      4'hE: out = 1'b1;
      4'hF: out = 1'b0;
    endcase
  end

endmodule

module ref_block145 (
  input  [99:0] in,
  output logic [99:0] out_both,
  output logic [99:0] out_any,
  output logic [99:0] out_different
);

  always_comb begin
    for (int i = 0; i < 100; i++) begin
      if (i == 99) begin
        out_both[i] = 1'b0;
        out_different[i] = in[i] ^ in[0];
      end else begin
        out_both[i] = in[i] & in[i+1];
        out_different[i] = in[i] ^ in[i+1];
      end

      if (i == 0) begin
        out_any[i] = 1'b0;
      end else begin
        out_any[i] = in[i] | in[i-1];
      end
    end
  end

endmodule

module ref_block146 (
  input  clk,
  input  load,
  input  [511:0] data,
  output reg [511:0] q
);

  wire [511:0] left  = {1'b0, q[511:1]};
  wire [511:0] right = {q[510:0], 1'b0};
  wire [511:0] step  = (left & (q ^ right)) | (~left & (q | right));

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      default: q <= step;
    endcase
  end

endmodule

module ref_block147 (
  input  logic clk,
  input  logic j,
  input  logic k,
  output logic Q
);

  logic next_Q;

  always_comb begin
    case ({j, k})
      2'b00: next_Q = Q;
      2'b01: next_Q = 1'b0;
      2'b10: next_Q = 1'b1;
      2'b11: next_Q = ~Q;
    endcase
  end

  always_ff @(posedge clk) begin
    Q <= next_Q;
  end

endmodule

module ref_block148 (
  input a,
  input b,
  input c,
  output out
);

  wire term1 = a & ~b & ~c;
  wire term2 = ~a & b & ~c;
  wire term3 = ~a & ~b & c;
  wire term4 = a & b & ~c;
  wire term5 = a & ~b & c;
  wire term6 = ~a & b & c;
  wire term7 = a & b & c;

  assign out = term1 | term2 | term3 | term4 | term5 | term6 | term7;

endmodule

module ref_block149 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire [1:0] result_vec;
  assign result_vec = a + b + cin;
  assign cout = result_vec[1];
  assign sum  = result_vec[0];

endmodule

module ref_block150 (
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

  localparam S_WALK_L = 3'd0;
  localparam S_WALK_R = 3'd1;
  localparam S_FALL_L = 3'd2;
  localparam S_FALL_R = 3'd3;
  localparam S_DIG_L  = 3'd4;
  localparam S_DIG_R  = 3'd5;

  logic [2:0] cur_state;
  logic [2:0] nxt_state;

  always_comb begin
    nxt_state = cur_state;
    case (cur_state)
      S_WALK_L: begin
        if (ground == 1'b0)
          nxt_state = S_FALL_L;
        else if (dig == 1'b1)
          nxt_state = S_DIG_L;
        else if (bump_left == 1'b1)
          nxt_state = S_WALK_R;
      end
      S_WALK_R: begin
        if (ground == 1'b0)
          nxt_state = S_FALL_R;
        else if (dig == 1'b1)
          nxt_state = S_DIG_R;
        else if (bump_right == 1'b1)
          nxt_state = S_WALK_L;
      end
      S_FALL_L: begin
        if (ground == 1'b1)
          nxt_state = S_WALK_L;
      end
      S_FALL_R: begin
        if (ground == 1'b1)
          nxt_state = S_WALK_R;
      end
      S_DIG_L: begin
        if (ground == 1'b0)
          nxt_state = S_FALL_L;
      end
      S_DIG_R: begin
        if (ground == 1'b0)
          nxt_state = S_FALL_R;
      end
      default: nxt_state = S_WALK_L;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      cur_state <= S_WALK_L;
    else
      cur_state <= nxt_state;
  end

  assign walk_left  = (cur_state == S_WALK_L);
  assign walk_right = (cur_state == S_WALK_R);
  assign aaah       = (cur_state == S_FALL_L) || (cur_state == S_FALL_R);
  assign digging    = (cur_state == S_DIG_L)  || (cur_state == S_DIG_R);

endmodule

module ref_block151 (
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

  localparam [2:0] S_WL    = 3'd0,
                   S_WR    = 3'd1,
                   S_FL    = 3'd2,
                   S_FR    = 3'd3,
                   S_DG_L  = 3'd4,
                   S_DG_R  = 3'd5,
                   S_DONE  = 3'd6;

  reg [2:0] cur, nxt;
  reg [4:0] cnt;

  wire falling_now = (cur == S_FL) || (cur == S_FR);

  always @* begin
    case (cur)
      S_WL: nxt = (!ground)        ? S_FL   :
                  (dig)            ? S_DG_L :
                  (bump_left)      ? S_WR   :
                                     S_WL;
      S_WR: nxt = (!ground)        ? S_FR   :
                  (dig)            ? S_DG_R :
                  (bump_right)     ? S_WL   :
                                     S_WR;
      S_FL: nxt = ground ? ((cnt >= 5'd20) ? S_DONE : S_WL) : S_FL;
      S_FR: nxt = ground ? ((cnt >= 5'd20) ? S_DONE : S_WR) : S_FR;
      S_DG_L: nxt = ground ? S_DG_L : S_FL;
      S_DG_R: nxt = ground ? S_DG_R : S_FR;
      default: nxt = S_DONE;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) cur <= S_WL;
    else        cur <= nxt;
  end

  always @(posedge clk) begin
    if (falling_now) begin
      if (cnt < 5'd20) cnt <= cnt + 5'd1;
    end else begin
      cnt <= 5'd0;
    end
  end

  assign walk_left  = (cur == S_WL);
  assign walk_right = (cur == S_WR);
  assign aaah       = falling_now;
  assign digging    = (cur == S_DG_L) || (cur == S_DG_R);

endmodule

module ref_block152 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire eq0 = (A[0] == B[0]);
  wire eq1 = (A[1] == B[1]);
  assign z = eq0 & eq1;

endmodule

module ref_block153 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] left = {1'b0, q[511:1]};
  wire [511:0] right = {q[510:0], 1'b0};
  wire [511:0] center = q;

  wire [511:0] next_q = (center ^ right) | (~left & center);

  always @(posedge clk) begin
    if (load) begin
      q <= data;
    end else begin
      q <= next_q;
    end
  end

endmodule

module ref_block154 (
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

  localparam S_WALK_L = 3'd0, S_WALK_R = 3'd1, S_FALL_L = 3'd2,
             S_FALL_R = 3'd3, S_DIG_L = 3'd4, S_DIG_R = 3'd5,
             S_SPLAT = 3'd6;

  logic [2:0] cur_state, nxt_state;
  logic [4:0] air_time;

  always_comb begin
    nxt_state = cur_state;
    case (cur_state)
      S_WALK_L: begin
        if (!ground) nxt_state = S_FALL_L;
        else if (dig) nxt_state = S_DIG_L;
        else if (bump_left) nxt_state = S_WALK_R;
      end
      S_WALK_R: begin
        if (!ground) nxt_state = S_FALL_R;
        else if (dig) nxt_state = S_DIG_R;
        else if (bump_right) nxt_state = S_WALK_L;
      end
      S_FALL_L: begin
        if (ground) nxt_state = (air_time >= 5'd20) ? S_SPLAT : S_WALK_L;
      end
      S_FALL_R: begin
        if (ground) nxt_state = (air_time >= 5'd20) ? S_SPLAT : S_WALK_R;
      end
      S_DIG_L: begin
        if (!ground) nxt_state = S_FALL_L;
      end
      S_DIG_R: begin
        if (!ground) nxt_state = S_FALL_R;
      end
      S_SPLAT: nxt_state = S_SPLAT;
      default: nxt_state = S_WALK_L;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      cur_state <= S_WALK_L;
      air_time <= 5'd0;
    end else begin
      cur_state <= nxt_state;
      if (cur_state == S_FALL_L || cur_state == S_FALL_R) begin
        if (air_time < 5'd20) air_time <= air_time + 5'd1;
      end else begin
        air_time <= 5'd0;
      end
    end
  end

  assign walk_left = (cur_state == S_WALK_L);
  assign walk_right = (cur_state == S_WALK_R);
  assign aaah = (cur_state == S_FALL_L) || (cur_state == S_FALL_R);
  assign digging = (cur_state == S_DIG_L) || (cur_state == S_DIG_R);

endmodule

module ref_block155 (
  input clk,
  input in,
  input areset,
  output out
);

  localparam S0 = 4'b0001;
  localparam S1 = 4'b0010;
  localparam S2 = 4'b0100;
  localparam S3 = 4'b1000;

  reg [3:0] cur;
  reg [3:0] nxt;

  always @* begin
    case (cur)
      S0: nxt = in ? S1 : S0;
      S1: nxt = in ? S1 : S2;
      S2: nxt = in ? S3 : S0;
      S3: nxt = in ? S1 : S2;
      default: nxt = S0;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S0;
    else
      cur <= nxt;
  end

  assign out = cur[3];

endmodule

module ref_block156 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire parity;
  assign parity = a ^ b ^ c ^ d;
  assign q = ~parity;

endmodule

module ref_block157 (
  input a,
  input b,
  input c,
  input d,
  output out
);

assign out = a ^ b ^ c ^ d;

endmodule

module ref_block158 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire [3:0] sel;
  assign sel = {a, b, c, d};

  assign out = (sel == 4'h1) | (sel == 4'h2) | (sel == 4'h4) | (sel == 4'h7) |
               (sel == 4'h8) | (sel == 4'hd) | (sel == 4'he) | (sel == 4'hb);

endmodule

module ref_block159 (
  input [2:0] in,
  output [1:0] out
);

  wire [1:0] sum;
  assign sum = {1'b0, in[0]} + {1'b0, in[1]} + {1'b0, in[2]};
  assign out = sum;

endmodule

module ref_block160 (
  input clk,
  input x,
  output z
);

  reg qa = 1'b0;
  reg qb = 1'b0;
  reg qc = 1'b0;

  wire na = qa ^ x;
  wire nb = (~qb) & x;
  wire nc = (~qc) | x;

  always @(posedge clk) begin
    qa <= na;
    qb <= nb;
    qc <= nc;
  end

  assign z = ~(qa | qb | qc);

endmodule

module ref_block161 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] next_state;
  assign next_state = reset ? 8'h00 : d;

  always @(posedge clk) begin
    q <= next_state;
  end

endmodule

module ref_block162 (
  input [7:0] in,
  output reg [2:0] pos
);
  always @(*) begin
    if (in[0])
      pos = 3'd0;
    else if (in[1])
      pos = 3'd1;
    else if (in[2])
      pos = 3'd2;
    else if (in[3])
      pos = 3'd3;
    else if (in[4])
      pos = 3'd4;
    else if (in[5])
      pos = 3'd5;
    else if (in[6])
      pos = 3'd6;
    else if (in[7])
      pos = 3'd7;
    else
      pos = 3'd0;
  end
endmodule

module ref_block163 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire p = ~(~a & ~b);
  wire r = ~(~c & ~d);

  assign q = p & r;

endmodule

module ref_block164 (
  input clk,
  input areset,
  input predict_valid,
  input predict_taken,
  output logic [31:0] predict_history,
  input train_mispredicted,
  input train_taken,
  input [31:0] train_history
);

  wire [31:0] nxt_hist;

  assign nxt_hist = train_mispredicted ? {train_history[30:0], train_taken} :
                    predict_valid      ? {predict_history[30:0], predict_taken} :
                                         predict_history;

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      predict_history <= 32'h00000000;
    end else begin
      predict_history <= nxt_hist;
    end
  end

endmodule

module ref_block165 (
  input  [15:0] a,
  input  [15:0] b,
  input  [15:0] c,
  input  [15:0] d,
  input  [15:0] e,
  input  [15:0] f,
  input  [15:0] g,
  input  [15:0] h,
  input  [15:0] i,
  input  [3:0]  sel,
  output logic [15:0] out
);

  assign out = (sel == 4'd0) ? a :
               (sel == 4'd1) ? b :
               (sel == 4'd2) ? c :
               (sel == 4'd3) ? d :
               (sel == 4'd4) ? e :
               (sel == 4'd5) ? f :
               (sel == 4'd6) ? g :
               (sel == 4'd7) ? h :
               (sel == 4'd8) ? i :
               16'hFFFF;

endmodule

module ref_block166 (
  input clk,
  input j,
  input k,
  output reg Q
);

  reg mem;
  wire toggle;

  assign toggle = j & k;

  always @(posedge clk) begin
    if (toggle)
      mem <= ~mem;
    else if (j)
      mem <= 1'b1;
    else if (k)
      mem <= 1'b0;
  end

  always @(*) begin
    Q = mem;
  end

endmodule

module ref_block167 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  output walk_left,
  output walk_right,
  output aaah
);

  localparam STROLL_L = 2'b00;
  localparam STROLL_R = 2'b01;
  localparam PLUMMET_L = 2'b10;
  localparam PLUMMET_R = 2'b11;

  logic [1:0] mode;
  logic [1:0] mode_next;

  always_comb begin
    case (mode)
      STROLL_L: begin
        if (!ground) mode_next = PLUMMET_L;
        else if (bump_left) mode_next = STROLL_R;
        else mode_next = STROLL_L;
      end
      STROLL_R: begin
        if (!ground) mode_next = PLUMMET_R;
        else if (bump_right) mode_next = STROLL_L;
        else mode_next = STROLL_R;
      end
      PLUMMET_L: begin
        if (ground) mode_next = STROLL_L;
        else mode_next = PLUMMET_L;
      end
      PLUMMET_R: begin
        if (ground) mode_next = STROLL_R;
        else mode_next = PLUMMET_R;
      end
      default: mode_next = STROLL_L;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset) mode <= STROLL_L;
    else mode <= mode_next;
  end

  assign walk_left = (mode == STROLL_L);
  assign walk_right = (mode == STROLL_R);
  assign aaah = (mode == PLUMMET_L) || (mode == PLUMMET_R);

endmodule

module ref_block168 (
  input clk,
  input reset,
  output reg [3:0] q
);

  always @(posedge clk) begin
    case (reset)
      1'b1: q <= 4'd0;
      1'b0: q <= q + 4'd1;
    endcase
  end

endmodule

module ref_block169 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire a, b, c, d;
  assign a = in[3];
  assign b = in[2];
  assign c = in[1];
  assign d = in[0];

  assign out_and = a & b & c & d;
  assign out_or  = a | b | c | d;
  assign out_xor = a ^ b ^ c ^ d;

endmodule

module ref_block170 (
  input  logic [1023:0] in,
  input  logic [7:0]    sel,
  output logic [3:0]    out
);

  logic [3:0] mux_data [0:255];

  genvar i;
  generate
    for (i = 0; i < 256; i++) begin : gen_mux
      assign mux_data[i] = in[i*4 +: 4];
    end
  endgenerate

  assign out = mux_data[sel];

endmodule

module ref_block171 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire [1:0] total;
  assign total = {1'b0, a} + {1'b0, b} + {1'b0, cin};
  assign sum = total[0];
  assign cout = total[1];

endmodule

module ref_block172 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] shifted_left;
  wire [511:0] shifted_right;
  wire [511:0] next_state;

  assign shifted_left  = {q[510:0], 1'b0};
  assign shifted_right = {1'b0, q[511:1]};
  assign next_state    = shifted_left ^ shifted_right;

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      1'b0: q <= next_state;
    endcase
  end

endmodule

module ref_block173 (
  input  logic [2:0] sel,
  input  logic [3:0] data0,
  input  logic [3:0] data1,
  input  logic [3:0] data2,
  input  logic [3:0] data3,
  input  logic [3:0] data4,
  input  logic [3:0] data5,
  output logic [3:0] out
);

  logic [3:0] mux_data [0:5];

  assign mux_data[0] = data0;
  assign mux_data[1] = data1;
  assign mux_data[2] = data2;
  assign mux_data[3] = data3;
  assign mux_data[4] = data4;
  assign mux_data[5] = data5;

  always_comb begin
    if (sel < 3'd6)
      out = mux_data[sel];
    else
      out = 4'd0;
  end

endmodule

module ref_block174 (
  input  logic clk,
  input  logic a,
  input  logic b,
  output logic out_assign,
  output logic out_always_comb,
  output logic out_always_ff
);

  logic xor_result;

  assign xor_result = a ^ b;
  assign out_assign = xor_result;

  always_comb begin
    out_always_comb = xor_result;
  end

  always_ff @(posedge clk) begin
    out_always_ff <= xor_result;
  end

endmodule

module ref_block175 (
  input  [1023:0] in,
  input  [7:0]    sel,
  output [3:0]    out
);

  wire [11:0] idx;
  assign idx = {sel, 2'b00};

  wire [3:0] slice0, slice1, slice2, slice3, slice4, slice5, slice6, slice7;
  wire [3:0] slice8, slice9, slice10, slice11, slice12, slice13, slice14, slice15;
  wire [3:0] slice16, slice17, slice18, slice19, slice20, slice21, slice22, slice23;
  wire [3:0] slice24, slice25, slice26, slice27, slice28, slice29, slice30, slice31;
  wire [3:0] slice32, slice33, slice34, slice35, slice36, slice37, slice38, slice39;
  wire [3:0] slice40, slice41, slice42, slice43, slice44, slice45, slice46, slice47;
  wire [3:0] slice48, slice49, slice50, slice51, slice52, slice53, slice54, slice55;
  wire [3:0] slice56, slice57, slice58, slice59, slice60, slice61, slice62, slice63;
  wire [3:0] slice64, slice65, slice66, slice67, slice68, slice69, slice70, slice71;
  wire [3:0] slice72, slice73, slice74, slice75, slice76, slice77, slice78, slice79;
  wire [3:0] slice80, slice81, slice82, slice83, slice84, slice85, slice86, slice87;
  wire [3:0] slice88, slice89, slice90, slice91, slice92, slice93, slice94, slice95;
  wire [3:0] slice96, slice97, slice98, slice99, slice100, slice101, slice102, slice103;
  wire [3:0] slice104, slice105, slice106, slice107, slice108, slice109, slice110, slice111;
  wire [3:0] slice112, slice113, slice114, slice115, slice116, slice117, slice118, slice119;
  wire [3:0] slice120, slice121, slice122, slice123, slice124, slice125, slice126, slice127;
  wire [3:0] slice128, slice129, slice130, slice131, slice132, slice133, slice134, slice135;
  wire [3:0] slice136, slice137, slice138, slice139, slice140, slice141, slice142, slice143;
  wire [3:0] slice144, slice145, slice146, slice147, slice148, slice149, slice150, slice151;
  wire [3:0] slice152, slice153, slice154, slice155, slice156, slice157, slice158, slice159;
  wire [3:0] slice160, slice161, slice162, slice163, slice164, slice165, slice166, slice167;
  wire [3:0] slice168, slice169, slice170, slice171, slice172, slice173, slice174, slice175;
  wire [3:0] slice176, slice177, slice178, slice179, slice180, slice181, slice182, slice183;
  wire [3:0] slice184, slice185, slice186, slice187, slice188, slice189, slice190, slice191;
  wire [3:0] slice192, slice193, slice194, slice195, slice196, slice197, slice198, slice199;
  wire [3:0] slice200, slice201, slice202, slice203, slice204, slice205, slice206, slice207;
  wire [3:0] slice208, slice209, slice210, slice211, slice212, slice213, slice214, slice215;
  wire [3:0] slice216, slice217, slice218, slice219, slice220, slice221, slice222, slice223;
  wire [3:0] slice224, slice225, slice226, slice227, slice228, slice229, slice230, slice231;
  wire [3:0] slice232, slice233, slice234, slice235, slice236, slice237, slice238, slice239;
  wire [3:0] slice240, slice241, slice242, slice243, slice244, slice245, slice246, slice247;
  wire [3:0] slice248, slice249, slice250, slice251, slice252, slice253, slice254, slice255;

  assign slice0   = in[3:0];
  assign slice1   = in[7:4];
  assign slice2   = in[11:8];
  assign slice3   = in[15:12];
  assign slice4   = in[19:16];
  assign slice5   = in[23:20];
  assign slice6   = in[27:24];
  assign slice7   = in[31:28];
  assign slice8   = in[35:32];
  assign slice9   = in[39:36];
  assign slice10  = in[43:40];
  assign slice11  = in[47:44];
  assign slice12  = in[51:48];
  assign slice13  = in[55:52];
  assign slice14  = in[59:56];
  assign slice15  = in[63:60];
  assign slice16  = in[67:64];
  assign slice17  = in[71:68];
  assign slice18  = in[75:72];
  assign slice19  = in[79:76];
  assign slice20  = in[83:80];
  assign slice21  = in[87:84];
  assign slice22  = in[91:88];
  assign slice23  = in[95:92];
  assign slice24  = in[99:96];
  assign slice25  = in[103:100];
  assign slice26  = in[107:104];
  assign slice27  = in[111:108];
  assign slice28  = in[115:112];
  assign slice29  = in[119:116];
  assign slice30  = in[123:120];
  assign slice31  = in[127:124];
  assign slice32  = in[131:128];
  assign slice33  = in[135:132];
  assign slice34  = in[139:136];
  assign slice35  = in[143:140];
  assign slice36  = in[147:144];
  assign slice37  = in[151:148];
  assign slice38  = in[155:152];
  assign slice39  = in[159:156];
  assign slice40  = in[163:160];
  assign slice41  = in[167:164];
  assign slice42  = in[171:168];
  assign slice43  = in[175:172];
  assign slice44  = in[179:176];
  assign slice45  = in[183:180];
  assign slice46  = in[187:184];
  assign slice47  = in[191:188];
  assign slice48  = in[195:192];
  assign slice49  = in[199:196];
  assign slice50  = in[203:200];
  assign slice51  = in[207:204];
  assign slice52  = in[211:208];
  assign slice53  = in[215:212];
  assign slice54  = in[219:216];
  assign slice55  = in[223:220];
  assign slice56  = in[227:224];
  assign slice57  = in[231:228];
  assign slice58  = in[235:232];
  assign slice59  = in[239:236];
  assign slice60  = in[243:240];
  assign slice61  = in[247:244];
  assign slice62  = in[251:248];
  assign slice63  = in[255:252];
  assign slice64  = in[259:256];
  assign slice65  = in[263:260];
  assign slice66  = in[267:264];
  assign slice67  = in[271:268];
  assign slice68  = in[275:272];
  assign slice69  = in[279:276];
  assign slice70  = in[283:280];
  assign slice71  = in[287:284];
  assign slice72  = in[291:288];
  assign slice73  = in[295:292];
  assign slice74  = in[299:296];
  assign slice75  = in[303:300];
  assign slice76  = in[307:304];
  assign slice77  = in[311:308];
  assign slice78  = in[315:312];
  assign slice79  = in[319:316];
  assign slice80  = in[323:320];
  assign slice81  = in[327:324];
  assign slice82  = in[331:328];
  assign slice83  = in[335:332];
  assign slice84  = in[339:336];
  assign slice85  = in[343:340];
  assign slice86  = in[347:344];
  assign slice87  = in[351:348];
  assign slice88  = in[355:352];
  assign slice89  = in[359:356];
  assign slice90  = in[363:360];
  assign slice91  = in[367:364];
  assign slice92  = in[371:368];
  assign slice93  = in[375:372];
  assign slice94  = in[379:376];
  assign slice95  = in[383:380];
  assign slice96  = in[387:384];
  assign slice97  = in[391:388];
  assign slice98  = in[395:392];
  assign slice99  = in[399:396];
  assign slice100 = in[403:400];
  assign slice101 = in[407:404];
  assign slice102 = in[411:408];
  assign slice103 = in[415:412];
  assign slice104 = in[419:416];
  assign slice105 = in[423:420];
  assign slice106 = in[427:424];
  assign slice107 = in[431:428];
  assign slice108 = in[435:432];
  assign slice109 = in[439:436];
  assign slice110 = in[443:440];
  assign slice111 = in[447:444];
  assign slice112 = in[451:448];
  assign slice113 = in[455:452];
  assign slice114 = in[459:456];
  assign slice115 = in[463:460];
  assign slice116 = in[467:464];
  assign slice117 = in[471:468];
  assign slice118 = in[475:472];
  assign slice119 = in[479:476];
  assign slice120 = in[483:480];
  assign slice121 = in[487:484];
  assign slice122 = in[491:488];
  assign slice123 = in[495:492];
  assign slice124 = in[499:496];
  assign slice125 = in[503:500];
  assign slice126 = in[507:504];
  assign slice127 = in[511:508];
  assign slice128 = in[515:512];
  assign slice129 = in[519:516];
  assign slice130 = in[523:520];
  assign slice131 = in[527:524];
  assign slice132 = in[531:528];
  assign slice133 = in[535:532];
  assign slice134 = in[539:536];
  assign slice135 = in[543:540];
  assign slice136 = in[547:544];
  assign slice137 = in[551:548];
  assign slice138 = in[555:552];
  assign slice139 = in[559:556];
  assign slice140 = in[563:560];
  assign slice141 = in[567:564];
  assign slice142 = in[571:568];
  assign slice143 = in[575:572];
  assign slice144 = in[579:576];
  assign slice145 = in[583:580];
  assign slice146 = in[587:584];
  assign slice147 = in[591:588];
  assign slice148 = in[595:592];
  assign slice149 = in[599:596];
  assign slice150 = in[603:600];
  assign slice151 = in[607:604];
  assign slice152 = in[611:608];
  assign slice153 = in[615:612];
  assign slice154 = in[619:616];
  assign slice155 = in[623:620];
  assign slice156 = in[627:624];
  assign slice157 = in[631:628];
  assign slice158 = in[635:632];
  assign slice159 = in[639:636];
  assign slice160 = in[643:640];
  assign slice161 = in[647:644];
  assign slice162 = in[651:648];
  assign slice163 = in[655:652];
  assign slice164 = in[659:656];
  assign slice165 = in[663:660];
  assign slice166 = in[667:664];
  assign slice167 = in[671:668];
  assign slice168 = in[675:672];
  assign slice169 = in[679:676];
  assign slice170 = in[683:680];
  assign slice171 = in[687:684];
  assign slice172 = in[691:688];
  assign slice173 = in[695:692];
  assign slice174 = in[699:696];
  assign slice175 = in[703:700];
  assign slice176 = in[707:704];
  assign slice177 = in[711:708];
  assign slice178 = in[715:712];
  assign slice179 = in[719:716];
  assign slice180 = in[723:720];
  assign slice181 = in[727:724];
  assign slice182 = in[731:728];
  assign slice183 = in[735:732];
  assign slice184 = in[739:736];
  assign slice185 = in[743:740];
  assign slice186 = in[747:744];
  assign slice187 = in[751:748];
  assign slice188 = in[755:752];
  assign slice189 = in[759:756];
  assign slice190 = in[763:760];
  assign slice191 = in[767:764];
  assign slice192 = in[771:768];
  assign slice193 = in[775:772];
  assign slice194 = in[779:776];
  assign slice195 = in[783:780];
  assign slice196 = in[787:784];
  assign slice197 = in[791:788];
  assign slice198 = in[795:792];
  assign slice199 = in[799:796];
  assign slice200 = in[803:800];
  assign slice201 = in[807:804];
  assign slice202 = in[811:808];
  assign slice203 = in[815:812];
  assign slice204 = in[819:816];
  assign slice205 = in[823:820];
  assign slice206 = in[827:824];
  assign slice207 = in[831:828];
  assign slice208 = in[835:832];
  assign slice209 = in[839:836];
  assign slice210 = in[843:840];
  assign slice211 = in[847:844];
  assign slice212 = in[851:848];
  assign slice213 = in[855:852];
  assign slice214 = in[859:856];
  assign slice215 = in[863:860];
  assign slice216 = in[867:864];
  assign slice217 = in[871:868];
  assign slice218 = in[875:872];
  assign slice219 = in[879:876];
  assign slice220 = in[883:880];
  assign slice221 = in[887:884];
  assign slice222 = in[891:888];
  assign slice223 = in[895:892];
  assign slice224 = in[899:896];
  assign slice225 = in[903:900];
  assign slice226 = in[907:904];
  assign slice227 = in[911:908];
  assign slice228 = in[915:912];
  assign slice229 = in[919:916];
  assign slice230 = in[923:920];
  assign slice231 = in[927:924];
  assign slice232 = in[931:928];
  assign slice233 = in[935:932];
  assign slice234 = in[939:936];
  assign slice235 = in[943:940];
  assign slice236 = in[947:944];
  assign slice237 = in[951:948];
  assign slice238 = in[955:952];
  assign slice239 = in[959:956];
  assign slice240 = in[963:960];
  assign slice241 = in[967:964];
  assign slice242 = in[971:968];
  assign slice243 = in[975:972];
  assign slice244 = in[979:976];
  assign slice245 = in[983:980];
  assign slice246 = in[987:984];
  assign slice247 = in[991:988];
  assign slice248 = in[995:992];
  assign slice249 = in[999:996];
  assign slice250 = in[1003:1000];
  assign slice251 = in[1007:1004];
  assign slice252 = in[1011:1008];
  assign slice253 = in[1015:1012];
  assign slice254 = in[1019:1016];
  assign slice255 = in[1023:1020];

  reg [3:0] picked;
  always @* begin
    case (sel)
      8'd0:   picked = slice0;
      8'd1:   picked = slice1;
      8'd2:   picked = slice2;
      8'd3:   picked = slice3;
      8'd4:   picked = slice4;
      8'd5:   picked = slice5;
      8'd6:   picked = slice6;
      8'd7:   picked = slice7;
      8'd8:   picked = slice8;
      8'd9:   picked = slice9;
      8'd10:  picked = slice10;
      8'd11:  picked = slice11;
      8'd12:  picked = slice12;
      8'd13:  picked = slice13;
      8'd14:  picked = slice14;
      8'd15:  picked = slice15;
      8'd16:  picked = slice16;
      8'd17:  picked = slice17;
      8'd18:  picked = slice18;
      8'd19:  picked = slice19;
      8'd20:  picked = slice20;
      8'd21:  picked = slice21;
      8'd22:  picked = slice22;
      8'd23:  picked = slice23;
      8'd24:  picked = slice24;
      8'd25:  picked = slice25;
      8'd26:  picked = slice26;
      8'd27:  picked = slice27;
      8'd28:  picked = slice28;
      8'd29:  picked = slice29;
      8'd30:  picked = slice30;
      8'd31:  picked = slice31;
      8'd32:  picked = slice32;
      8'd33:  picked = slice33;
      8'd34:  picked = slice34;
      8'd35:  picked = slice35;
      8'd36:  picked = slice36;
      8'd37:  picked = slice37;
      8'd38:  picked = slice38;
      8'd39:  picked = slice39;
      8'd40:  picked = slice40;
      8'd41:  picked = slice41;
      8'd42:  picked = slice42;
      8'd43:  picked = slice43;
      8'd44:  picked = slice44;
      8'd45:  picked = slice45;
      8'd46:  picked = slice46;
      8'd47:  picked = slice47;
      8'd48:  picked = slice48;
      8'd49:  picked = slice49;
      8'd50:  picked = slice50;
      8'd51:  picked = slice51;
      8'd52:  picked = slice52;
      8'd53:  picked = slice53;
      8'd54:  picked = slice54;
      8'd55:  picked = slice55;
      8'd56:  picked = slice56;
      8'd57:  picked = slice57;
      8'd58:  picked = slice58;
      8'd59:  picked = slice59;
      8'd60:  picked = slice60;
      8'd61:  picked = slice61;
      8'd62:  picked = slice62;
      8'd63:  picked = slice63;
      8'd64:  picked = slice64;
      8'd65:  picked = slice65;
      8'd66:  picked = slice66;
      8'd67:  picked = slice67;
      8'd68:  picked = slice68;
      8'd69:  picked = slice69;
      8'd70:  picked = slice70;
      8'd71:  picked = slice71;
      8'd72:  picked = slice72;
      8'd73:  picked = slice73;
      8'd74:  picked = slice74;
      8'd75:  picked = slice75;
      8'd76:  picked = slice76;
      8'd77:  picked = slice77;
      8'd78:  picked = slice78;
      8'd79:  picked = slice79;
      8'd80:  picked = slice80;
      8'd81:  picked = slice81;
      8'd82:  picked = slice82;
      8'd83:  picked = slice83;
      8'd84:  picked = slice84;
      8'd85:  picked = slice85;
      8'd86:  picked = slice86;
      8'd87:  picked = slice87;
      8'd88:  picked = slice88;
      8'd89:  picked = slice89;
      8'd90:  picked = slice90;
      8'd91:  picked = slice91;
      8'd92:  picked = slice92;
      8'd93:  picked = slice93;
      8'd94:  picked = slice94;
      8'd95:  picked = slice95;
      8'd96:  picked = slice96;
      8'd97:  picked = slice97;
      8'd98:  picked = slice98;
      8'd99:  picked = slice99;
      8'd100: picked = slice100;
      8'd101: picked = slice101;
      8'd102: picked = slice102;
      8'd103: picked = slice103;
      8'd104: picked = slice104;
      8'd105: picked = slice105;
      8'd106: picked = slice106;
      8'd107: picked = slice107;
      8'd108: picked = slice108;
      8'd109: picked = slice109;
      8'd110: picked = slice110;
      8'd111: picked = slice111;
      8'd112: picked = slice112;
      8'd113: picked = slice113;
      8'd114: picked = slice114;
      8'd115: picked = slice115;
      8'd116: picked = slice116;
      8'd117: picked = slice117;
      8'd118: picked = slice118;
      8'd119: picked = slice119;
      8'd120: picked = slice120;
      8'd121: picked = slice121;
      8'd122: picked = slice122;
      8'd123: picked = slice123;
      8'd124: picked = slice124;
      8'd125: picked = slice125;
      8'd126: picked = slice126;
      8'd127: picked = slice127;
      8'd128: picked = slice128;
      8'd129: picked = slice129;
      8'd130: picked = slice130;
      8'd131: picked = slice131;
      8'd132: picked = slice132;
      8'd133: picked = slice133;
      8'd134: picked = slice134;
      8'd135: picked = slice135;
      8'd136: picked = slice136;
      8'd137: picked = slice137;
      8'd138: picked = slice138;
      8'd139: picked = slice139;
      8'd140: picked = slice140;
      8'd141: picked = slice141;
      8'd142: picked = slice142;
      8'd143: picked = slice143;
      8'd144: picked = slice144;
      8'd145: picked = slice145;
      8'd146: picked = slice146;
      8'd147: picked = slice147;
      8'd148: picked = slice148;
      8'd149: picked = slice149;
      8'd150: picked = slice150;
      8'd151: picked = slice151;
      8'd152: picked = slice152;
      8'd153: picked = slice153;
      8'd154: picked = slice154;
      8'd155: picked = slice155;
      8'd156: picked = slice156;
      8'd157: picked = slice157;
      8'd158: picked = slice158;
      8'd159: picked = slice159;
      8'd160: picked = slice160;
      8'd161: picked = slice161;
      8'd162: picked = slice162;
      8'd163: picked = slice163;
      8'd164: picked = slice164;
      8'd165: picked = slice165;
      8'd166: picked = slice166;
      8'd167: picked = slice167;
      8'd168: picked = slice168;
      8'd169: picked = slice169;
      8'd170: picked = slice170;
      8'd171: picked = slice171;
      8'd172: picked = slice172;
      8'd173: picked = slice173;
      8'd174: picked = slice174;
      8'd175: picked = slice175;
      8'd176: picked = slice176;
      8'd177: picked = slice177;
      8'd178: picked = slice178;
      8'd179: picked = slice179;
      8'd180: picked = slice180;
      8'd181: picked = slice181;
      8'd182: picked = slice182;
      8'd183: picked = slice183;
      8'd184: picked = slice184;
      8'd185: picked = slice185;
      8'd186: picked = slice186;
      8'd187: picked = slice187;
      8'd188: picked = slice188;
      8'd189: picked = slice189;
      8'd190: picked = slice190;
      8'd191: picked = slice191;
      8'd192: picked = slice192;
      8'd193: picked = slice193;
      8'd194: picked = slice194;
      8'd195: picked = slice195;
      8'd196: picked = slice196;
      8'd197: picked = slice197;
      8'd198: picked = slice198;
      8'd199: picked = slice199;
      8'd200: picked = slice200;
      8'd201: picked = slice201;
      8'd202: picked = slice202;
      8'd203: picked = slice203;
      8'd204: picked = slice204;
      8'd205: picked = slice205;
      8'd206: picked = slice206;
      8'd207: picked = slice207;
      8'd208: picked = slice208;
      8'd209: picked = slice209;
      8'd210: picked = slice210;
      8'd211: picked = slice211;
      8'd212: picked = slice212;
      8'd213: picked = slice213;
      8'd214: picked = slice214;
      8'd215: picked = slice215;
      8'd216: picked = slice216;
      8'd217: picked = slice217;
      8'd218: picked = slice218;
      8'd219: picked = slice219;
      8'd220: picked = slice220;
      8'd221: picked = slice221;
      8'd222: picked = slice222;
      8'd223: picked = slice223;
      8'd224: picked = slice224;
      8'd225: picked = slice225;
      8'd226: picked = slice226;
      8'd227: picked = slice227;
      8'd228: picked = slice228;
      8'd229: picked = slice229;
      8'd230: picked = slice230;
      8'd231: picked = slice231;
      8'd232: picked = slice232;
      8'd233: picked = slice233;
      8'd234: picked = slice234;
      8'd235: picked = slice235;
      8'd236: picked = slice236;
      8'd237: picked = slice237;
      8'd238: picked = slice238;
      8'd239: picked = slice239;
      8'd240: picked = slice240;
      8'd241: picked = slice241;
      8'd242: picked = slice242;
      8'd243: picked = slice243;
      8'd244: picked = slice244;
      8'd245: picked = slice245;
      8'd246: picked = slice246;
      8'd247: picked = slice247;
      8'd248: picked = slice248;
      8'd249: picked = slice249;
      8'd250: picked = slice250;
      8'd251: picked = slice251;
      8'd252: picked = slice252;
      8'd253: picked = slice253;
      8'd254: picked = slice254;
      default: picked = slice255;
    endcase
  end

  assign out = picked;

endmodule

module ref_block176 (
  input a,
  input b,
  input c,
  output out
);

  wire n1 = a | b;
  wire n2 = n1 | c;
  assign out = n2;

endmodule

module ref_block177 (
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

  localparam [2:0] S_WALK_L = 3'd0;
  localparam [2:0] S_WALK_R = 3'd1;
  localparam [2:0] S_DROP_L = 3'd2;
  localparam [2:0] S_DROP_R = 3'd3;
  localparam [2:0] S_TUNN_L = 3'd4;
  localparam [2:0] S_TUNN_R = 3'd5;

  reg [2:0] cur;
  reg [2:0] nxt;

  always_comb begin
    case (cur)
      S_WALK_L: begin
        if (ground == 1'b0)
          nxt = S_DROP_L;
        else if (dig == 1'b1)
          nxt = S_TUNN_L;
        else if (bump_left == 1'b1)
          nxt = S_WALK_R;
        else
          nxt = S_WALK_L;
      end
      S_WALK_R: begin
        if (ground == 1'b0)
          nxt = S_DROP_R;
        else if (dig == 1'b1)
          nxt = S_TUNN_R;
        else if (bump_right == 1'b1)
          nxt = S_WALK_L;
        else
          nxt = S_WALK_R;
      end
      S_DROP_L: begin
        if (ground == 1'b1)
          nxt = S_WALK_L;
        else
          nxt = S_DROP_L;
      end
      S_DROP_R: begin
        if (ground == 1'b1)
          nxt = S_WALK_R;
        else
          nxt = S_DROP_R;
      end
      S_TUNN_L: begin
        if (ground == 1'b1)
          nxt = S_TUNN_L;
        else
          nxt = S_DROP_L;
      end
      S_TUNN_R: begin
        if (ground == 1'b1)
          nxt = S_TUNN_R;
        else
          nxt = S_DROP_R;
      end
      default: nxt = S_WALK_L;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S_WALK_L;
    else
      cur <= nxt;
  end

  assign walk_left  = (cur == S_WALK_L);
  assign walk_right = (cur == S_WALK_R);
  assign aaah       = (cur == S_DROP_L) | (cur == S_DROP_R);
  assign digging    = (cur == S_TUNN_L) | (cur == S_TUNN_R);

endmodule

module ref_block178 (
  input x,
  input y,
  output z
);

  wire a, b;
  assign a = x & ~y;
  assign b = ~x & y;
  assign z = a | (b & x);

endmodule

module ref_block179 (
  input  in1,
  input  in2,
  input  in3,
  output logic out
);

  wire xnor_result;
  assign xnor_result = in1 == in2;
  assign out = xnor_result ^ in3;

endmodule

module ref_block180 (
  input clk,
  input in,
  input areset,
  output out
);

  localparam [1:0] S_A = 2'b00, S_B = 2'b11, S_C = 2'b01, S_D = 2'b10;
  reg [1:0] cur, nxt;

  always @(*) begin
    case (cur)
      S_A: nxt = in ? S_B : S_A;
      S_B: nxt = in ? S_B : S_C;
      S_C: nxt = in ? S_D : S_A;
      S_D: nxt = in ? S_B : S_C;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S_A;
    else
      cur <= nxt;
  end

  assign out = (cur == S_D);

endmodule

module ref_block181 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = in[0] & in[1] & in[2] & in[3];
  assign out_or  = in[0] | in[1] | in[2] | in[3];
  assign out_xor = in[0] ^ in[1] ^ in[2] ^ in[3];

endmodule

module ref_block182 (
  input [3:0] x,
  output logic f
);

  assign f = (~x[3] & ~x[1])
           | (~x[3] & x[2] & x[1] & ~x[0])
           | ( x[3] & x[2] & ~x[1] & ~x[0])
           | ( x[3] & x[2] & x[1]);

endmodule

module ref_block183 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  localparam S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;
  logic [1:0] cur, nxt;

  always_comb begin
    case (cur)
      S0: nxt = in[3] ? S1 : S0;
      S1: nxt = S2;
      S2: nxt = S3;
      default: nxt = in[3] ? S1 : S0;
    endcase
  end

  always_ff @(posedge clk) begin
    if (reset)
      cur <= S0;
    else
      cur <= nxt;
  end

  assign done = (cur == S3);

endmodule

module ref_block184 (
  input  x,
  input  y,
  output z
);

  wire xor_out;
  wire and_out;

  assign xor_out = x ^ y;
  assign and_out = xor_out & x;
  assign z       = and_out;

endmodule

module ref_block185 (
  input  [2:0] a,
  input  [2:0] b,
  output [2:0] out_or_bitwise,
  output       out_or_logical,
  output [5:0] out_not
);

  wire [2:0] inv_a;
  wire [2:0] inv_b;
  wire [2:0] bw_or;
  wire       lg_or;

  assign inv_a[0] = ~a[0];
  assign inv_a[1] = ~a[1];
  assign inv_a[2] = ~a[2];

  assign inv_b[0] = ~b[0];
  assign inv_b[1] = ~b[1];
  assign inv_b[2] = ~b[2];

  assign bw_or = a | b;

  assign lg_or = a[0] | b[0] | a[1] | b[1] | a[2] | b[2];

  assign out_or_bitwise = bw_or;
  assign out_or_logical = lg_or;
  assign out_not        = {inv_b, inv_a};

endmodule

module ref_block186 (
  input a,
  input b,
  input c,
  output out
);

  wire w1 = ~a;
  wire w2 = b | c;
  wire w3 = ~(w1 & ~w2);

  assign out = w3;

endmodule

module ref_block187 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire diff;
  assign diff = (a & ~b) | (~a & b);
  assign out_assign = diff;

  always @(*) begin
    case ({a, b})
      2'b00: out_always_comb = 1'b0;
      2'b01: out_always_comb = 1'b1;
      2'b10: out_always_comb = 1'b1;
      default: out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule

module ref_block188 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] left_neighbor;
  wire [511:0] right_neighbor;
  wire [511:0] next_state;

  assign left_neighbor = {1'b0, q[511:1]};
  assign right_neighbor = {q[510:0], 1'b0};
  assign next_state = left_neighbor ^ right_neighbor;

  always_ff @(posedge clk) begin
    q <= load ? data : next_state;
  end

endmodule

module ref_block189 (
  input  logic [7:0]  in,
  output logic [31:0] out
);

  logic sign_bit;
  logic [23:0] extension;

  assign sign_bit = in[7];
  assign extension = {24{sign_bit}};
  assign out = {extension, in};

endmodule

module ref_block190 (
  input  [2:0] in,
  output [1:0] out
);

  wire b0;
  wire b1;
  wire b2;

  assign b0 = in[0];
  assign b1 = in[1];
  assign b2 = in[2];

  assign out[0] = b0 ^ b1 ^ b2;
  assign out[1] = (b0 & b1) | (b1 & b2) | (b0 & b2);

endmodule

module ref_block191 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire [3:0] vec;
  wire t1, t2, f;
  assign vec = {a, b, c, d};
  assign t1 = vec[0] ^ vec[1];
  assign t2 = vec[2] ^ vec[3];
  assign f = t1 ^ t2;
  assign q = ~f;

endmodule

module ref_block192 (
  input  a,
  input  b,
  input  cin,
  output cout,
  output sum
);

  wire axorb;

  assign axorb = a ^ b;
  assign sum = axorb ^ cin;
  assign cout = (a & b) | (axorb & cin);

endmodule

module ref_block193 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] wide = a + b;
  wire [7:0] low = wide[7:0];
  wire [7:0] high = wide[8:1];

  assign s = low;
  assign overflow = (a[7] == b[7]) && (high[7] != low[7]);

endmodule

module ref_block194 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  logic [99:0] sig;
  logic [99:0] acc_and;
  logic [99:0] acc_or;
  logic [99:0] acc_xor;

  assign sig = in;

  always_comb begin
    acc_and = 1'b1;
    acc_or  = 1'b0;
    acc_xor = 1'b0;
    for (int i = 0; i < 100; i = i + 1) begin
      acc_and = acc_and & sig[i];
      acc_or  = acc_or  | sig[i];
      acc_xor = acc_xor ^ sig[i];
    end
  end

  assign out_and = acc_and;
  assign out_or  = acc_or;
  assign out_xor = acc_xor;

endmodule

module ref_block195 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    case ({j, k})
      2'b00: Q <= Q;
      2'b01: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase

endmodule

module ref_block196 (
  input  logic [31:0] in,
  output logic [31:0] out
);

  logic [7:0] byte0, byte1, byte2, byte3;

  assign byte0 = in[7:0];
  assign byte1 = in[15:8];
  assign byte2 = in[23:16];
  assign byte3 = in[31:24];

  assign out = {byte0, byte1, byte2, byte3};

endmodule

module ref_block197 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire xor_ab;
  wire xor_cd;

  assign xor_ab = a ^ b;
  assign xor_cd = c ^ d;
  assign out = xor_ab ^ xor_cd;

endmodule

module ref_block198 (
  input a,
  input b,
  input c,
  input d,
  output logic out
);

  always_comb begin
    case ({a, b, c, d})
      4'b0000: out = 1'b1;
      4'b0001: out = 1'b1;
      4'b0010: out = 1'b1;
      4'b0011: out = 1'b0;
      4'b0100: out = 1'b1;
      4'b0101: out = 1'b0;
      4'b0110: out = 1'b1;
      4'b0111: out = 1'b1;
      4'b1000: out = 1'b1;
      4'b1001: out = 1'b1;
      4'b1010: out = 1'b0;
      4'b1011: out = 1'b1;
      4'b1100: out = 1'b0;
      4'b1101: out = 1'b0;
      4'b1110: out = 1'b0;
      4'b1111: out = 1'b1;
      default: out = 1'b0;
    endcase
  end

endmodule

module ref_block199 (
  input  logic        clk,
  input  logic        load,
  input  logic [511:0] data,
  output logic [511:0] q
);

  logic [511:0] next_state;

  assign next_state = {q[510:0], 1'b0} ^ {1'b0, q[511:1]};

  always_ff @(posedge clk) begin
    if (load)
      q <= data;
    else
      q <= next_state;
  end

endmodule

module ref_block200 (
  input  logic a,
  input  logic b,
  input  logic c,
  input  logic d,
  input  logic e,
  output logic [24:0] out
);

  logic [4:0] in_vec;
  logic [24:0] lhs, rhs;

  assign in_vec = {a, b, c, d, e};
  assign lhs    = { {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} };
  assign rhs    = {5{in_vec}};
  assign out    = ~(lhs ^ rhs);

endmodule

module ref_block201 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff;
  assign diff = A ^ B;
  assign z = ~|diff;

endmodule

module ref_block202 (
  input in1,
  input in2,
  input in3,
  output out
);

  wire a = in1 ~^ in2;
  assign out = a ^ in3;

endmodule

module ref_block203 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  logic ab_or, cd_or, q_int;

  always_comb begin
    ab_or = a | b;
    cd_or = c | d;
    case ({ab_or, cd_or})
      2'b11: q_int = 1'b1;
      default: q_int = 1'b0;
    endcase
  end

  assign q = q_int;

endmodule

module ref_block204 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  wire and_result;
  wire a_inv;
  wire b_inv;

  assign a_inv = ~a;
  assign b_inv = ~b;
  assign and_result = ~(a_inv | b_inv);
  assign out_assign = and_result;

  always @(*) begin
    case ({a, b})
      2'b00: out_alwaysblock = 1'b0;
      2'b01: out_alwaysblock = 1'b0;
      2'b10: out_alwaysblock = 1'b0;
      2'b11: out_alwaysblock = 1'b1;
    endcase
  end

endmodule

module ref_block205 (
  input x3,
  input x2,
  input x1,
  output f
);

  assign f = x3 ? x1 : x2;

endmodule

module ref_block206 (
  input clk,
  input in,
  input reset,
  output out
);

  localparam S0=2'd0, S1=2'd1, S2=2'd2, S3=2'd3;
  wire [1:0] curr;
  wire [1:0] nxt;
  reg [1:0] hist;
  reg [1:0] mem;

  assign curr = mem;

  assign nxt =
      (curr==S0) ? (in ? S1 : S0) :
      (curr==S1) ? (in ? S1 : S2) :
      (curr==S2) ? (in ? S3 : S0) :
                    (in ? S1 : S2);

  always @(posedge clk) begin
    if (reset) mem <= S0;
    else mem <= nxt;
  end

  assign out = (mem==S3) ? 1'b1 : 1'b0;

endmodule

module ref_block207 (
  input  logic        clk,
  input  logic        areset,
  input  logic        predict_valid,
  input  logic        predict_taken,
  output logic [31:0] predict_history,
  input  logic        train_mispredicted,
  input  logic        train_taken,
  input  logic [31:0] train_history
);

  logic [31:0] history_reg;

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      history_reg <= 32'h0;
    end else begin
      case (1'b1)
        train_mispredicted: history_reg <= {train_history, train_taken};
        predict_valid:      history_reg <= {history_reg, predict_taken};
        default:            history_reg <= history_reg;
      endcase
    end
  end

  assign predict_history = history_reg;

endmodule

module ref_block208 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire xor_result;
  assign xor_result = a ^ b;
  assign out_assign = xor_result;

  always @(*) begin
    case ({a, b})
      2'b00: out_always_comb = 1'b0;
      2'b01: out_always_comb = 1'b1;
      2'b10: out_always_comb = 1'b1;
      2'b11: out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    case ({a, b})
      2'b00: out_always_ff <= 1'b0;
      2'b01: out_always_ff <= 1'b1;
      2'b10: out_always_ff <= 1'b1;
      2'b11: out_always_ff <= 1'b0;
    endcase
  end

endmodule

module ref_block209 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  wire [4:0] v = {a, b, c, d, e};

  assign out = {
    {5{v[4]}} ^~ v,
    {5{v[3]}} ^~ v,
    {5{v[2]}} ^~ v,
    {5{v[1]}} ^~ v,
    {5{v[0]}} ^~ v
  };

endmodule

module ref_block210 (
  input  [31:0] in,
  output [31:0] out
);

  wire [7:0] byte0;
  wire [7:0] byte1;
  wire [7:0] byte2;
  wire [7:0] byte3;

  assign byte0 = in[7:0];
  assign byte1 = in[15:8];
  assign byte2 = in[23:16];
  assign byte3 = in[31:24];

  assign out = {byte0, byte1, byte2, byte3};

endmodule

module ref_block211 (
  input [7:0] code,
  output reg [3:0] out,
  output reg valid
);

  wire hit0 = (code == 8'h45);
  wire hit1 = (code == 8'h16);
  wire hit2 = (code == 8'h1e);
  wire hit3 = (code == 8'h26);
  wire hit4 = (code == 8'h25);
  wire hit5 = (code == 8'h2e);
  wire hit6 = (code == 8'h36);
  wire hit7 = (code == 8'h3d);
  wire hit8 = (code == 8'h3e);
  wire hit9 = (code == 8'h46);

  always @(*) begin
    valid = hit0 | hit1 | hit2 | hit3 | hit4 | hit5 | hit6 | hit7 | hit8 | hit9;
    if (hit1)
      out = 4'd1;
    else if (hit2)
      out = 4'd2;
    else if (hit3)
      out = 4'd3;
    else if (hit4)
      out = 4'd4;
    else if (hit5)
      out = 4'd5;
    else if (hit6)
      out = 4'd6;
    else if (hit7)
      out = 4'd7;
    else if (hit8)
      out = 4'd8;
    else if (hit9)
      out = 4'd9;
    else
      out = 4'd0;
  end

endmodule

module ref_block212 (
  input [3:0] x,
  output f
);

  assign f = 16'hd073 >> x;

endmodule

module ref_block213 (
  input  [7:0] in,
  output [7:0] out
);

  assign out = {in[0], in[1], in[2], in[3], in[4], in[5], in[6], in[7]};

endmodule

module ref_block214 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  localparam [1:0] S_IDLE = 2'd0;
  localparam [1:0] S_SEC  = 2'd1;
  localparam [1:0] S_THR  = 2'd2;
  localparam [1:0] S_ACK  = 2'd3;

  reg [1:0] cur;
  reg [1:0] nxt;

  always_comb begin
    case (cur)
      S_IDLE: nxt = in[3] ? S_SEC : S_IDLE;
      S_SEC:  nxt = S_THR;
      S_THR:  nxt = S_ACK;
      S_ACK:  nxt = in[3] ? S_SEC : S_IDLE;
      default: nxt = S_IDLE;
    endcase
  end

  always @(posedge clk) begin
    if (reset)
      cur <= S_IDLE;
    else
      cur <= nxt;
  end

  assign done = (cur == S_ACK);

endmodule

module ref_block215 (
  input clk,
  input [7:0] d,
  input areset,
  output reg [7:0] q
);

  genvar idx;
  generate
    for (idx = 0; idx < 8; idx = idx + 1) begin : dff_bank
      always @(posedge clk or posedge areset) begin
        case (areset)
          1'b1: q[idx] <= 1'b0;
          default: q[idx] <= d[idx];
        endcase
      end
    end
  endgenerate

endmodule

module ref_block216 (
  input clk,
  input reset,
  output reg [3:0] q
);

  reg [3:0] count_next;
  reg [3:0] count_reg;

  always @(posedge clk) begin
    if (reset)
      count_reg <= 4'd0;
    else
      count_reg <= count_next;
  end

  always @* begin
    count_next = count_reg + 4'd1;
  end

  always @* begin
    q = count_reg;
  end

endmodule

module ref_block217 (
  input  [7:0] a,
  input  [7:0] b,
  input  [7:0] c,
  input  [7:0] d,
  output [7:0] min
);

  wire [7:0] ab_min = (a < b) ? a : b;
  wire [7:0] cd_min = (c < d) ? c : d;
  assign min = (ab_min < cd_min) ? ab_min : cd_min;

endmodule

module ref_block218 (
  input [99:0] in,
  output logic out_and,
  output logic out_or,
  output logic out_xor
);

  always_comb begin
    out_and = &in;
    out_or  = |in;
    out_xor = ^in;
  end

endmodule

module ref_block219 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] extended;
  assign extended = {a[7], a} + {b[7], b};
  assign s = extended[7:0];

  wire sign_a, sign_s, sign_match_inputs;
  assign sign_a = a[7];
  assign sign_s = extended[7];
  assign sign_match_inputs = ~(a[7] ^ b[7]);
  assign overflow = sign_match_inputs & (sign_a ^ sign_s);

endmodule

module ref_block220 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  parameter [1:0] IDLE = 2'd0,
                 RX1  = 2'd1,
                 RX2  = 2'd2,
                 FLAG = 2'd3;

  reg [1:0] stat;
  reg [1:0] nxt;

  wire high = in[3];

  always @* begin
    case (stat)
      IDLE: nxt = high ? RX1  : IDLE;
      RX1:  nxt = RX2;
      RX2:  nxt = FLAG;
      FLAG: nxt = high ? RX1  : IDLE;
      default: nxt = IDLE;
    endcase
  end

  always @(posedge clk) begin
    if (reset)
      stat <= IDLE;
    else
      stat <= nxt;
  end

  assign done = (stat == FLAG);

endmodule

module ref_block221 (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  logic heat_req, cool_req;

  always_comb begin
    case (mode)
      1'b1: begin
        heat_req = too_cold;
        cool_req = 1'b0;
      end
      default: begin
        heat_req = 1'b0;
        cool_req = too_hot;
      end
    endcase
  end

  assign heater = heat_req;
  assign aircon = cool_req;
  assign fan = heat_req | cool_req | fan_on;

endmodule

module ref_block222 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  output walk_left,
  output walk_right,
  output aaah
);

  logic [1:0] st, nxt;

  always_comb begin
    if (st == 2'b00)
      nxt = ground ? (bump_left ? 2'b01 : 2'b00) : 2'b10;
    else if (st == 2'b01)
      nxt = ground ? (bump_right ? 2'b00 : 2'b01) : 2'b11;
    else if (st == 2'b10)
      nxt = ground ? 2'b00 : 2'b10;
    else
      nxt = ground ? 2'b01 : 2'b11;
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      st <= 2'b00;
    else
      st <= nxt;
  end

  assign walk_left = (st == 2'b00);
  assign walk_right = (st == 2'b01);
  assign aaah = st[1];

endmodule

module ref_block223 (
  input [99:0] in,
  output reg [99:0] out
);
  integer k;
  always @* begin
    for (k = 99; k >= 0; k = k - 1)
      out[99 - k] = in[k];
  end
endmodule

module ref_block224 (
  input clk,
  input j,
  input k,
  output reg Q
);

  reg [1:0] jk_pair;

  always @(*) begin
    jk_pair = {j, k};
  end

  always @(posedge clk) begin
    case (jk_pair)
      2'b00: Q <= Q;
      2'b01: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block225 (
  input  logic        in,
  input  logic [1:0]  state,
  output logic [1:0]  next_state,
  output logic        out
);

  typedef enum logic [1:0] { S_A = 2'b00, S_B = 2'b01, S_C = 2'b10, S_D = 2'b11 } state_t;

  always_comb begin
    case (state_t'(state))
      S_A: next_state = in ? S_B : S_A;
      S_B: next_state = in ? S_B : S_C;
      S_C: next_state = in ? S_D : S_A;
      S_D: next_state = in ? S_B : S_C;
    endcase
  end

  assign out = (state == S_D);

endmodule

module ref_block226 (
  input clk,
  input in,
  input areset,
  output out
);

  logic [1:0] cur_state;
  logic [1:0] nxt_state;

  localparam logic [1:0] S0 = 2'b00;
  localparam logic [1:0] S1 = 2'b01;
  localparam logic [1:0] S2 = 2'b10;
  localparam logic [1:0] S3 = 2'b11;

  always_comb begin
    case (cur_state)
      S0: nxt_state = in ? S1 : S0;
      S1: nxt_state = in ? S1 : S2;
      S2: nxt_state = in ? S3 : S0;
      S3: nxt_state = in ? S1 : S2;
      default: nxt_state = S0;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      cur_state <= S0;
    else
      cur_state <= nxt_state;
  end

  assign out = (cur_state == S3);

endmodule

module ref_block227 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  wire [2:0] inv_a;
  wire [2:0] inv_b;

  assign inv_a = ~a;
  assign inv_b = ~b;

  assign out_or_bitwise = {a[2] | b[2], a[1] | b[1], a[0] | b[0]};
  assign out_or_logical = (a != 3'b000) | (b != 3'b000);
  assign out_not = {inv_b, inv_a};

endmodule

module ref_block228 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);
  wire [511:0] hi_side = {1'b0, q[511:1]};
  wire [511:0] lo_side = {q[510:0], 1'b0};
  wire [511:0] evolved = ~(
    (hi_side & q & lo_side) |
    (~hi_side & ~q & ~lo_side) |
    (hi_side & ~q & ~lo_side)
  );
  always @(posedge clk) begin
    if (load)
      q <= data;
    else
      q <= evolved;
  end
endmodule

module ref_block229 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  wire both_high;
  assign both_high = a & b;
  assign out_assign = both_high;

  always @(*) begin
    case ({a, b})
      2'b11: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block230 (
  input  [31:0] in,
  output [31:0] out
);

  wire [7:0] byte0, byte1, byte2, byte3;

  assign byte0 = in[31:24];
  assign byte1 = in[23:16];
  assign byte2 = in[15:8];
  assign byte3 = in[7:0];

  assign out = {byte3, byte2, byte1, byte0};

endmodule

module ref_block231 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  reg [7:0] state;

  always @(negedge clk) begin
    case (reset)
      1'b1: state <= 8'h34;
      1'b0: state <= d;
    endcase
  end

  always @* begin
    q = state;
  end

endmodule

module ref_block232 (
  input [2:0] sel,
  input [3:0] data0,
  input [3:0] data1,
  input [3:0] data2,
  input [3:0] data3,
  input [3:0] data4,
  input [3:0] data5,
  output [3:0] out
);

  wire [3:0] bank [0:5];
  assign bank[0] = data0;
  assign bank[1] = data1;
  assign bank[2] = data2;
  assign bank[3] = data3;
  assign bank[4] = data4;
  assign bank[5] = data5;

  assign out = (sel < 3'd6) ? bank[sel] : 4'b0;

endmodule

module ref_block233 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  logic nxor_ab;

  always_comb begin
    nxor_ab = (in1 == in2);
    out = nxor_ab ^ in3;
  end

endmodule

module ref_block234 (
  input [7:0] in,
  output [7:0] out
);

  genvar k;
  generate
    for (k = 0; k < 8; k = k + 1) begin : rev
      assign out[k] = in[7 - k];
    end
  endgenerate

endmodule

module ref_block235 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  wire [24:0] lhs;

  assign lhs[24] = ~(a ^ a);
  assign lhs[23] = ~(a ^ b);
  assign lhs[22] = ~(a ^ c);
  assign lhs[21] = ~(a ^ d);
  assign lhs[20] = ~(a ^ e);
  assign lhs[19] = ~(b ^ a);
  assign lhs[18] = ~(b ^ b);
  assign lhs[17] = ~(b ^ c);
  assign lhs[16] = ~(b ^ d);
  assign lhs[15] = ~(b ^ e);
  assign lhs[14] = ~(c ^ a);
  assign lhs[13] = ~(c ^ b);
  assign lhs[12] = ~(c ^ c);
  assign lhs[11] = ~(c ^ d);
  assign lhs[10] = ~(c ^ e);
  assign lhs[9]  = ~(d ^ a);
  assign lhs[8]  = ~(d ^ b);
  assign lhs[7]  = ~(d ^ c);
  assign lhs[6]  = ~(d ^ d);
  assign lhs[5]  = ~(d ^ e);
  assign lhs[4]  = ~(e ^ a);
  assign lhs[3]  = ~(e ^ b);
  assign lhs[2]  = ~(e ^ c);
  assign lhs[1]  = ~(e ^ d);
  assign lhs[0]  = ~(e ^ e);

  assign out = lhs;

endmodule

module ref_block236 (
  input clk,
  input in,
  input reset,
  output out
);

  reg [1:0] current_state;
  reg [1:0] next_state;

  localparam ST_A = 2'b00;
  localparam ST_B = 2'b01;
  localparam ST_C = 2'b10;
  localparam ST_D = 2'b11;

  always_comb begin
    case (current_state)
      ST_A: next_state = in ? ST_B : ST_A;
      ST_B: next_state = in ? ST_B : ST_C;
      ST_C: next_state = in ? ST_D : ST_A;
      ST_D: next_state = in ? ST_B : ST_C;
      default: next_state = ST_A;
    endcase
  end

  always_ff @(posedge clk) begin
    if (reset)
      current_state <= ST_A;
    else
      current_state <= next_state;
  end

  assign out = (current_state == ST_D);

endmodule

module ref_block237 (
  input [2:0] sel,
  input [3:0] data0,
  input [3:0] data1,
  input [3:0] data2,
  input [3:0] data3,
  input [3:0] data4,
  input [3:0] data5,
  output reg [3:0] out
);

  always @(*) begin
    if (sel == 3'd0)
      out = data0;
    else if (sel == 3'd1)
      out = data1;
    else if (sel == 3'd2)
      out = data2;
    else if (sel == 3'd3)
      out = data3;
    else if (sel == 3'd4)
      out = data4;
    else if (sel == 3'd5)
      out = data5;
    else
      out = 4'b0;
  end

endmodule

module ref_block238 (
  input clk,
  input x,
  output z
);

  reg [2:0] state;

  initial state = 3'b000;

  always @(posedge clk) begin
    case (1'b1)
      1'b1: begin
        state[2] <= state[2] ^ x;
        state[1] <= (~state[1]) & x;
        state[0] <= (~state[0]) | x;
      end
    endcase
  end

  assign z = ~(state[2] | state[1] | state[0]);

endmodule

module ref_block239 (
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

  wire n1, n2, n3, n4;

  assign n1 = p1a & p1b & p1c;
  assign n2 = p1d & p1e & p1f;
  assign n3 = p2a & p2b;
  assign n4 = p2c & p2d;

  assign p1y = n1 | n2;
  assign p2y = n3 | n4;

endmodule

module ref_block240 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  reg hunt, mid, last, flag;

  always @(posedge clk) begin
    if (reset) begin
      hunt <= 1'b1;
      mid  <= 1'b0;
      last <= 1'b0;
      flag <= 1'b0;
    end else begin
      hunt <= (hunt & ~in[3]) | (flag & ~in[3]);
      mid  <= (hunt &  in[3]) | (flag &  in[3]);
      last <= mid;
      flag <= last;
    end
  end

  assign done = flag;

endmodule

module ref_block241 (
  input clk,
  input areset,
  input predict_valid,
  input predict_taken,
  output logic [31:0] predict_history,
  input train_mispredicted,
  input train_taken,
  input [31:0] train_history
);

  logic [31:0] hist_next;

  always_comb begin
    case ({train_mispredicted, predict_valid})
      2'b10, 2'b11: hist_next = {train_history[30:0], train_taken};
      2'b01: hist_next = {predict_history[30:0], predict_taken};
      default: hist_next = predict_history;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      predict_history <= 32'b0;
    else
      predict_history <= hist_next;
  end

endmodule

module ref_block242 (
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

  logic [15:0] src [0:8];

  assign src[0] = a;
  assign src[1] = b;
  assign src[2] = c;
  assign src[3] = d;
  assign src[4] = e;
  assign src[5] = f;
  assign src[6] = g;
  assign src[7] = h;
  assign src[8] = i;

  always_comb begin
    if (sel > 4'd8)
      out = 16'hFFFF;
    else
      out = src[sel[3:0]];
  end

endmodule

module ref_block243 (
  input  logic        clk,
  input  logic        reset,
  output logic [3:0]  q
);

  logic [3:0] count;

  always_ff @(posedge clk) begin
    if (reset)
      count <= 4'd0;
    else
      count <= count + 4'd1;
  end

  assign q = count;

endmodule

module ref_block244 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire n_a, n_b, n_c, n_d;
  wire term0, term1, term2, term3;

  assign n_a = ~a;
  assign n_b = ~b;
  assign n_c = ~c;
  assign n_d = ~d;

  assign term0 = n_c & n_b;
  assign term1 = n_d & n_a;
  assign term2 = a & c & d;
  assign term3 = b & c & d;

  assign out = term0 | term1 | term2 | term3;

endmodule

module ref_block245 (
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

  typedef enum logic [2:0] {
    ST_W_L = 3'b000,
    ST_W_R = 3'b001,
    ST_F_L = 3'b010,
    ST_F_R = 3'b011,
    ST_D_L = 3'b100,
    ST_D_R = 3'b101,
    ST_SPLAT = 3'b110
  } state_t;

  state_t current_state, next_state;
  logic [4:0] f_cnt;
  logic [4:0] next_f_cnt;

  always_comb begin
    next_state = current_state;
    next_f_cnt = 5'd0;

    case (current_state)
      ST_W_L: begin
        if (!ground) next_state = ST_F_L;
        else if (dig) next_state = ST_D_L;
        else if (bump_left) next_state = ST_W_R;
      end
      ST_W_R: begin
        if (!ground) next_state = ST_F_R;
        else if (dig) next_state = ST_D_R;
        else if (bump_right) next_state = ST_W_L;
      end
      ST_F_L: begin
        if (ground) begin
          if (f_cnt >= 5'd20) next_state = ST_SPLAT;
          else next_state = ST_W_L;
        end else begin
          next_f_cnt = (f_cnt < 5'd20) ? f_cnt + 5'd1 : f_cnt;
        end
      end
      ST_F_R: begin
        if (ground) begin
          if (f_cnt >= 5'd20) next_state = ST_SPLAT;
          else next_state = ST_W_R;
        end else begin
          next_f_cnt = (f_cnt < 5'd20) ? f_cnt + 5'd1 : f_cnt;
        end
      end
      ST_D_L: begin
        if (!ground) next_state = ST_F_L;
      end
      ST_D_R: begin
        if (!ground) next_state = ST_F_R;
      end
      ST_SPLAT: begin
        next_state = ST_SPLAT;
      end
      default: next_state = ST_W_L;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      current_state <= ST_W_L;
      f_cnt <= 5'd0;
    end else begin
      current_state <= next_state;
      f_cnt <= next_f_cnt;
    end
  end

  assign walk_left = (current_state == ST_W_L);
  assign walk_right = (current_state == ST_W_R);
  assign aaah = (current_state == ST_F_L) || (current_state == ST_F_R);
  assign digging = (current_state == ST_D_L) || (current_state == ST_D_R);

endmodule

module ref_block246 (
  input clk,
  input reset,
  output [3:0] q
);

  reg [3:0] count;
  reg [3:0] next_count;

  always @(*) begin
    case (count)
      4'd0:    next_count = 4'd1;
      4'd1:    next_count = 4'd2;
      4'd2:    next_count = 4'd3;
      4'd3:    next_count = 4'd4;
      4'd4:    next_count = 4'd5;
      4'd5:    next_count = 4'd6;
      4'd6:    next_count = 4'd7;
      4'd7:    next_count = 4'd8;
      4'd8:    next_count = 4'd9;
      4'd9:    next_count = 4'd10;
      4'd10:   next_count = 4'd11;
      4'd11:   next_count = 4'd12;
      4'd12:   next_count = 4'd13;
      4'd13:   next_count = 4'd14;
      4'd14:   next_count = 4'd15;
      4'd15:   next_count = 4'd0;
      default: next_count = 4'd0;
    endcase
  end

  always @(posedge clk) begin
    if (reset)
      count <= 4'd0;
    else
      count <= next_count;
  end

  assign q = count;

endmodule

module ref_block247 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  wire [4:0] row0, row1, row2, row3, row4;
  wire [4:0] col;

  assign col = {a, b, c, d, e};
  assign row0 = {5{a}};
  assign row1 = {5{b}};
  assign row2 = {5{c}};
  assign row3 = {5{d}};
  assign row4 = {5{e}};

  assign out[24:20] = ~(row0 ^ col);
  assign out[19:15] = ~(row1 ^ col);
  assign out[14:10] = ~(row2 ^ col);
  assign out[9:5]   = ~(row3 ^ col);
  assign out[4:0]   = ~(row4 ^ col);

endmodule

module ref_block248 (
  input clk,
  input in,
  input areset,
  output out
);

  typedef enum logic [1:0] {
    S_0 = 2'b00,
    S_1 = 2'b01,
    S_2 = 2'b10,
    S_3 = 2'b11
  } state_t;

  state_t curr_st, next_st;

  always_comb begin
    if (in) begin
      if (curr_st == S_0) next_st = S_1;
      else if (curr_st == S_1) next_st = S_1;
      else if (curr_st == S_2) next_st = S_3;
      else next_st = S_1;
    end else begin
      if (curr_st == S_0) next_st = S_0;
      else if (curr_st == S_1) next_st = S_2;
      else if (curr_st == S_2) next_st = S_0;
      else next_st = S_2;
    end
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      curr_st <= S_0;
    else
      curr_st <= next_st;
  end

  assign out = (curr_st == S_3);

endmodule

module ref_block249 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb begin
    out = 8'd0;
    foreach (in[i]) begin
      if (in[i])
        out = out + 8'd1;
    end
  end

endmodule

module ref_block250 (
  input a,
  input b,
  output out_assign,
  output logic out_alwaysblock
);

  assign out_assign = a && b;

  always_comb begin
    case ({a, b})
      2'b11: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block251 (
  input clk,
  input [7:0] d,
  input areset,
  output reg [7:0] q
);

  always @(posedge clk, posedge areset) begin
    case (areset)
      1'b1: q <= 8'b00000000;
      1'b0: q <= d;
    endcase
  end

endmodule

module ref_block252 (
  input  [31:0] in,
  output [31:0] out
);

  assign out[31:24] = in[7:0];
  assign out[23:16] = in[15:8];
  assign out[15:8]  = in[23:16];
  assign out[7:0]   = in[31:24];

endmodule

module ref_block253 (
  input  logic [2:0] in,
  output logic [1:0] out
);

  logic [1:0] sum;

  always_comb begin
    sum = 2'd0;
    sum = sum + in[0];
    sum = sum + in[1];
    sum = sum + in[2];
  end

  assign out = sum;

endmodule

module ref_block254 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  reg a_result;
  reg o_result;
  reg x_result;
  integer k;

  always @(*) begin
    a_result = 1'b1;
    o_result = 1'b0;
    x_result = 1'b0;
    for (k = 0; k < 100; k = k + 1) begin
      a_result = a_result & in[k];
      o_result = o_result | in[k];
      x_result = x_result ^ in[k];
    end
  end

  assign out_and = a_result;
  assign out_or = o_result;
  assign out_xor = x_result;

endmodule

module ref_block255 (
  input  logic [254:0] in,
  output logic [7:0]   out
);

  logic [7:0] sum;

  always_comb begin
    sum = 8'd0;
    for (int i = 0; i < 255; i++) begin
      sum = sum + in[i];
    end
  end

  assign out = sum;

endmodule

module ref_block256 (
  input x,
  input y,
  output z
);

  wire n1 = ~y;
  assign z = x & n1;

endmodule

module ref_block257 (
  input a,
  input b,
  output logic out_and,
  output logic out_or,
  output logic out_xor,
  output logic out_nand,
  output logic out_nor,
  output logic out_xnor,
  output logic out_anotb
);

  always_comb begin
    out_and   = a & b;
    out_or    = a | b;
    out_xor   = a ^ b;
    out_nand  = ~(a & b);
    out_nor   = ~(a | b);
    out_xnor  = ~(a ^ b);
    out_anotb = a & (~b);
  end

endmodule

module ref_block258 (
  input [3:0] x,
  output logic f
);

  always_comb begin
    case ({x[3], x[2], x[1], x[0]})
      4'b0000: f = 1;
      4'b0001: f = 1;
      4'b0010: f = 0;
      4'b0011: f = 0;
      4'b0100: f = 1;
      4'b0101: f = 1;
      4'b0110: f = 1;
      4'b0111: f = 0;
      4'b1000: f = 0;
      4'b1001: f = 0;
      4'b1010: f = 0;
      4'b1011: f = 0;
      4'b1100: f = 1;
      4'b1101: f = 0;
      4'b1110: f = 1;
      4'b1111: f = 1;
    endcase
  end

endmodule

module ref_block259 (
  input  clk,
  input  areset,
  input  bump_left,
  input  bump_right,
  output walk_left,
  output walk_right
);

  reg  dir;
  wire turn;

  assign turn = (dir & bump_right) | (~dir & bump_left);

  always @(posedge clk or posedge areset) begin
    if (areset)
      dir <= 1'b0;
    else
      dir <= dir ^ turn;
  end

  assign walk_left  = ~dir;
  assign walk_right =  dir;

endmodule

module ref_block260 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [1023:0] data = in;
  wire [7:0] idx = sel;

  assign out = data[idx*4 +: 4];

endmodule

module ref_block261 (
  input clk,
  input j,
  input k,
  output reg Q
);

  wire nq;
  wire set_n;
  wire clr_n;
  wire toggle;

  assign nq    = ~Q;
  assign set_n = ~(j & nq);
  assign clr_n = ~(k & Q);
  assign toggle = j & k;

  always @(posedge clk) begin
    case ({j, k})
      2'b00: Q <= Q;
      2'b01: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block262 (
  input [2:0] in,
  output [1:0] out
);
  reg [1:0] cnt;
  always @* begin
    case (in)
      3'b000: cnt = 2'd0;
      3'b001: cnt = 2'd1;
      3'b010: cnt = 2'd1;
      3'b011: cnt = 2'd2;
      3'b100: cnt = 2'd1;
      3'b101: cnt = 2'd2;
      3'b110: cnt = 2'd2;
      3'b111: cnt = 2'd3;
    endcase
  end
  assign out = cnt;
endmodule

module ref_block263 (
  input  [7:0] in,
  output [2:0] pos
);

  reg [2:0] result;

  always @(*) begin
    if (in[0])
      result = 3'd0;
    else if (in[1])
      result = 3'd1;
    else if (in[2])
      result = 3'd2;
    else if (in[3])
      result = 3'd3;
    else if (in[4])
      result = 3'd4;
    else if (in[5])
      result = 3'd5;
    else if (in[6])
      result = 3'd6;
    else if (in[7])
      result = 3'd7;
    else
      result = 3'd0;
  end

  assign pos = result;

endmodule

module ref_block264 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  wire [2:0] or_bits;
  wire [5:0] inv_combined;

  assign or_bits = a + b - (a & b);
  assign out_or_bitwise = or_bits;

  assign out_or_logical = (a[0] | a[1] | a[2]) | (b[0] | b[1] | b[2]);

  assign inv_combined = {~b[2], ~b[1], ~b[0], ~a[2], ~a[1], ~a[0]};
  assign out_not = inv_combined;

endmodule

module ref_block265 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  assign out_assign = a ^ b;

  always_comb begin
    out_always_comb = a ^ b;
  end

  always_ff @(posedge clk) begin
    out_always_ff <= a ^ b;
  end

endmodule

module RefModule (
  input clk,
  input reset,
  input [3:0] block1_in,
  input [6:0] block2_code_hi,
  input [30:0] block3_in_hi,
  input block4_mode,
  input [1:0] block5_A,
  input block5_B_hi,
  input block6_a,
  input block6_b,
  input block6_c,
  input block7_mode,
  input block7_too_hot,
  input [98:0] block8_in_hi,
  input [1022:0] block9_in_hi,
  input [7:0] block9_sel,
  input [6:0] block10_a_hi,
  input [7:0] block10_b,
  input block11_mode,
  input [98:0] block12_in_hi,
  input [1:0] block13_a_hi,
  input [2:0] block13_b,
  input block14_predict_taken,
  input [30:0] block14_train_history_hi,
  input [6:0] block15_in_hi,
  input [6:0] block18_a_hi,
  input [7:0] block18_b,
  input [1:0] block19_state,
  input [1:0] block20_state,
  input [6:0] block21_d_hi,
  input [1:0] block24_a_hi,
  input [98:0] block26_in_hi,
  input [253:0] block28_in_hi,
  input block32_e,
  input block33_a,
  input block33_d,
  input [1:0] block34_state,
  input [5:0] block35_in_hi,
  input block36_a,
  input block36_b,
  input block36_c,
  input block37_load,
  input [510:0] block37_data_hi,
  input [6:0] block38_in_hi,
  input block39_c,
  input block41_b,
  input [6:0] block42_in_hi,
  input block44_c,
  input block45_A_hi,
  input [1:0] block46_state,
  input block47_c,
  input block47_d,
  input block50_bump_right,
  input block51_bump_left,
  input block53_in,
  input block53_state_hi,
  input [7:0] block54_a,
  input [5:0] block54_b_hi,
  input [6:0] block56_code_hi,
  input [98:0] block59_in_hi,
  input [6:0] block60_in_hi,
  input [1:0] block64_a_hi,
  input [1:0] block64_b_hi,
  input block66_x2,
  input [6:0] block67_a_hi,
  input [7:0] block67_b,
  input block69_bump_left,
  input block69_ground,
  input block70_a,
  input block71_load,
  input [510:0] block71_data_hi,
  input [1022:0] block72_in_hi,
  input [7:0] block72_sel,
  input [1:0] block74_a_hi,
  input [1:0] block74_b_hi,
  input block75_ground,
  input [7:0] block76_a,
  input [1:0] block76_b_hi,
  input [6:0] block78_in_hi,
  input block79_ground,
  input [1:0] block81_a_hi,
  input block84_j,
  input block85_p1b,
  input block85_p1d,
  input block85_p1e,
  input block85_p1f,
  input block85_p2a,
  input block85_p2b,
  input [1:0] block86_a_hi,
  input [2:0] block86_b,
  input [1:0] block87_a_hi,
  input [1017:0] block89_in_hi,
  input [5:0] block89_sel_hi,
  input [7:0] block90_a,
  input [7:0] block90_b,
  input [7:0] block90_c,
  input [6:0] block90_d_hi,
  input block91_b,
  input [6:0] block92_d_hi,
  input block93_x,
  input block94_x1,
  input block95_ground,
  input block96_x2,
  input [253:0] block98_in_hi,
  input block99_a,
  input block99_d,
  input [14:0] block100_a_hi,
  input [14:0] block100_b_hi,
  input [14:0] block100_d_hi,
  input [14:0] block100_e_hi,
  input [14:0] block100_f_hi,
  input [14:0] block100_g_hi,
  input [15:0] block100_h,
  input [14:0] block100_i_hi,
  input [2:0] block100_sel_hi,
  input block101_a,
  input block103_a,
  input [2:0] block104_a,
  input [1:0] block104_b_hi,
  input [1:0] block105_in_hi,
  input [6:0] block106_d_hi,
  input [1015:0] block107_in_hi,
  input [6:0] block107_sel_hi,
  input [1:0] block108_A,
  input block109_b,
  input block109_cin,
  input block110_a,
  input block111_x1,
  input block112_in_hi,
  input [6:0] block114_d_hi,
  input [2:0] block115_in_hi,
  input [2:0] block116_sel,
  input [2:0] block116_data0_hi,
  input [3:0] block116_data1,
  input [3:0] block116_data2,
  input [2:0] block116_data3_hi,
  input [2:0] block116_data4_hi,
  input [3:0] block116_data5,
  input [98:0] block119_in_hi,
  input [1:0] block120_state,
  input [154:0] block121_in_hi,
  input [6:0] block123_b_hi,
  input [7:0] block123_c,
  input [7:0] block123_d,
  input [23:0] block124_in_hi,
  input block126_b,
  input block127_too_cold,
  input block127_too_hot,
  input [6:0] block129_in_hi,
  input block133_in3,
  input [6:0] block134_in_hi,
  input [1:0] block138_in_hi,
  input block139_in2,
  input [6:0] block140_in_hi,
  input [1:0] block141_state,
  input [251:0] block142_in_hi,
  input [253:0] block143_in_hi,
  input block144_d,
  input [91:0] block145_in_hi,
  input [510:0] block146_data_hi,
  input block147_j,
  input block148_c,
  input block150_ground,
  input block150_dig,
  input block151_bump_right,
  input [1:0] block152_A,
  input block152_B_hi,
  input [510:0] block153_data_hi,
  input block154_bump_left,
  input block154_bump_right,
  input block154_ground,
  input block156_b,
  input [1:0] block159_in_hi,
  input [6:0] block161_d_hi,
  input block163_c,
  input block163_d,
  input [31:0] block164_train_history,
  input [15:0] block165_a,
  input [14:0] block165_c_hi,
  input [15:0] block165_d,
  input [14:0] block165_e_hi,
  input [15:0] block165_f,
  input [15:0] block165_g,
  input [14:0] block165_h_hi,
  input [11:0] block165_i_hi,
  input [2:0] block169_in_hi,
  input [1019:0] block170_in_hi,
  input [6:0] block170_sel_hi,
  input block172_load,
  input [507:0] block172_data_hi,
  input [3:0] block173_data0,
  input [2:0] block173_data1_hi,
  input [2:0] block173_data2_hi,
  input [3:0] block173_data3,
  input [2:0] block173_data4_hi,
  input [2:0] block173_data5_hi,
  input [1022:0] block175_in_hi,
  input [6:0] block175_sel_hi,
  input block176_c,
  input block177_bump_right,
  input block178_y,
  input block179_in1,
  input [2:0] block181_in_hi,
  input [2:0] block182_x_hi,
  input [6:0] block183_in_hi,
  input block184_y,
  input [2:0] block185_a,
  input [1:0] block185_b_hi,
  input block186_b,
  input block188_load,
  input [510:0] block188_data_hi,
  input [6:0] block189_in_hi,
  input [1:0] block190_in_hi,
  input block191_a,
  input [6:0] block193_a_hi,
  input [6:0] block193_b_hi,
  input [91:0] block194_in_hi,
  input [30:0] block196_in_hi,
  input block198_a,
  input block198_b,
  input block199_load,
  input [510:0] block199_data_hi,
  input block200_a,
  input block200_d,
  input [1:0] block201_A,
  input block202_in2,
  input block203_a,
  input block203_d,
  input block204_a,
  input block205_x2,
  input block207_predict_valid,
  input block207_train_mispredicted,
  input [30:0] block207_train_history_hi,
  input block208_a,
  input [6:0] block210_in_hi,
  input [2:0] block212_x_hi,
  input [3:0] block213_in_hi,
  input [6:0] block214_in_hi,
  input [6:0] block217_b_hi,
  input [3:0] block217_c_hi,
  input [7:0] block217_d,
  input [91:0] block218_in_hi,
  input [6:0] block219_a_hi,
  input [7:0] block219_b,
  input [6:0] block220_in_hi,
  input block221_too_hot,
  input [98:0] block223_in_hi,
  input block224_j,
  input [2:0] block227_a,
  input [1:0] block227_b_hi,
  input [510:0] block228_data_hi,
  input [1:0] block232_sel_hi,
  input [3:0] block232_data0,
  input block232_data1_hi,
  input [2:0] block232_data2_hi,
  input [2:0] block232_data4_hi,
  input [3:0] block232_data5,
  input block233_in3,
  input [6:0] block234_in_hi,
  input block235_e,
  input [1:0] block237_sel_hi,
  input [2:0] block237_data1_hi,
  input [2:0] block237_data2_hi,
  input [1:0] block237_data3_hi,
  input [3:0] block237_data4,
  input [2:0] block237_data5_hi,
  input block239_p1e,
  input block239_p1f,
  input block239_p2d,
  input [6:0] block240_in_hi,
  input [30:0] block241_train_history_hi,
  input [15:0] block242_a,
  input [14:0] block242_c_hi,
  input [14:0] block242_d_hi,
  input [14:0] block242_e_hi,
  input [15:0] block242_f,
  input [14:0] block242_h_hi,
  input [15:0] block242_i,
  input [2:0] block242_sel_hi,
  input block247_c,
  input [253:0] block249_in_hi,
  input [6:0] block251_d_hi,
  input [30:0] block252_in_hi,
  input [97:0] block254_in_hi,
  input [253:0] block255_in_hi,
  input block257_a,
  input [2:0] block258_x_hi,
  input block259_bump_left,
  input [1023:0] block260_in,
  input [6:0] block260_sel_hi,
  input block261_k,
  input [6:0] block263_in_hi,
  input [2:0] block264_a,
  input [1:0] block264_b_hi,
  input block265_b,
  input block43_in,
  input block51_bump_right,
  input block51_ground,
  input block51_dig,
  input block57_bump_left,
  input block57_bump_right,
  input block57_ground,
  input block57_dig,
  input block58_a,
  input block58_b,
  input block69_bump_right,
  input block69_dig,
  input [3:0] block137_in,
  input block151_bump_left,
  input block151_ground,
  input block151_dig,
  input block167_bump_left,
  input block167_bump_right,
  input block167_ground,
  input block177_bump_left,
  input block177_ground,
  input block177_dig,
  input block236_in,
  input block248_in,
  output block42_done,
  output block49_out,
  output block50_walk_left,
  output block50_walk_right,
  output block52_out,
  output [1:0] block55_out,
  output [3:0] block56_out,
  output block56_valid,
  output block57_walk_left,
  output block57_aaah,
  output [7:0] block67_s,
  output [31:0] block135_out,
  output block150_walk_left,
  output block150_walk_right,
  output block150_digging,
  output block166_Q,
  output block176_out,
  output [24:0] block235_out,
  output [24:0] block247_out,
  output block257_out_anotb,
  output block258_f,
  output block259_walk_left,
  output block259_walk_right,
  output [1:0] block262_out,
  output [2:0] block263_pos,
  output [2:0] block264_out_or_bitwise,
  output block264_out_or_logical,
  output [5:0] block264_out_not,
  output block265_out_assign,
  output block265_out_always_comb,
  output block265_out_always_ff
);

  wire block1_out_and;
  wire block1_out_or;
  wire block1_out_xor;
  wire [3:0] block2_out;
  wire block2_valid;
  wire [31:0] block3_out;
  wire block4_heater;
  wire block4_aircon;
  wire block4_fan;
  wire block5_z;
  wire block6_q;
  wire block7_heater;
  wire block7_aircon;
  wire block7_fan;
  wire block8_out_xor;
  wire [3:0] block9_out;
  wire [7:0] block10_s;
  wire block10_overflow;
  wire block11_heater;
  wire block11_aircon;
  wire block11_fan;
  wire [99:0] block12_out;
  wire [2:0] block13_out_or_bitwise;
  wire block13_out_or_logical;
  wire [5:0] block13_out_not;
  wire [31:0] block14_predict_history;
  wire [31:0] block15_out;
  wire block16_out;
  wire block16_out_n;
  wire block17_q;
  wire [7:0] block18_s;
  wire block18_overflow;
  wire [1:0] block19_next_state;
  wire block19_out;
  wire [1:0] block20_next_state;
  wire block20_out;
  wire [7:0] block21_q;
  wire [3:0] block22_out;
  wire block22_valid;
  wire [15:0] block23_q;
  wire [15:0] block24_q;
  wire [7:0] block25_out;
  wire [99:0] block26_out;
  wire block27_walk_left;
  wire block27_walk_right;
  wire [7:0] block28_out;
  wire block29_walk_left;
  wire block29_walk_right;
  wire block29_aaah;
  wire [31:0] block30_out;
  wire [3:0] block31_q;
  wire [24:0] block32_out;
  wire block33_out;
  wire [1:0] block34_next_state;
  wire block34_out;
  wire [31:0] block35_out;
  wire block36_out;
  wire block36_out_n;
  wire [511:0] block37_q;
  wire [31:0] block38_out;
  wire block39_out;
  wire [1:0] block40_out;
  wire block41_q;
  wire block43_out;
  wire block44_q;
  wire block45_z;
  wire [1:0] block46_next_state;
  wire block46_out;
  wire block47_out;
  wire block48_walk_left;
  wire block48_walk_right;
  wire block51_walk_left;
  wire block51_walk_right;
  wire block51_aaah;
  wire block51_digging;
  wire [1:0] block53_next_state;
  wire block53_out;
  wire [7:0] block54_s;
  wire block54_overflow;
  wire block57_walk_right;
  wire block57_digging;
  wire block58_out_and;
  wire block58_out_or;
  wire block58_out_xor;
  wire block58_out_nand;
  wire block58_out_nor;
  wire block58_out_xnor;
  wire block58_out_anotb;
  wire block59_out_xor;
  wire block60_done;
  wire block61_out_assign;
  wire block61_out_always_comb;
  wire block61_out_always_ff;
  wire block62_walk_left;
  wire block62_walk_right;
  wire block63_out;
  wire block63_out_n;
  wire [2:0] block64_out_or_bitwise;
  wire block64_out_or_logical;
  wire [5:0] block64_out_not;
  wire [24:0] block65_out;
  wire block66_f;
  wire block67_overflow;
  wire block68_out;
  wire block69_walk_left;
  wire block69_walk_right;
  wire block69_aaah;
  wire block69_digging;
  wire block70_out;
  wire [511:0] block71_q;
  wire [3:0] block72_out;
  wire block73_out;
  wire [2:0] block74_out_or_bitwise;
  wire block74_out_or_logical;
  wire [5:0] block74_out_not;
  wire block75_walk_left;
  wire block75_walk_right;
  wire block75_aaah;
  wire block75_digging;
  wire [7:0] block76_s;
  wire block76_overflow;
  wire block77_out;
  wire [7:0] block78_out;
  wire block79_walk_left;
  wire block79_walk_right;
  wire block79_aaah;
  wire block79_digging;
  wire block80_f;
  wire [15:0] block81_q;
  wire [7:0] block82_q;
  wire block83_cout;
  wire block83_sum;
  wire block84_Q;
  wire block85_p1y;
  wire block85_p2y;
  wire [2:0] block86_out_or_bitwise;
  wire block86_out_or_logical;
  wire [5:0] block86_out_not;
  wire [15:0] block87_q;
  wire [1:0] block88_pos;
  wire [3:0] block89_out;
  wire [7:0] block90_min;
  wire block91_out_and;
  wire block91_out_or;
  wire block91_out_xor;
  wire block91_out_nand;
  wire block91_out_nor;
  wire block91_out_xnor;
  wire block91_out_anotb;
  wire [7:0] block92_q;
  wire block93_z;
  wire block94_f;
  wire block95_walk_left;
  wire block95_walk_right;
  wire block95_aaah;
  wire block96_f;
  wire block97_out_and;
  wire block97_out_or;
  wire block97_out_xor;
  wire block97_out_nand;
  wire block97_out_nor;
  wire block97_out_xnor;
  wire block97_out_anotb;
  wire [7:0] block98_out;
  wire [24:0] block99_out;
  wire [15:0] block100_out;
  wire block101_out_assign;
  wire block101_out_alwaysblock;
  wire [15:0] block102_q;
  wire block103_out;
  wire block103_out_n;
  wire [2:0] block104_out_or_bitwise;
  wire block104_out_or_logical;
  wire [5:0] block104_out_not;
  wire [7:0] block105_out;
  wire [7:0] block106_q;
  wire [3:0] block107_out;
  wire block108_z;
  wire block109_cout;
  wire block109_sum;
  wire block110_q;
  wire block110_state;
  wire block111_f;
  wire block112_out_and;
  wire block112_out_or;
  wire block112_out_xor;
  wire block113_z;
  wire [7:0] block114_q;
  wire [1:0] block115_pos;
  wire [3:0] block116_out;
  wire block117_out;
  wire block118_out;
  wire [99:0] block119_out_both;
  wire [99:0] block119_out_any;
  wire [99:0] block119_out_different;
  wire [1:0] block120_next_state;
  wire block120_out;
  wire [7:0] block121_out;
  wire block122_q;
  wire block122_state;
  wire [7:0] block123_min;
  wire [31:0] block124_out;
  wire block125_q;
  wire block126_out;
  wire block127_heater;
  wire block127_aircon;
  wire block127_fan;
  wire block128_out;
  wire block129_done;
  wire block130_q;
  wire block130_state;
  wire [3:0] block131_q;
  wire [15:0] block132_q;
  wire block133_out;
  wire [31:0] block134_out;
  wire [7:0] block136_q;
  wire [1:0] block137_pos;
  wire block138_out_and;
  wire block138_out_or;
  wire block138_out_xor;
  wire block139_out;
  wire [2:0] block140_pos;
  wire [1:0] block141_next_state;
  wire block141_out;
  wire [7:0] block142_out;
  wire [7:0] block143_out;
  wire block144_out;
  wire [99:0] block145_out_both;
  wire [99:0] block145_out_any;
  wire [99:0] block145_out_different;
  wire [511:0] block146_q;
  wire block147_Q;
  wire block148_out;
  wire block149_cout;
  wire block149_sum;
  wire block150_aaah;
  wire block151_walk_left;
  wire block151_walk_right;
  wire block151_aaah;
  wire block151_digging;
  wire block152_z;
  wire [511:0] block153_q;
  wire block154_walk_left;
  wire block154_walk_right;
  wire block154_aaah;
  wire block154_digging;
  wire block155_out;
  wire block156_q;
  wire block157_out;
  wire block158_out;
  wire [1:0] block159_out;
  wire block160_z;
  wire [7:0] block161_q;
  wire [2:0] block162_pos;
  wire block163_q;
  wire [31:0] block164_predict_history;
  wire [15:0] block165_out;
  wire block167_walk_left;
  wire block167_walk_right;
  wire block167_aaah;
  wire [3:0] block168_q;
  wire block169_out_and;
  wire block169_out_or;
  wire block169_out_xor;
  wire [3:0] block170_out;
  wire block171_cout;
  wire block171_sum;
  wire [511:0] block172_q;
  wire [3:0] block173_out;
  wire block174_out_assign;
  wire block174_out_always_comb;
  wire block174_out_always_ff;
  wire [3:0] block175_out;
  wire block177_walk_left;
  wire block177_walk_right;
  wire block177_aaah;
  wire block177_digging;
  wire block178_z;
  wire block179_out;
  wire block180_out;
  wire block181_out_and;
  wire block181_out_or;
  wire block181_out_xor;
  wire block182_f;
  wire block183_done;
  wire block184_z;
  wire [2:0] block185_out_or_bitwise;
  wire block185_out_or_logical;
  wire [5:0] block185_out_not;
  wire block186_out;
  wire block187_out_assign;
  wire block187_out_always_comb;
  wire block187_out_always_ff;
  wire [511:0] block188_q;
  wire [31:0] block189_out;
  wire [1:0] block190_out;
  wire block191_q;
  wire block192_cout;
  wire block192_sum;
  wire [7:0] block193_s;
  wire block193_overflow;
  wire block194_out_xor;
  wire block195_Q;
  wire [31:0] block196_out;
  wire block197_out;
  wire block198_out;
  wire [511:0] block199_q;
  wire [24:0] block200_out;
  wire block201_z;
  wire block202_out;
  wire block203_q;
  wire block204_out_assign;
  wire block204_out_alwaysblock;
  wire block205_f;
  wire block206_out;
  wire [31:0] block207_predict_history;
  wire block208_out_assign;
  wire block208_out_always_comb;
  wire block208_out_always_ff;
  wire [24:0] block209_out;
  wire [31:0] block210_out;
  wire [3:0] block211_out;
  wire block211_valid;
  wire block212_f;
  wire [7:0] block213_out;
  wire block214_done;
  wire [7:0] block215_q;
  wire [3:0] block216_q;
  wire [7:0] block217_min;
  wire block218_out_xor;
  wire [7:0] block219_s;
  wire block219_overflow;
  wire block220_done;
  wire block221_heater;
  wire block221_aircon;
  wire block221_fan;
  wire block222_walk_left;
  wire block222_walk_right;
  wire block222_aaah;
  wire [99:0] block223_out;
  wire block224_Q;
  wire [1:0] block225_next_state;
  wire block225_out;
  wire block226_out;
  wire [2:0] block227_out_or_bitwise;
  wire block227_out_or_logical;
  wire [5:0] block227_out_not;
  wire [511:0] block228_q;
  wire block229_out_assign;
  wire block229_out_alwaysblock;
  wire [31:0] block230_out;
  wire [7:0] block231_q;
  wire [3:0] block232_out;
  wire block233_out;
  wire [7:0] block234_out;
  wire block236_out;
  wire [3:0] block237_out;
  wire block238_z;
  wire block239_p1y;
  wire block239_p2y;
  wire block240_done;
  wire [31:0] block241_predict_history;
  wire [15:0] block242_out;
  wire [3:0] block243_q;
  wire block244_out;
  wire block245_walk_left;
  wire block245_walk_right;
  wire block245_aaah;
  wire block245_digging;
  wire [3:0] block246_q;
  wire block248_out;
  wire [7:0] block249_out;
  wire block250_out_assign;
  wire block250_out_alwaysblock;
  wire [7:0] block251_q;
  wire [31:0] block252_out;
  wire [1:0] block253_out;
  wire block254_out_xor;
  wire [7:0] block255_out;
  wire block256_z;
  wire block257_out_and;
  wire block257_out_or;
  wire block257_out_xor;
  wire block257_out_nand;
  wire block257_out_nor;
  wire block257_out_xnor;
  wire [3:0] block260_out;
  wire block261_Q;

  ref_block1 u1 (
    .in(block1_in),
    .out_and(block1_out_and),
    .out_or(block1_out_or),
    .out_xor(block1_out_xor)
  );

  ref_block2 u2 (
    .code({block2_code_hi, block1_out_or}),
    .out(block2_out),
    .valid(block2_valid)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block1_out_xor}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .mode(block4_mode),
    .too_cold(block3_out[0]),
    .too_hot(block1_out_and),
    .fan_on(block2_valid),
    .heater(block4_heater),
    .aircon(block4_aircon),
    .fan(block4_fan)
  );

  ref_block5 u5 (
    .A(block5_A),
    .B({block5_B_hi, block4_fan}),
    .z(block5_z)
  );

  ref_block6 u6 (
    .a(block6_a),
    .b(block6_b),
    .c(block6_c),
    .d(block2_out[0]),
    .q(block6_q)
  );

  ref_block7 u7 (
    .mode(block7_mode),
    .too_cold(block6_q),
    .too_hot(block7_too_hot),
    .fan_on(block4_aircon),
    .heater(block7_heater),
    .aircon(block7_aircon),
    .fan(block7_fan)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_heater}),
    .out_and(),
    .out_or(),
    .out_xor(block8_out_xor)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block7_aircon}),
    .sel(block9_sel),
    .out(block9_out)
  );

  ref_block10 u10 (
    .a({block10_a_hi, block7_fan}),
    .b(block10_b),
    .s(block10_s),
    .overflow(block10_overflow)
  );

  ref_block11 u11 (
    .mode(block11_mode),
    .too_cold(block10_overflow),
    .too_hot(block9_out[0]),
    .fan_on(block8_out_xor),
    .heater(block11_heater),
    .aircon(block11_aircon),
    .fan(block11_fan)
  );

  ref_block12 u12 (
    .in({block12_in_hi, block5_z}),
    .out(block12_out)
  );

  ref_block13 u13 (
    .a({block13_a_hi, block11_aircon}),
    .b(block13_b),
    .out_or_bitwise(block13_out_or_bitwise),
    .out_or_logical(block13_out_or_logical),
    .out_not(block13_out_not)
  );

  ref_block14 u14 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block11_fan),
    .predict_taken(block14_predict_taken),
    .train_mispredicted(block13_out_or_bitwise[0]),
    .train_taken(block12_out[0]),
    .train_history({block14_train_history_hi, block11_heater}),
    .predict_history(block14_predict_history)
  );

  ref_block15 u15 (
    .in({block15_in_hi, block4_heater}),
    .out(block15_out)
  );

  ref_block16 u16 (
    .a(block13_out_not[0]),
    .b(block10_s[0]),
    .c(block15_out[0]),
    .d(block14_predict_history[0]),
    .out(block16_out),
    .out_n(block16_out_n)
  );

  ref_block17 u17 (
    .a(block16_out_n),
    .b(block16_out),
    .c(block13_out_or_logical),
    .d(block2_out[0]),
    .q(block17_q)
  );

  ref_block18 u18 (
    .a({block18_a_hi, block17_q}),
    .b(block18_b),
    .s(block18_s),
    .overflow(block18_overflow)
  );

  ref_block19 u19 (
    .in(block18_overflow),
    .state(block19_state),
    .next_state(block19_next_state),
    .out(block19_out)
  );

  ref_block20 u20 (
    .in(block19_next_state[0]),
    .state(block20_state),
    .next_state(block20_next_state),
    .out(block20_out)
  );

  ref_block21 u21 (
    .clk(clk),
    .reset(reset),
    .d({block21_d_hi, block20_out}),
    .q(block21_q)
  );

  ref_block22 u22 (
    .code(block21_q),
    .out(block22_out),
    .valid(block22_valid)
  );

  ref_block23 u23 (
    .a(block22_out[2:0]),
    .q(block23_q)
  );

  ref_block24 u24 (
    .a({block24_a_hi, block22_valid}),
    .q(block24_q)
  );

  ref_block25 u25 (
    .in(block18_s),
    .out(block25_out)
  );

  ref_block26 u26 (
    .in({block26_in_hi, block19_out}),
    .out(block26_out)
  );

  ref_block27 u27 (
    .clk(clk),
    .areset(reset),
    .bump_left(block23_q[0]),
    .bump_right(block25_out[0]),
    .walk_left(block27_walk_left),
    .walk_right(block27_walk_right)
  );

  ref_block28 u28 (
    .in({block28_in_hi, block27_walk_right}),
    .out(block28_out)
  );

  ref_block29 u29 (
    .clk(clk),
    .areset(reset),
    .bump_left(block20_next_state[0]),
    .bump_right(block26_out[0]),
    .ground(block28_out[0]),
    .walk_left(block29_walk_left),
    .walk_right(block29_walk_right),
    .aaah(block29_aaah)
  );

  ref_block30 u30 (
    .in(block24_q[7:0]),
    .out(block30_out)
  );

  ref_block31 u31 (
    .clk(clk),
    .reset(reset),
    .q(block31_q)
  );

  ref_block32 u32 (
    .a(block29_aaah),
    .b(block29_walk_right),
    .c(block30_out[0]),
    .d(block27_walk_left),
    .e(block32_e),
    .out(block32_out)
  );

  ref_block33 u33 (
    .a(block33_a),
    .b(block31_q[0]),
    .c(block29_walk_left),
    .d(block33_d),
    .out(block33_out)
  );

  ref_block34 u34 (
    .in(block32_out[0]),
    .state(block34_state),
    .next_state(block34_next_state),
    .out(block34_out)
  );

  ref_block35 u35 (
    .in({block35_in_hi, block34_next_state}),
    .out(block35_out)
  );

  ref_block36 u36 (
    .a(block36_a),
    .b(block36_b),
    .c(block36_c),
    .d(block34_out),
    .out(block36_out),
    .out_n(block36_out_n)
  );

  ref_block37 u37 (
    .clk(clk),
    .load(block37_load),
    .data({block37_data_hi, block33_out}),
    .q(block37_q)
  );

  ref_block38 u38 (
    .in({block38_in_hi, block36_out_n}),
    .out(block38_out)
  );

  ref_block39 u39 (
    .a(block37_q[0]),
    .b(block36_out),
    .c(block39_c),
    .out(block39_out)
  );

  ref_block40 u40 (
    .in(block38_out[2:0]),
    .out(block40_out)
  );

  ref_block41 u41 (
    .a(block40_out[0]),
    .b(block41_b),
    .c(block39_out),
    .d(block35_out[0]),
    .q(block41_q)
  );

  ref_block42 u42 (
    .clk(clk),
    .reset(reset),
    .in({block42_in_hi, block41_q}),
    .done(block42_done)
  );

  ref_block43 u43 (
    .clk(clk),
    .reset(reset),
    .in(block43_in),
    .out(block43_out)
  );

  ref_block44 u44 (
    .a(block43_out),
    .b(block39_out),
    .c(block44_c),
    .d(block26_out[0]),
    .q(block44_q)
  );

  ref_block45 u45 (
    .A({block45_A_hi, block44_q}),
    .B(block10_s[1:0]),
    .z(block45_z)
  );

  ref_block46 u46 (
    .in(block45_z),
    .state(block46_state),
    .next_state(block46_next_state),
    .out(block46_out)
  );

  ref_block47 u47 (
    .a(block46_out),
    .b(block46_next_state[0]),
    .c(block47_c),
    .d(block47_d),
    .out(block47_out)
  );

  ref_block48 u48 (
    .clk(clk),
    .areset(reset),
    .bump_left(block47_out),
    .bump_right(block36_out_n),
    .walk_left(block48_walk_left),
    .walk_right(block48_walk_right)
  );

  ref_block49 u49 (
    .clk(clk),
    .reset(reset),
    .in(block48_walk_left),
    .out(block49_out)
  );

  ref_block50 u50 (
    .clk(clk),
    .areset(reset),
    .bump_left(block48_walk_right),
    .bump_right(block50_bump_right),
    .walk_left(block50_walk_left),
    .walk_right(block50_walk_right)
  );

  ref_block51 u51 (
    .clk(clk),
    .areset(reset),
    .bump_left(block51_bump_left),
    .bump_right(block51_bump_right),
    .ground(block51_ground),
    .dig(block51_dig),
    .walk_left(block51_walk_left),
    .walk_right(block51_walk_right),
    .aaah(block51_aaah),
    .digging(block51_digging)
  );

  ref_block52 u52 (
    .a(block51_aaah),
    .b(block51_walk_right),
    .c(block51_walk_left),
    .out(block52_out)
  );

  ref_block53 u53 (
    .in(block53_in),
    .state({block53_state_hi, block51_digging}),
    .next_state(block53_next_state),
    .out(block53_out)
  );

  ref_block54 u54 (
    .a(block54_a),
    .b({block54_b_hi, block53_next_state}),
    .s(block54_s),
    .overflow(block54_overflow)
  );

  ref_block55 u55 (
    .in(block54_s[2:0]),
    .out(block55_out)
  );

  ref_block56 u56 (
    .code({block56_code_hi, block53_out}),
    .out(block56_out),
    .valid(block56_valid)
  );

  ref_block57 u57 (
    .clk(clk),
    .areset(reset),
    .bump_left(block57_bump_left),
    .bump_right(block57_bump_right),
    .ground(block57_ground),
    .dig(block57_dig),
    .walk_left(block57_walk_left),
    .walk_right(block57_walk_right),
    .aaah(block57_aaah),
    .digging(block57_digging)
  );

  ref_block58 u58 (
    .a(block58_a),
    .b(block58_b),
    .out_and(block58_out_and),
    .out_or(block58_out_or),
    .out_xor(block58_out_xor),
    .out_nand(block58_out_nand),
    .out_nor(block58_out_nor),
    .out_xnor(block58_out_xnor),
    .out_anotb(block58_out_anotb)
  );

  ref_block59 u59 (
    .in({block59_in_hi, block58_out_nor}),
    .out_and(),
    .out_or(),
    .out_xor(block59_out_xor)
  );

  ref_block60 u60 (
    .clk(clk),
    .reset(reset),
    .in({block60_in_hi, block58_out_xor}),
    .done(block60_done)
  );

  ref_block61 u61 (
    .clk(clk),
    .a(block58_out_nand),
    .b(block58_out_anotb),
    .out_assign(block61_out_assign),
    .out_always_comb(block61_out_always_comb),
    .out_always_ff(block61_out_always_ff)
  );

  ref_block62 u62 (
    .clk(clk),
    .areset(reset),
    .bump_left(block57_digging),
    .bump_right(block58_out_or),
    .walk_left(block62_walk_left),
    .walk_right(block62_walk_right)
  );

  ref_block63 u63 (
    .a(block54_overflow),
    .b(block61_out_always_ff),
    .c(block62_walk_right),
    .d(block61_out_assign),
    .out(block63_out),
    .out_n(block63_out_n)
  );

  ref_block64 u64 (
    .a({block64_a_hi, block58_out_xnor}),
    .b({block64_b_hi, block62_walk_left}),
    .out_or_bitwise(block64_out_or_bitwise),
    .out_or_logical(block64_out_or_logical),
    .out_not(block64_out_not)
  );

  ref_block65 u65 (
    .a(block57_walk_right),
    .b(block63_out),
    .c(block60_done),
    .d(block58_out_and),
    .e(block64_out_not[0]),
    .out(block65_out)
  );

  ref_block66 u66 (
    .x3(block65_out[0]),
    .x2(block66_x2),
    .x1(block61_out_always_comb),
    .f(block66_f)
  );

  ref_block67 u67 (
    .a({block67_a_hi, block66_f}),
    .b(block67_b),
    .s(block67_s),
    .overflow(block67_overflow)
  );

  ref_block68 u68 (
    .clk(clk),
    .reset(reset),
    .in(block59_out_xor),
    .out(block68_out)
  );

  ref_block69 u69 (
    .clk(clk),
    .areset(reset),
    .bump_left(block69_bump_left),
    .bump_right(block69_bump_right),
    .ground(block69_ground),
    .dig(block69_dig),
    .walk_left(block69_walk_left),
    .walk_right(block69_walk_right),
    .aaah(block69_aaah),
    .digging(block69_digging)
  );

  ref_block70 u70 (
    .a(block70_a),
    .b(block64_out_or_logical),
    .c(block69_walk_left),
    .d(block69_walk_right),
    .out(block70_out)
  );

  ref_block71 u71 (
    .clk(clk),
    .load(block71_load),
    .data({block71_data_hi, block69_digging}),
    .q(block71_q)
  );

  ref_block72 u72 (
    .in({block72_in_hi, block69_aaah}),
    .sel(block72_sel),
    .out(block72_out)
  );

  ref_block73 u73 (
    .in1(block71_q[0]),
    .in2(block67_overflow),
    .in3(block72_out[0]),
    .out(block73_out)
  );

  ref_block74 u74 (
    .a({block74_a_hi, block73_out}),
    .b({block74_b_hi, block68_out}),
    .out_or_bitwise(block74_out_or_bitwise),
    .out_or_logical(block74_out_or_logical),
    .out_not(block74_out_not)
  );

  ref_block75 u75 (
    .clk(clk),
    .areset(reset),
    .bump_left(block74_out_or_logical),
    .bump_right(block63_out_n),
    .ground(block75_ground),
    .dig(block74_out_or_bitwise[0]),
    .walk_left(block75_walk_left),
    .walk_right(block75_walk_right),
    .aaah(block75_aaah),
    .digging(block75_digging)
  );

  ref_block76 u76 (
    .a(block76_a),
    .b({block76_b_hi, block74_out_not}),
    .s(block76_s),
    .overflow(block76_overflow)
  );

  ref_block77 u77 (
    .a(block75_digging),
    .b(block75_aaah),
    .c(block76_overflow),
    .out(block77_out)
  );

  ref_block78 u78 (
    .in({block78_in_hi, block75_walk_right}),
    .out(block78_out)
  );

  ref_block79 u79 (
    .clk(clk),
    .areset(reset),
    .bump_left(block77_out),
    .bump_right(block76_s[0]),
    .ground(block79_ground),
    .dig(block75_walk_left),
    .walk_left(block79_walk_left),
    .walk_right(block79_walk_right),
    .aaah(block79_aaah),
    .digging(block79_digging)
  );

  ref_block80 u80 (
    .x3(block79_walk_left),
    .x2(block78_out[0]),
    .x1(block79_walk_right),
    .f(block80_f)
  );

  ref_block81 u81 (
    .a({block81_a_hi, block70_out}),
    .q(block81_q)
  );

  ref_block82 u82 (
    .clk(clk),
    .reset(reset),
    .d(block81_q[7:0]),
    .q(block82_q)
  );

  ref_block83 u83 (
    .a(block82_q[0]),
    .b(block79_digging),
    .cin(block80_f),
    .cout(block83_cout),
    .sum(block83_sum)
  );

  ref_block84 u84 (
    .clk(clk),
    .j(block84_j),
    .k(block83_cout),
    .Q(block84_Q)
  );

  ref_block85 u85 (
    .p1a(block79_aaah),
    .p1b(block85_p1b),
    .p1c(block83_sum),
    .p1d(block85_p1d),
    .p1e(block85_p1e),
    .p1f(block85_p1f),
    .p2a(block85_p2a),
    .p2b(block85_p2b),
    .p2c(block84_Q),
    .p2d(block75_walk_left),
    .p1y(block85_p1y),
    .p2y(block85_p2y)
  );

  ref_block86 u86 (
    .a({block86_a_hi, block85_p2y}),
    .b(block86_b),
    .out_or_bitwise(block86_out_or_bitwise),
    .out_or_logical(block86_out_or_logical),
    .out_not(block86_out_not)
  );

  ref_block87 u87 (
    .a({block87_a_hi, block86_out_or_logical}),
    .q(block87_q)
  );

  ref_block88 u88 (
    .in(block87_q[3:0]),
    .pos(block88_pos)
  );

  ref_block89 u89 (
    .in({block89_in_hi, block86_out_not}),
    .sel({block89_sel_hi, block88_pos}),
    .out(block89_out)
  );

  ref_block90 u90 (
    .a(block90_a),
    .b(block90_b),
    .c(block90_c),
    .d({block90_d_hi, block85_p1y}),
    .min(block90_min)
  );

  ref_block91 u91 (
    .a(block86_out_or_bitwise[0]),
    .b(block91_b),
    .out_and(block91_out_and),
    .out_or(block91_out_or),
    .out_xor(block91_out_xor),
    .out_nand(block91_out_nand),
    .out_nor(block91_out_nor),
    .out_xnor(block91_out_xnor),
    .out_anotb(block91_out_anotb)
  );

  ref_block92 u92 (
    .clk(clk),
    .reset(reset),
    .d({block92_d_hi, block91_out_and}),
    .q(block92_q)
  );

  ref_block93 u93 (
    .x(block93_x),
    .y(block91_out_nand),
    .z(block93_z)
  );

  ref_block94 u94 (
    .x3(block91_out_or),
    .x2(block90_min[0]),
    .x1(block94_x1),
    .f(block94_f)
  );

  ref_block95 u95 (
    .clk(clk),
    .areset(reset),
    .bump_left(block91_out_xor),
    .bump_right(block91_out_nor),
    .ground(block95_ground),
    .walk_left(block95_walk_left),
    .walk_right(block95_walk_right),
    .aaah(block95_aaah)
  );

  ref_block96 u96 (
    .x3(block89_out[0]),
    .x2(block96_x2),
    .x1(block92_q[0]),
    .f(block96_f)
  );

  ref_block97 u97 (
    .a(block94_f),
    .b(block95_aaah),
    .out_and(block97_out_and),
    .out_or(block97_out_or),
    .out_xor(block97_out_xor),
    .out_nand(block97_out_nand),
    .out_nor(block97_out_nor),
    .out_xnor(block97_out_xnor),
    .out_anotb(block97_out_anotb)
  );

  ref_block98 u98 (
    .in({block98_in_hi, block97_out_or}),
    .out(block98_out)
  );

  ref_block99 u99 (
    .a(block99_a),
    .b(block97_out_nand),
    .c(block95_walk_left),
    .d(block99_d),
    .e(block95_walk_right),
    .out(block99_out)
  );

  ref_block100 u100 (
    .a({block100_a_hi, block97_out_nor}),
    .b({block100_b_hi, block93_z}),
    .c(block99_out[15:0]),
    .d({block100_d_hi, block91_out_anotb}),
    .e({block100_e_hi, block97_out_and}),
    .f({block100_f_hi, block91_out_xnor}),
    .g({block100_g_hi, block97_out_anotb}),
    .h(block100_h),
    .i({block100_i_hi, block97_out_xnor}),
    .sel({block100_sel_hi, block96_f}),
    .out(block100_out)
  );

  ref_block101 u101 (
    .a(block101_a),
    .b(block97_out_xor),
    .out_assign(block101_out_assign),
    .out_alwaysblock(block101_out_alwaysblock)
  );

  ref_block102 u102 (
    .a(block100_out[2:0]),
    .q(block102_q)
  );

  ref_block103 u103 (
    .a(block103_a),
    .b(block102_q[0]),
    .c(block98_out[0]),
    .d(block101_out_alwaysblock),
    .out(block103_out),
    .out_n(block103_out_n)
  );

  ref_block104 u104 (
    .a(block104_a),
    .b({block104_b_hi, block103_out_n}),
    .out_or_bitwise(block104_out_or_bitwise),
    .out_or_logical(block104_out_or_logical),
    .out_not(block104_out_not)
  );

  ref_block105 u105 (
    .in({block105_in_hi, block104_out_not}),
    .out(block105_out)
  );

  ref_block106 u106 (
    .clk(clk),
    .reset(reset),
    .d({block106_d_hi, block101_out_assign}),
    .q(block106_q)
  );

  ref_block107 u107 (
    .in({block107_in_hi, block105_out}),
    .sel({block107_sel_hi, block104_out_or_logical}),
    .out(block107_out)
  );

  ref_block108 u108 (
    .A(block108_A),
    .B(block107_out[1:0]),
    .z(block108_z)
  );

  ref_block109 u109 (
    .a(block106_q[0]),
    .b(block109_b),
    .cin(block109_cin),
    .cout(block109_cout),
    .sum(block109_sum)
  );

  ref_block110 u110 (
    .clk(clk),
    .a(block110_a),
    .b(block109_cout),
    .q(block110_q),
    .state(block110_state)
  );

  ref_block111 u111 (
    .x3(block110_q),
    .x2(block110_state),
    .x1(block111_x1),
    .f(block111_f)
  );

  ref_block112 u112 (
    .in({block112_in_hi, block104_out_or_bitwise}),
    .out_and(block112_out_and),
    .out_or(block112_out_or),
    .out_xor(block112_out_xor)
  );

  ref_block113 u113 (
    .clk(clk),
    .x(block108_z),
    .z(block113_z)
  );

  ref_block114 u114 (
    .clk(clk),
    .areset(reset),
    .d({block114_d_hi, block103_out}),
    .q(block114_q)
  );

  ref_block115 u115 (
    .in({block115_in_hi, block112_out_and}),
    .pos(block115_pos)
  );

  ref_block116 u116 (
    .sel(block116_sel),
    .data0({block116_data0_hi, block112_out_xor}),
    .data1(block116_data1),
    .data2(block116_data2),
    .data3({block116_data3_hi, block109_sum}),
    .data4({block116_data4_hi, block113_z}),
    .data5(block116_data5),
    .out(block116_out)
  );

  ref_block117 u117 (
    .a(block114_q[0]),
    .b(block111_f),
    .c(block115_pos[0]),
    .out(block117_out)
  );

  ref_block118 u118 (
    .clk(clk),
    .reset(reset),
    .in(block116_out[0]),
    .out(block118_out)
  );

  ref_block119 u119 (
    .in({block119_in_hi, block117_out}),
    .out_both(block119_out_both),
    .out_any(block119_out_any),
    .out_different(block119_out_different)
  );

  ref_block120 u120 (
    .in(block118_out),
    .state(block120_state),
    .next_state(block120_next_state),
    .out(block120_out)
  );

  ref_block121 u121 (
    .in({block121_in_hi, block119_out_any}),
    .out(block121_out)
  );

  ref_block122 u122 (
    .clk(clk),
    .a(block112_out_or),
    .b(block120_out),
    .q(block122_q),
    .state(block122_state)
  );

  ref_block123 u123 (
    .a(block121_out),
    .b({block123_b_hi, block122_state}),
    .c(block123_c),
    .d(block123_d),
    .min(block123_min)
  );

  ref_block124 u124 (
    .in({block124_in_hi, block123_min}),
    .out(block124_out)
  );

  ref_block125 u125 (
    .a(block124_out[0]),
    .b(block119_out_both[0]),
    .c(block120_next_state[0]),
    .d(block119_out_different[0]),
    .q(block125_q)
  );

  ref_block126 u126 (
    .a(block122_q),
    .b(block126_b),
    .c(block125_q),
    .d(block113_z),
    .out(block126_out)
  );

  ref_block127 u127 (
    .mode(block126_out),
    .too_cold(block127_too_cold),
    .too_hot(block127_too_hot),
    .fan_on(block104_out_not[0]),
    .heater(block127_heater),
    .aircon(block127_aircon),
    .fan(block127_fan)
  );

  ref_block128 u128 (
    .clk(clk),
    .reset(reset),
    .in(block127_heater),
    .out(block128_out)
  );

  ref_block129 u129 (
    .clk(clk),
    .reset(reset),
    .in({block129_in_hi, block127_aircon}),
    .done(block129_done)
  );

  ref_block130 u130 (
    .clk(clk),
    .a(block129_done),
    .b(block127_fan),
    .q(block130_q),
    .state(block130_state)
  );

  ref_block131 u131 (
    .clk(clk),
    .reset(reset),
    .q(block131_q)
  );

  ref_block132 u132 (
    .a(block131_q[2:0]),
    .q(block132_q)
  );

  ref_block133 u133 (
    .in1(block128_out),
    .in2(block130_state),
    .in3(block133_in3),
    .out(block133_out)
  );

  ref_block134 u134 (
    .in({block134_in_hi, block130_q}),
    .out(block134_out)
  );

  ref_block135 u135 (
    .in(block134_out),
    .out(block135_out)
  );

  ref_block136 u136 (
    .clk(clk),
    .areset(reset),
    .d(block132_q[7:0]),
    .q(block136_q)
  );

  ref_block137 u137 (
    .in(block137_in),
    .pos(block137_pos)
  );

  ref_block138 u138 (
    .in({block138_in_hi, block137_pos}),
    .out_and(block138_out_and),
    .out_or(block138_out_or),
    .out_xor(block138_out_xor)
  );

  ref_block139 u139 (
    .in1(block138_out_xor),
    .in2(block139_in2),
    .in3(block133_out),
    .out(block139_out)
  );

  ref_block140 u140 (
    .in({block140_in_hi, block138_out_and}),
    .pos(block140_pos)
  );

  ref_block141 u141 (
    .in(block136_q[0]),
    .state(block141_state),
    .next_state(block141_next_state),
    .out(block141_out)
  );

  ref_block142 u142 (
    .in({block142_in_hi, block140_pos}),
    .out(block142_out)
  );

  ref_block143 u143 (
    .in({block143_in_hi, block141_out}),
    .out(block143_out)
  );

  ref_block144 u144 (
    .a(block143_out[0]),
    .b(block141_next_state[0]),
    .c(block138_out_or),
    .d(block144_d),
    .out(block144_out)
  );

  ref_block145 u145 (
    .in({block145_in_hi, block142_out}),
    .out_both(block145_out_both),
    .out_any(block145_out_any),
    .out_different(block145_out_different)
  );

  ref_block146 u146 (
    .clk(clk),
    .load(block145_out_both[0]),
    .data({block146_data_hi, block139_out}),
    .q(block146_q)
  );

  ref_block147 u147 (
    .clk(clk),
    .j(block147_j),
    .k(block146_q[0]),
    .Q(block147_Q)
  );

  ref_block148 u148 (
    .a(block145_out_different[0]),
    .b(block144_out),
    .c(block148_c),
    .out(block148_out)
  );

  ref_block149 u149 (
    .a(block148_out),
    .b(block147_Q),
    .cin(block145_out_any[0]),
    .cout(block149_cout),
    .sum(block149_sum)
  );

  ref_block150 u150 (
    .clk(clk),
    .areset(reset),
    .bump_left(block149_cout),
    .bump_right(block149_sum),
    .ground(block150_ground),
    .dig(block150_dig),
    .walk_left(block150_walk_left),
    .walk_right(block150_walk_right),
    .aaah(block150_aaah),
    .digging(block150_digging)
  );

  ref_block151 u151 (
    .clk(clk),
    .areset(reset),
    .bump_left(block151_bump_left),
    .bump_right(block151_bump_right),
    .ground(block151_ground),
    .dig(block151_dig),
    .walk_left(block151_walk_left),
    .walk_right(block151_walk_right),
    .aaah(block151_aaah),
    .digging(block151_digging)
  );

  ref_block152 u152 (
    .A(block152_A),
    .B({block152_B_hi, block151_aaah}),
    .z(block152_z)
  );

  ref_block153 u153 (
    .clk(clk),
    .load(block152_z),
    .data({block153_data_hi, block151_walk_right}),
    .q(block153_q)
  );

  ref_block154 u154 (
    .clk(clk),
    .areset(reset),
    .bump_left(block154_bump_left),
    .bump_right(block154_bump_right),
    .ground(block154_ground),
    .dig(block150_aaah),
    .walk_left(block154_walk_left),
    .walk_right(block154_walk_right),
    .aaah(block154_aaah),
    .digging(block154_digging)
  );

  ref_block155 u155 (
    .clk(clk),
    .areset(reset),
    .in(block154_walk_left),
    .out(block155_out)
  );

  ref_block156 u156 (
    .a(block151_digging),
    .b(block156_b),
    .c(block154_walk_right),
    .d(block151_walk_left),
    .q(block156_q)
  );

  ref_block157 u157 (
    .a(block154_aaah),
    .b(block154_digging),
    .c(block155_out),
    .d(block153_q[0]),
    .out(block157_out)
  );

  ref_block158 u158 (
    .a(block157_out),
    .b(block156_q),
    .c(block131_q[0]),
    .d(block91_out_xor),
    .out(block158_out)
  );

  ref_block159 u159 (
    .in({block159_in_hi, block158_out}),
    .out(block159_out)
  );

  ref_block160 u160 (
    .clk(clk),
    .x(block159_out[0]),
    .z(block160_z)
  );

  ref_block161 u161 (
    .clk(clk),
    .reset(reset),
    .d({block161_d_hi, block160_z}),
    .q(block161_q)
  );

  ref_block162 u162 (
    .in(block161_q),
    .pos(block162_pos)
  );

  ref_block163 u163 (
    .a(block162_pos[0]),
    .b(block129_done),
    .c(block163_c),
    .d(block163_d),
    .q(block163_q)
  );

  ref_block164 u164 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block163_q),
    .predict_taken(block20_out),
    .train_mispredicted(block18_overflow),
    .train_taken(block76_overflow),
    .train_history(block164_train_history),
    .predict_history(block164_predict_history)
  );

  ref_block165 u165 (
    .a(block165_a),
    .b(block164_predict_history[15:0]),
    .c({block165_c_hi, block101_out_assign}),
    .d(block165_d),
    .e({block165_e_hi, block154_walk_left}),
    .f(block165_f),
    .g(block165_g),
    .h({block165_h_hi, block149_sum}),
    .i({block165_i_hi, block131_q}),
    .sel(block12_out[3:0]),
    .out(block165_out)
  );

  ref_block166 u166 (
    .clk(clk),
    .j(block165_out[0]),
    .k(block110_q),
    .Q(block166_Q)
  );

  ref_block167 u167 (
    .clk(clk),
    .areset(reset),
    .bump_left(block167_bump_left),
    .bump_right(block167_bump_right),
    .ground(block167_ground),
    .walk_left(block167_walk_left),
    .walk_right(block167_walk_right),
    .aaah(block167_aaah)
  );

  ref_block168 u168 (
    .clk(clk),
    .reset(reset),
    .q(block168_q)
  );

  ref_block169 u169 (
    .in({block169_in_hi, block167_walk_right}),
    .out_and(block169_out_and),
    .out_or(block169_out_or),
    .out_xor(block169_out_xor)
  );

  ref_block170 u170 (
    .in({block170_in_hi, block168_q}),
    .sel({block170_sel_hi, block169_out_xor}),
    .out(block170_out)
  );

  ref_block171 u171 (
    .a(block169_out_and),
    .b(block169_out_or),
    .cin(block167_aaah),
    .cout(block171_cout),
    .sum(block171_sum)
  );

  ref_block172 u172 (
    .clk(clk),
    .load(block172_load),
    .data({block172_data_hi, block170_out}),
    .q(block172_q)
  );

  ref_block173 u173 (
    .sel(block172_q[2:0]),
    .data0(block173_data0),
    .data1({block173_data1_hi, block171_sum}),
    .data2({block173_data2_hi, block171_cout}),
    .data3(block173_data3),
    .data4({block173_data4_hi, block167_walk_left}),
    .data5({block173_data5_hi, block73_out}),
    .out(block173_out)
  );

  ref_block174 u174 (
    .clk(clk),
    .a(block173_out[0]),
    .b(block51_walk_right),
    .out_assign(block174_out_assign),
    .out_always_comb(block174_out_always_comb),
    .out_always_ff(block174_out_always_ff)
  );

  ref_block175 u175 (
    .in({block175_in_hi, block174_out_always_comb}),
    .sel({block175_sel_hi, block174_out_assign}),
    .out(block175_out)
  );

  ref_block176 u176 (
    .a(block175_out[0]),
    .b(block174_out_always_ff),
    .c(block176_c),
    .out(block176_out)
  );

  ref_block177 u177 (
    .clk(clk),
    .areset(reset),
    .bump_left(block177_bump_left),
    .bump_right(block177_bump_right),
    .ground(block177_ground),
    .dig(block177_dig),
    .walk_left(block177_walk_left),
    .walk_right(block177_walk_right),
    .aaah(block177_aaah),
    .digging(block177_digging)
  );

  ref_block178 u178 (
    .x(block177_aaah),
    .y(block178_y),
    .z(block178_z)
  );

  ref_block179 u179 (
    .in1(block179_in1),
    .in2(block178_z),
    .in3(block177_digging),
    .out(block179_out)
  );

  ref_block180 u180 (
    .clk(clk),
    .areset(reset),
    .in(block179_out),
    .out(block180_out)
  );

  ref_block181 u181 (
    .in({block181_in_hi, block180_out}),
    .out_and(block181_out_and),
    .out_or(block181_out_or),
    .out_xor(block181_out_xor)
  );

  ref_block182 u182 (
    .x({block182_x_hi, block181_out_and}),
    .f(block182_f)
  );

  ref_block183 u183 (
    .clk(clk),
    .reset(reset),
    .in({block183_in_hi, block181_out_xor}),
    .done(block183_done)
  );

  ref_block184 u184 (
    .x(block177_walk_left),
    .y(block184_y),
    .z(block184_z)
  );

  ref_block185 u185 (
    .a(block185_a),
    .b({block185_b_hi, block182_f}),
    .out_or_bitwise(block185_out_or_bitwise),
    .out_or_logical(block185_out_or_logical),
    .out_not(block185_out_not)
  );

  ref_block186 u186 (
    .a(block181_out_or),
    .b(block186_b),
    .c(block185_out_or_bitwise[0]),
    .out(block186_out)
  );

  ref_block187 u187 (
    .clk(clk),
    .a(block185_out_not[0]),
    .b(block186_out),
    .out_assign(block187_out_assign),
    .out_always_comb(block187_out_always_comb),
    .out_always_ff(block187_out_always_ff)
  );

  ref_block188 u188 (
    .clk(clk),
    .load(block188_load),
    .data({block188_data_hi, block187_out_always_ff}),
    .q(block188_q)
  );

  ref_block189 u189 (
    .in({block189_in_hi, block185_out_or_logical}),
    .out(block189_out)
  );

  ref_block190 u190 (
    .in({block190_in_hi, block184_z}),
    .out(block190_out)
  );

  ref_block191 u191 (
    .a(block191_a),
    .b(block190_out[0]),
    .c(block188_q[0]),
    .d(block187_out_assign),
    .q(block191_q)
  );

  ref_block192 u192 (
    .a(block183_done),
    .b(block187_out_always_comb),
    .cin(block189_out[0]),
    .cout(block192_cout),
    .sum(block192_sum)
  );

  ref_block193 u193 (
    .a({block193_a_hi, block177_walk_right}),
    .b({block193_b_hi, block192_cout}),
    .s(block193_s),
    .overflow(block193_overflow)
  );

  ref_block194 u194 (
    .in({block194_in_hi, block193_s}),
    .out_and(),
    .out_or(),
    .out_xor(block194_out_xor)
  );

  ref_block195 u195 (
    .clk(clk),
    .j(block193_overflow),
    .k(block192_sum),
    .Q(block195_Q)
  );

  ref_block196 u196 (
    .in({block196_in_hi, block194_out_xor}),
    .out(block196_out)
  );

  ref_block197 u197 (
    .a(block196_out[0]),
    .b(block191_q),
    .c(block195_Q),
    .d(block154_digging),
    .out(block197_out)
  );

  ref_block198 u198 (
    .a(block198_a),
    .b(block198_b),
    .c(block197_out),
    .d(block177_digging),
    .out(block198_out)
  );

  ref_block199 u199 (
    .clk(clk),
    .load(block199_load),
    .data({block199_data_hi, block198_out}),
    .q(block199_q)
  );

  ref_block200 u200 (
    .a(block200_a),
    .b(block199_q[0]),
    .c(block34_next_state[0]),
    .d(block200_d),
    .e(block61_out_assign),
    .out(block200_out)
  );

  ref_block201 u201 (
    .A(block201_A),
    .B(block200_out[1:0]),
    .z(block201_z)
  );

  ref_block202 u202 (
    .in1(block201_z),
    .in2(block202_in2),
    .in3(block178_z),
    .out(block202_out)
  );

  ref_block203 u203 (
    .a(block203_a),
    .b(block202_out),
    .c(block100_out[0]),
    .d(block203_d),
    .q(block203_q)
  );

  ref_block204 u204 (
    .a(block204_a),
    .b(block203_q),
    .out_assign(block204_out_assign),
    .out_alwaysblock(block204_out_alwaysblock)
  );

  ref_block205 u205 (
    .x3(block204_out_alwaysblock),
    .x2(block205_x2),
    .x1(block204_out_assign),
    .f(block205_f)
  );

  ref_block206 u206 (
    .clk(clk),
    .reset(reset),
    .in(block205_f),
    .out(block206_out)
  );

  ref_block207 u207 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block207_predict_valid),
    .predict_taken(block206_out),
    .train_mispredicted(block207_train_mispredicted),
    .train_taken(block74_out_not[0]),
    .train_history({block207_train_history_hi, block201_z}),
    .predict_history(block207_predict_history)
  );

  ref_block208 u208 (
    .clk(clk),
    .a(block208_a),
    .b(block207_predict_history[0]),
    .out_assign(block208_out_assign),
    .out_always_comb(block208_out_always_comb),
    .out_always_ff(block208_out_always_ff)
  );

  ref_block209 u209 (
    .a(block208_out_assign),
    .b(block208_out_always_ff),
    .c(block208_out_always_comb),
    .d(block7_aircon),
    .e(block165_out[0]),
    .out(block209_out)
  );

  ref_block210 u210 (
    .in({block210_in_hi, block209_out}),
    .out(block210_out)
  );

  ref_block211 u211 (
    .code(block210_out[7:0]),
    .out(block211_out),
    .valid(block211_valid)
  );

  ref_block212 u212 (
    .x({block212_x_hi, block211_valid}),
    .f(block212_f)
  );

  ref_block213 u213 (
    .in({block213_in_hi, block211_out}),
    .out(block213_out)
  );

  ref_block214 u214 (
    .clk(clk),
    .reset(reset),
    .in({block214_in_hi, block212_f}),
    .done(block214_done)
  );

  ref_block215 u215 (
    .clk(clk),
    .areset(reset),
    .d(block213_out),
    .q(block215_q)
  );

  ref_block216 u216 (
    .clk(clk),
    .reset(reset),
    .q(block216_q)
  );

  ref_block217 u217 (
    .a(block215_q),
    .b({block217_b_hi, block214_done}),
    .c({block217_c_hi, block216_q}),
    .d(block217_d),
    .min(block217_min)
  );

  ref_block218 u218 (
    .in({block218_in_hi, block217_min}),
    .out_and(),
    .out_or(),
    .out_xor(block218_out_xor)
  );

  ref_block219 u219 (
    .a({block219_a_hi, block218_out_xor}),
    .b(block219_b),
    .s(block219_s),
    .overflow(block219_overflow)
  );

  ref_block220 u220 (
    .clk(clk),
    .reset(reset),
    .in({block220_in_hi, block219_overflow}),
    .done(block220_done)
  );

  ref_block221 u221 (
    .mode(block220_done),
    .too_cold(block219_s[0]),
    .too_hot(block221_too_hot),
    .fan_on(block86_out_not[0]),
    .heater(block221_heater),
    .aircon(block221_aircon),
    .fan(block221_fan)
  );

  ref_block222 u222 (
    .clk(clk),
    .areset(reset),
    .bump_left(block221_aircon),
    .bump_right(block221_heater),
    .ground(block221_fan),
    .walk_left(block222_walk_left),
    .walk_right(block222_walk_right),
    .aaah(block222_aaah)
  );

  ref_block223 u223 (
    .in({block223_in_hi, block222_walk_left}),
    .out(block223_out)
  );

  ref_block224 u224 (
    .clk(clk),
    .j(block224_j),
    .k(block222_walk_right),
    .Q(block224_Q)
  );

  ref_block225 u225 (
    .in(block224_Q),
    .state(block223_out[1:0]),
    .next_state(block225_next_state),
    .out(block225_out)
  );

  ref_block226 u226 (
    .clk(clk),
    .areset(reset),
    .in(block225_next_state[0]),
    .out(block226_out)
  );

  ref_block227 u227 (
    .a(block227_a),
    .b({block227_b_hi, block222_aaah}),
    .out_or_bitwise(block227_out_or_bitwise),
    .out_or_logical(block227_out_or_logical),
    .out_not(block227_out_not)
  );

  ref_block228 u228 (
    .clk(clk),
    .load(block226_out),
    .data({block228_data_hi, block225_out}),
    .q(block228_q)
  );

  ref_block229 u229 (
    .a(block227_out_or_logical),
    .b(block227_out_not[0]),
    .out_assign(block229_out_assign),
    .out_alwaysblock(block229_out_alwaysblock)
  );

  ref_block230 u230 (
    .in(block228_q[31:0]),
    .out(block230_out)
  );

  ref_block231 u231 (
    .clk(clk),
    .reset(reset),
    .d(block230_out[7:0]),
    .q(block231_q)
  );

  ref_block232 u232 (
    .sel({block232_sel_hi, block229_out_alwaysblock}),
    .data0(block232_data0),
    .data1({block232_data1_hi, block227_out_or_bitwise}),
    .data2({block232_data2_hi, block229_out_assign}),
    .data3(block231_q[3:0]),
    .data4({block232_data4_hi, block75_digging}),
    .data5(block232_data5),
    .out(block232_out)
  );

  ref_block233 u233 (
    .in1(block232_out[0]),
    .in2(block75_walk_left),
    .in3(block233_in3),
    .out(block233_out)
  );

  ref_block234 u234 (
    .in({block234_in_hi, block233_out}),
    .out(block234_out)
  );

  ref_block235 u235 (
    .a(block234_out[0]),
    .b(block104_out_or_logical),
    .c(block6_q),
    .d(block64_out_or_bitwise[0]),
    .e(block235_e),
    .out(block235_out)
  );

  ref_block236 u236 (
    .clk(clk),
    .reset(reset),
    .in(block236_in),
    .out(block236_out)
  );

  ref_block237 u237 (
    .sel({block237_sel_hi, block236_out}),
    .data0(block78_out[3:0]),
    .data1({block237_data1_hi, block214_done}),
    .data2({block237_data2_hi, block205_f}),
    .data3({block237_data3_hi, block159_out}),
    .data4(block237_data4),
    .data5({block237_data5_hi, block177_digging}),
    .out(block237_out)
  );

  ref_block238 u238 (
    .clk(clk),
    .x(block237_out[0]),
    .z(block238_z)
  );

  ref_block239 u239 (
    .p1a(block238_z),
    .p1b(block233_out),
    .p1c(block185_out_or_bitwise[0]),
    .p1d(block72_out[0]),
    .p1e(block239_p1e),
    .p1f(block239_p1f),
    .p2a(block222_walk_left),
    .p2b(block35_out[0]),
    .p2c(block121_out[0]),
    .p2d(block239_p2d),
    .p1y(block239_p1y),
    .p2y(block239_p2y)
  );

  ref_block240 u240 (
    .clk(clk),
    .reset(reset),
    .in({block240_in_hi, block239_p2y}),
    .done(block240_done)
  );

  ref_block241 u241 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block240_done),
    .predict_taken(block239_p1y),
    .train_mispredicted(block100_out[0]),
    .train_taken(block99_out[0]),
    .train_history({block241_train_history_hi, block184_z}),
    .predict_history(block241_predict_history)
  );

  ref_block242 u242 (
    .a(block242_a),
    .b(block241_predict_history[15:0]),
    .c({block242_c_hi, block85_p1y}),
    .d({block242_d_hi, block120_out}),
    .e({block242_e_hi, block222_walk_right}),
    .f(block242_f),
    .g(block241_predict_history[15:0]),
    .h({block242_h_hi, block194_out_xor}),
    .i(block242_i),
    .sel({block242_sel_hi, block218_out_xor}),
    .out(block242_out)
  );

  ref_block243 u243 (
    .clk(clk),
    .reset(reset),
    .q(block243_q)
  );

  ref_block244 u244 (
    .a(block242_out[0]),
    .b(block243_q[0]),
    .c(block174_out_always_ff),
    .d(block167_aaah),
    .out(block244_out)
  );

  ref_block245 u245 (
    .clk(clk),
    .areset(reset),
    .bump_left(block244_out),
    .bump_right(block204_out_alwaysblock),
    .ground(block149_cout),
    .dig(block208_out_always_ff),
    .walk_left(block245_walk_left),
    .walk_right(block245_walk_right),
    .aaah(block245_aaah),
    .digging(block245_digging)
  );

  ref_block246 u246 (
    .clk(clk),
    .reset(reset),
    .q(block246_q)
  );

  ref_block247 u247 (
    .a(block246_q[0]),
    .b(block245_walk_right),
    .c(block247_c),
    .d(block245_walk_left),
    .e(block245_aaah),
    .out(block247_out)
  );

  ref_block248 u248 (
    .clk(clk),
    .areset(reset),
    .in(block248_in),
    .out(block248_out)
  );

  ref_block249 u249 (
    .in({block249_in_hi, block245_digging}),
    .out(block249_out)
  );

  ref_block250 u250 (
    .a(block249_out[0]),
    .b(block248_out),
    .out_assign(block250_out_assign),
    .out_alwaysblock(block250_out_alwaysblock)
  );

  ref_block251 u251 (
    .clk(clk),
    .areset(reset),
    .d({block251_d_hi, block250_out_assign}),
    .q(block251_q)
  );

  ref_block252 u252 (
    .in({block252_in_hi, block250_out_alwaysblock}),
    .out(block252_out)
  );

  ref_block253 u253 (
    .in(block251_q[2:0]),
    .out(block253_out)
  );

  ref_block254 u254 (
    .in({block254_in_hi, block253_out}),
    .out_and(),
    .out_or(),
    .out_xor(block254_out_xor)
  );

  ref_block255 u255 (
    .in({block255_in_hi, block254_out_xor}),
    .out(block255_out)
  );

  ref_block256 u256 (
    .x(block252_out[0]),
    .y(block255_out[0]),
    .z(block256_z)
  );

  ref_block257 u257 (
    .a(block257_a),
    .b(block256_z),
    .out_and(block257_out_and),
    .out_or(block257_out_or),
    .out_xor(block257_out_xor),
    .out_nand(block257_out_nand),
    .out_nor(block257_out_nor),
    .out_xnor(block257_out_xnor),
    .out_anotb(block257_out_anotb)
  );

  ref_block258 u258 (
    .x({block258_x_hi, block257_out_xor}),
    .f(block258_f)
  );

  ref_block259 u259 (
    .clk(clk),
    .areset(reset),
    .bump_left(block259_bump_left),
    .bump_right(block257_out_xnor),
    .walk_left(block259_walk_left),
    .walk_right(block259_walk_right)
  );

  ref_block260 u260 (
    .in(block260_in),
    .sel({block260_sel_hi, block257_out_and}),
    .out(block260_out)
  );

  ref_block261 u261 (
    .clk(clk),
    .j(block257_out_nor),
    .k(block261_k),
    .Q(block261_Q)
  );

  ref_block262 u262 (
    .in(block260_out[2:0]),
    .out(block262_out)
  );

  ref_block263 u263 (
    .in({block263_in_hi, block257_out_or}),
    .pos(block263_pos)
  );

  ref_block264 u264 (
    .a(block264_a),
    .b({block264_b_hi, block261_Q}),
    .out_or_bitwise(block264_out_or_bitwise),
    .out_or_logical(block264_out_or_logical),
    .out_not(block264_out_not)
  );

  ref_block265 u265 (
    .clk(clk),
    .a(block257_out_nand),
    .b(block265_b),
    .out_assign(block265_out_assign),
    .out_always_comb(block265_out_always_comb),
    .out_always_ff(block265_out_always_ff)
  );

endmodule
