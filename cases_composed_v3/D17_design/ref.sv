
module ref_block1 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block2 (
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



module ref_block3 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block4 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  always @(posedge clk) begin
    if (load)
      q <= data;
    else begin
      q <= q[$bits(q)-1:1] ^ {q[$bits(q)-2:0], 1'b0} ;
    end
  end

endmodule



module ref_block5 (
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



module ref_block6 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block7 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block8 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter A=0, B=1, C=2, D=3;

  always_comb begin
    case (state)
      A: next_state = in ? B : A;
      B: next_state = in ? B : C;
      C: next_state = in ? D : A;
      D: next_state = in ? B : C;
    endcase
  end

  assign out = (state==D);

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_x,
  input block1_y,
  input [31:0] block2_train_history,
  input block4_load,
  input [479:0] block4_data_hi,
  input [1021:0] block7_in_hi,
  output [1:0] block8_next_state,
  output block8_out
);

  wire block1_z;
  wire [31:0] block2_predict_history;
  wire [31:0] block3_out;
  wire [511:0] block4_q;
  wire [2:0] block5_pos;
  wire [1:0] block6_out;
  wire [3:0] block7_out;

  ref_block1 u1 (
    .x(block1_x),
    .y(block1_y),
    .z(block1_z)
  );

  ref_block2 u2 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block1_z),
    .predict_taken(block1_z),
    .train_mispredicted(block1_z),
    .train_taken(block1_z),
    .train_history(block2_train_history),
    .predict_history(block2_predict_history)
  );

  ref_block3 u3 (
    .in(block2_predict_history),
    .out(block3_out)
  );

  ref_block4 u4 (
    .clk(clk),
    .load(block4_load),
    .data({block4_data_hi, block3_out}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .in(block4_q[7:0]),
    .pos(block5_pos)
  );

  ref_block6 u6 (
    .in(block5_pos),
    .out(block6_out)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_out}),
    .sel(block3_out[7:0]),
    .out(block7_out)
  );

  ref_block8 u8 (
    .in(block7_out[0]),
    .state(block4_q[1:0]),
    .next_state(block8_next_state),
    .out(block8_out)
  );

endmodule
