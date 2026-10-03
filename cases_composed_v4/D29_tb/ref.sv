module ref_block1 (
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

module ref_block2 (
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
      3'b001: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign out = res;

endmodule

module ref_block4 (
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

module ref_block5 (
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

module ref_block6 (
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
  input block1_bump_left,
  input block1_bump_right,
  input [6:0] block2_d_hi,
  input block3_c,
  input block5_too_cold,
  input block5_fan_on,
  input [6:0] block6_in_hi,
  output block5_aircon,
  output block5_fan,
  output [2:0] block6_pos
);

  wire block1_walk_left;
  wire block1_walk_right;
  wire [7:0] block2_q;
  wire block3_out;
  wire block4_z;
  wire block5_heater;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .bump_left(block1_bump_left),
    .bump_right(block1_bump_right),
    .walk_left(block1_walk_left),
    .walk_right(block1_walk_right)
  );

  ref_block2 u2 (
    .clk(clk),
    .reset(reset),
    .d({block2_d_hi, block1_walk_left}),
    .q(block2_q)
  );

  ref_block3 u3 (
    .a(block2_q[0]),
    .b(block1_walk_right),
    .c(block3_c),
    .out(block3_out)
  );

  ref_block4 u4 (
    .x(block3_out),
    .y(block2_q[0]),
    .z(block4_z)
  );

  ref_block5 u5 (
    .mode(block4_z),
    .too_cold(block5_too_cold),
    .too_hot(block3_out),
    .fan_on(block5_fan_on),
    .heater(block5_heater),
    .aircon(block5_aircon),
    .fan(block5_fan)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_heater}),
    .pos(block6_pos)
  );

endmodule
