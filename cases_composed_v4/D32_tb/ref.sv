module ref_block1 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block2 (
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

module ref_block3 (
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
      3'b110: result = 2'b10;
      default: result = 2'd3;
    endcase
  end

  assign out = result;

endmodule

module ref_block6 (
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

module ref_block7 (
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
      2'b01, 2'd2: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= b;
  end

endmodule

module ref_block9 (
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

module RefModule (
  input clk,
  input reset,
  input [3:0] block1_x,
  input block2_b,
  input [15:0] block3_a,
  input [15:0] block3_b,
  input [14:0] block3_c_hi,
  input [14:0] block3_d_hi,
  input [14:0] block3_e_hi,
  input [14:0] block3_f_hi,
  input [15:0] block3_g,
  input [14:0] block3_h_hi,
  input [14:0] block3_i_hi,
  input [3:0] block3_sel,
  input block4_x,
  input [1:0] block5_in_hi,
  input [1:0] block6_state,
  input block7_d,
  input block8_a,
  input [98:0] block9_in_hi,
  output block8_out_assign,
  output block8_out_always_comb,
  output block9_out_xor
);

  wire block1_f;
  wire block2_q;
  wire block2_state;
  wire [15:0] block3_out;
  wire block4_z;
  wire [1:0] block5_out;
  wire [1:0] block6_next_state;
  wire block6_out;
  wire [24:0] block7_out;
  wire block8_out_always_ff;

  ref_block1 u1 (
    .x(block1_x),
    .f(block1_f)
  );

  ref_block2 u2 (
    .clk(clk),
    .a(block1_f),
    .b(block2_b),
    .q(block2_q),
    .state(block2_state)
  );

  ref_block3 u3 (
    .a(block3_a),
    .b(block3_b),
    .c({block3_c_hi, block2_state}),
    .d({block3_d_hi, block2_q}),
    .e({block3_e_hi, block2_state}),
    .f({block3_f_hi, block2_state}),
    .g(block3_g),
    .h({block3_h_hi, block1_f}),
    .i({block3_i_hi, block2_q}),
    .sel(block3_sel),
    .out(block3_out)
  );

  ref_block4 u4 (
    .x(block4_x),
    .y(block3_out[0]),
    .z(block4_z)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block4_z}),
    .out(block5_out)
  );

  ref_block6 u6 (
    .in(block5_out[0]),
    .state(block6_state),
    .next_state(block6_next_state),
    .out(block6_out)
  );

  ref_block7 u7 (
    .a(block6_next_state[0]),
    .b(block6_out),
    .c(block2_state),
    .d(block7_d),
    .e(block1_f),
    .out(block7_out)
  );

  ref_block8 u8 (
    .clk(clk),
    .a(block8_a),
    .b(block7_out[0]),
    .out_assign(block8_out_assign),
    .out_always_comb(block8_out_always_comb),
    .out_always_ff(block8_out_always_ff)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_out_always_ff}),
    .out_and(),
    .out_or(),
    .out_xor(block9_out_xor)
  );

endmodule
