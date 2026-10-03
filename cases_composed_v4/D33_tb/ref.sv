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
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block3 (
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

module ref_block4 (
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

module ref_block5 (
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

module ref_block6 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block7 (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] upper_bits;
  assign upper_bits = in[7] ? 24'hFFFFFF : 24'b000000000000000000000000;
  assign out[7:0] = in;
  assign out[31:8] = upper_bits;

endmodule

module ref_block8 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (b < a) ? b : a;
  wire [7:0] lo_cd = (a < c) ? d : c;
  assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;

endmodule

module ref_block9 (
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

module ref_block10 (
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
  input block1_a,
  input block1_b,
  input [1022:0] block2_in_hi,
  input [6:0] block2_sel_hi,
  input block4_a,
  input block4_d,
  input block5_a,
  input block5_b,
  input [2:0] block6_in_hi,
  input [6:0] block7_in_hi,
  input [6:0] block8_a_hi,
  input [5:0] block8_b_hi,
  input [7:0] block8_c,
  input [7:0] block8_d,
  input block9_train_taken,
  input [31:0] block9_train_history,
  input block10_x2,
  output block1_out_or,
  output block10_f
);

  wire block1_out_and;
  wire block1_out_xor;
  wire block1_out_nand;
  wire block1_out_nor;
  wire block1_out_xnor;
  wire block1_out_anotb;
  wire [3:0] block2_out;
  wire block3_z;
  wire block4_q;
  wire block5_cout;
  wire block5_sum;
  wire [1:0] block6_pos;
  wire [31:0] block7_out;
  wire [7:0] block8_min;
  wire [31:0] block9_predict_history;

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
    .in({block2_in_hi, block1_out_xor}),
    .sel({block2_sel_hi, block1_out_and}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .x(block1_out_nor),
    .z(block3_z)
  );

  ref_block4 u4 (
    .a(block4_a),
    .b(block1_out_anotb),
    .c(block1_out_xnor),
    .d(block4_d),
    .q(block4_q)
  );

  ref_block5 u5 (
    .a(block5_a),
    .b(block5_b),
    .cin(block4_q),
    .cout(block5_cout),
    .sum(block5_sum)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_sum}),
    .pos(block6_pos)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block3_z}),
    .out(block7_out)
  );

  ref_block8 u8 (
    .a({block8_a_hi, block5_cout}),
    .b({block8_b_hi, block6_pos}),
    .c(block8_c),
    .d(block8_d),
    .min(block8_min)
  );

  ref_block9 u9 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block8_min[0]),
    .predict_taken(block7_out[0]),
    .train_mispredicted(block1_out_nand),
    .train_taken(block9_train_taken),
    .train_history(block9_train_history),
    .predict_history(block9_predict_history)
  );

  ref_block10 u10 (
    .x3(block2_out[0]),
    .x2(block10_x2),
    .x1(block9_predict_history[0]),
    .f(block10_f)
  );

endmodule
