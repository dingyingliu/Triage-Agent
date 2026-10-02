module ref_block1 (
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

module ref_block3 (
  input [31:0] in,
  output [31:0] out
);

  wire [7:0] b0 = in[7:0];
  wire [7:0] b1 = in[15:8];
  wire [7:0] b2 = in[23:16];
  wire [7:0] b3 = in[31:24];

  assign out[31:24] = b0;
  assign out[23:16] = b1;
  assign out[15:8]  = b2;
  assign out[7:0]   = b3;

endmodule

module ref_block4 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] shr = {1'b0, q[511:0]};
  wire [511:0] shl = {q[510:0], 1'b0};
  wire [511:0] nxt = shr ^ shl;

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      default: q <= nxt;
    endcase
  end

endmodule

module ref_block5 (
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

module ref_block6 (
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
      3'b110: result = 2'd2;
      default: result = 2'd3;
    endcase
  end

  assign out = result;

endmodule

module ref_block7 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block8 (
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
