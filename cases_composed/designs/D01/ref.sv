
module ref_block1 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  assign out_assign = a ^ b;
  always @(*) out_always_comb = a ^ b;
  always @(posedge clk) out_always_ff <= a ^ b;

endmodule



module ref_block2 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  parameter WL=0, WR=1;
  reg state;
  reg next;

  always_comb begin
    case (state)
      WL: next = bump_left ? WR : WL;
      WR: next = bump_right ? WL: WR;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= WL;
      else state <= next;
  end

  assign walk_left = (state==WL);
  assign walk_right = (state==WR);

endmodule



module ref_block3 (
  input [7:0] in,
  output reg [2:0] pos
);

  always @(*) begin
    casez (in)
      default : pos = 2'h0;
      8'bzzzzzzz1: pos = 3'h0;
      8'bzzzzzz1z: pos = 3'h1;
      8'bzzzzz1zz: pos = 3'h2;
      8'bzzzz1zzz: pos = 3'h3;
      8'bzzz1zzzz: pos = 3'h4;
      8'bzz1zzzzz: pos = 3'h5;
      8'bz1zzzzzz: pos = 3'h6;
      8'b1zzzzzzz: pos = 3'h7;
    endcase
  end

endmodule



module ref_block4 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block5 (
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



module ref_block6 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block2_bump_left,
  input [6:0] block3_in_hi,
  input [28:0] block4_in_hi,
  input [28:0] block5_train_history_hi,
  output block6_cout,
  output block6_sum
);

  wire block1_out_assign;
  wire block1_out_always_comb;
  wire block1_out_always_ff;
  wire block2_walk_left;
  wire block2_walk_right;
  wire [2:0] block3_pos;
  wire [31:0] block4_out;
  wire [31:0] block5_predict_history;

  ref_block1 u1 (
    .clk(clk),
    .a(block1_a),
    .b(block1_b),
    .out_assign(block1_out_assign),
    .out_always_comb(block1_out_always_comb),
    .out_always_ff(block1_out_always_ff)
  );

  ref_block2 u2 (
    .clk(clk),
    .areset(reset),
    .bump_left(block2_bump_left),
    .bump_right(block1_out_always_ff),
    .walk_left(block2_walk_left),
    .walk_right(block2_walk_right)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block1_out_always_comb}),
    .pos(block3_pos)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_pos}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block1_out_assign),
    .predict_taken(block2_walk_right),
    .train_mispredicted(block2_walk_left),
    .train_taken(block4_out[0]),
    .train_history({block5_train_history_hi, block3_pos}),
    .predict_history(block5_predict_history)
  );

  ref_block6 u6 (
    .a(block5_predict_history[0]),
    .b(block1_out_assign),
    .cin(block1_out_always_comb),
    .cout(block6_cout),
    .sum(block6_sum)
  );

endmodule
