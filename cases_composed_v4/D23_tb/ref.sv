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
    if (reset) oh <= 4'b0000;
    else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
  end

  assign done = oh[3];

endmodule

module ref_block3 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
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

module ref_block6 (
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

module ref_block7 (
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

module RefModule (
  input clk,
  input reset,
  input block1_mode,
  input block1_too_cold,
  input block1_too_hot,
  input block1_fan_on,
  input [6:0] block2_in_hi,
  input block3_a,
  input [6:0] block4_d_hi,
  input block5_d,
  input block6_c,
  input block6_d,
  input [6:0] block7_in_hi,
  output block6_out_n,
  output [2:0] block7_pos
);

  wire block1_heater;
  wire block1_aircon;
  wire block1_fan;
  wire block2_done;
  wire block3_out;
  wire [7:0] block4_q;
  wire [24:0] block5_out;
  wire block6_out;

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
    .clk(clk),
    .reset(reset),
    .in({block2_in_hi, block1_aircon}),
    .done(block2_done)
  );

  ref_block3 u3 (
    .a(block3_a),
    .b(block1_fan),
    .c(block1_heater),
    .d(block2_done),
    .out(block3_out)
  );

  ref_block4 u4 (
    .clk(clk),
    .reset(reset),
    .d({block4_d_hi, block3_out}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .a(block4_q[0]),
    .b(block1_aircon),
    .c(block1_heater),
    .d(block5_d),
    .e(block3_out),
    .out(block5_out)
  );

  ref_block6 u6 (
    .a(block5_out[0]),
    .b(block4_q[0]),
    .c(block6_c),
    .d(block6_d),
    .out(block6_out),
    .out_n(block6_out_n)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_out}),
    .pos(block7_pos)
  );

endmodule
