module ref_block1 (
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

module ref_block2 (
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
        h_r = 1'b1;
        a_r = too_hot;
      end
    endcase
  end

  assign heater = h_r;
  assign aircon = a_r;
  assign fan = h_r | a_r | fan_on;

endmodule

module ref_block3 (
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

module ref_block4 (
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

module ref_block5 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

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
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] nxt = d & {8{~reset}};

  initial q = 8'bx;

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block8 (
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

module ref_block9 (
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

module ref_block10 (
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

module ref_block11 (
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

module ref_block12 (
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

module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block2_too_hot,
  input [6:0] block3_in_hi,
  input [6:0] block4_in_hi,
  input [2:0] block5_in_hi,
  input block6_c,
  input block6_d,
  input [6:0] block7_d_hi,
  input block8_b,
  input block10_a,
  input block11_c,
  input [1:0] block12_a_hi,
  output [1:0] block5_pos,
  output block8_out_always_ff,
  output block10_sum,
  output block11_out,
  output [15:0] block12_q
);

  wire block1_out_and;
  wire block1_out_or;
  wire block1_out_xor;
  wire block1_out_nand;
  wire block1_out_nor;
  wire block1_out_xnor;
  wire block1_out_anotb;
  wire block2_heater;
  wire block2_aircon;
  wire block2_fan;
  wire [2:0] block3_pos;
  wire block4_done;
  wire block6_out;
  wire [7:0] block7_q;
  wire block8_out_assign;
  wire block8_out_always_comb;
  wire block9_f;
  wire block10_cout;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .out_and(block1_out_and),
    .out_or(block1_out_or),
    .out_xor(block1_out_xor),
    .out_nand(block1_out_nand),
    .out_nor(block1_out_nor),
    .out_xnor(block1_out_xnor),
    .out_anotb(block1_out_anotb)
  );

  ref_block2 u2 (
    .mode(block1_out_xnor),
    .too_cold(block1_out_and),
    .too_hot(block2_too_hot),
    .fan_on(block1_out_xor),
    .heater(block2_heater),
    .aircon(block2_aircon),
    .fan(block2_fan)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block1_out_anotb}),
    .pos(block3_pos)
  );

  ref_block4 u4 (
    .clk(clk),
    .reset(reset),
    .in({block4_in_hi, block2_aircon}),
    .done(block4_done)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block2_fan}),
    .pos(block5_pos)
  );

  ref_block6 u6 (
    .a(block1_out_or),
    .b(block3_pos[0]),
    .c(block6_c),
    .d(block6_d),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .reset(reset),
    .d({block7_d_hi, block2_heater}),
    .q(block7_q)
  );

  ref_block8 u8 (
    .clk(clk),
    .a(block1_out_nand),
    .b(block8_b),
    .out_assign(block8_out_assign),
    .out_always_comb(block8_out_always_comb),
    .out_always_ff(block8_out_always_ff)
  );

  ref_block9 u9 (
    .x3(block4_done),
    .x2(block1_out_nor),
    .x1(block6_out),
    .f(block9_f)
  );

  ref_block10 u10 (
    .a(block10_a),
    .b(block7_q[0]),
    .cin(block8_out_assign),
    .cout(block10_cout),
    .sum(block10_sum)
  );

  ref_block11 u11 (
    .a(block8_out_always_comb),
    .b(block9_f),
    .c(block11_c),
    .out(block11_out)
  );

  ref_block12 u12 (
    .a({block12_a_hi, block10_cout}),
    .q(block12_q)
  );

endmodule
