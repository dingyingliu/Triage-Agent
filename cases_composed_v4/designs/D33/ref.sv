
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

  assign out_and = a&b;
  assign out_or = a|b;
  assign out_xor = a^b;
  assign out_nand = ~(a&b);
  assign out_nor = ~(a|b);
  assign out_xnor = a^~b;
  assign out_anotb = a & ~b;

endmodule



module ref_block2 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block3 (
  input clk,
  input x,
  output z
);

  reg [2:0] s = 0;

  always @(posedge clk) begin
    s <= { s[2] ^ x, ~s[1] & x, ~s[0] | x };
  end

  assign z = ~|s;

endmodule



module ref_block4 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block5 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block6 (
  input [3:0] in,
  output reg [1:0] pos
);

  always @(*) begin
    case (in)
      4'h0: pos = 2'h0;
      4'h1: pos = 2'h0;
      4'h2: pos = 2'h1;
      4'h3: pos = 2'h0;
      4'h4: pos = 2'h2;
      4'h5: pos = 2'h0;
      4'h6: pos = 2'h1;
      4'h7: pos = 2'h0;
      4'h8: pos = 2'h3;
      4'h9: pos = 2'h0;
      4'ha: pos = 2'h1;
      4'hb: pos = 2'h0;
      4'hc: pos = 2'h2;
      4'hd: pos = 2'h0;
      4'he: pos = 2'h1;
      4'hf: pos = 2'h0;
      default: pos = 2'b0;
    endcase
  end

endmodule



module ref_block7 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block8 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output reg [7:0] min
);

  always_comb begin
    min = a;
    if (min > b) min = b;
    if (min > c) min = c;
    if (min > d) min = d;
  end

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

  always@(posedge clk, posedge areset)
    if (areset) begin
      predict_history = 0;
        end  else begin
      if (train_mispredicted)
        predict_history <= {train_history, train_taken};
      else if (predict_valid)
        predict_history <= {predict_history, predict_taken};
    end

endmodule



module ref_block10 (
  input x3,
  input x2,
  input x1,
  output f
);

  assign f = ( ~x3 & x2 & ~x1 ) |
        ( ~x3 & x2 & x1 ) |
        ( x3 & ~x2 & x1 ) |
        ( x3 & x2 & x1 ) ;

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
