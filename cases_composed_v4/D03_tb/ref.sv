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
      3'b101: result = 2'b10;
      3'b110: result = 2'd2;
      default: result = 2'd3;
    endcase
  end

  assign out = result;

endmodule

module ref_block3 (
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

module ref_block4 (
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

module ref_block5 (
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

module ref_block6 (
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
    case (too_hot)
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

module ref_block7 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = B ^ A;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block8 (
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
  input block1_in1,
  input block1_in2,
  input block1_in3,
  input [1:0] block2_in_hi,
  input [5:0] block3_d_hi,
  input block6_mode,
  input block6_too_cold,
  input block6_too_hot,
  input block7_A_hi,
  input block7_B_hi,
  input block8_c,
  output block5_out_always_comb,
  output block8_q
);

  wire block1_out;
  wire [1:0] block2_out;
  wire [7:0] block3_q;
  wire [7:0] block4_q;
  wire block5_out_assign;
  wire block5_out_always_ff;
  wire block6_heater;
  wire block6_aircon;
  wire block6_fan;
  wire block7_z;

  ref_block1 u1 (
    .in1(block1_in1),
    .in2(block1_in2),
    .in3(block1_in3),
    .out(block1_out)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_out}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .reset(reset),
    .d({block3_d_hi, block2_out}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .clk(clk),
    .reset(reset),
    .d(block3_q),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .a(block4_q[0]),
    .b(block2_out[0]),
    .out_assign(block5_out_assign),
    .out_always_comb(block5_out_always_comb),
    .out_always_ff(block5_out_always_ff)
  );

  ref_block6 u6 (
    .mode(block6_mode),
    .too_cold(block6_too_cold),
    .too_hot(block6_too_hot),
    .fan_on(block5_out_assign),
    .heater(block6_heater),
    .aircon(block6_aircon),
    .fan(block6_fan)
  );

  ref_block7 u7 (
    .A({block7_A_hi, block5_out_always_ff}),
    .B({block7_B_hi, block6_heater}),
    .z(block7_z)
  );

  ref_block8 u8 (
    .a(block6_aircon),
    .b(block7_z),
    .c(block8_c),
    .d(block6_fan),
    .q(block8_q)
  );

endmodule
