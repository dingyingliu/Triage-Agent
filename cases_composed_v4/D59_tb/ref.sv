module ref_block1 (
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

module ref_block2 (
  input [254:0] in,
  output [7:0] out
);

  function automatic [7:0] cnt8(input [7:0] v);
    integer k;
    begin
      cnt8 = 8'd0;
      for (k = 0; k < 8; k = k + 1)
        cnt8 = cnt8 + {7'd0, v[k]};
    end
  endfunction

  wire [255:0] padded = {1'b0, in};
  wire [7:0] part [0:31];

  genvar g;
  generate
    for (g = 0; g < 32; g = g + 1) begin : gen_part
      assign part[g] = cnt8(padded[g*8 +: 8]);
    end
  endgenerate

  reg [7:0] total;
  integer j;
  always @* begin
    total = 8'd0;
    for (j = 0; j < 32; j = j + 1)
      total = total + part[j];
  end

  assign out = total;

endmodule

module ref_block3 (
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

module ref_block4 (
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
      3'b110: next_state = 2'd3;
      3'b111: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module ref_block5 (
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

module ref_block6 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[3] | in[2]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block7 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [6:0] ones_count;
  integer idx;
  reg [6:0] acc;

  always @* begin
    acc = 7'b0000000;
    for (idx = 0; idx < 100; idx = idx + 1)
      acc = acc + {6'd0, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'd100);
  assign out_or  = (ones_count != 7'd0);
  assign out_xor = ones_count[0];

endmodule

module ref_block8 (
  input [99:0] in,
  output [99:0] out
);

  genvar g;
  generate
    for (g = 0; g < 100; g = g + 1) begin : rev
      assign out[g] = in[99 - g];
    end
  endgenerate

endmodule

module RefModule (
  input clk,
  input reset,
  input [7:0] block1_in,
  input [253:0] block2_in_hi,
  input block4_state_hi,
  input [5:0] block5_in_hi,
  input [2:0] block6_in_hi,
  input [96:0] block7_in_hi,
  input [98:0] block8_in_hi,
  output [1:0] block6_pos,
  output [99:0] block8_out
);

  wire block1_done;
  wire [7:0] block2_out;
  wire block3_walk_left;
  wire block3_walk_right;
  wire [1:0] block4_next_state;
  wire block4_out;
  wire [2:0] block5_pos;
  wire block7_out_xor;

  ref_block1 u1 (
    .clk(clk),
    .reset(reset),
    .in(block1_in),
    .done(block1_done)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_done}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .bump_left(block2_out[0]),
    .bump_right(block2_out[0]),
    .walk_left(block3_walk_left),
    .walk_right(block3_walk_right)
  );

  ref_block4 u4 (
    .in(block3_walk_right),
    .state({block4_state_hi, block3_walk_left}),
    .next_state(block4_next_state),
    .out(block4_out)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block4_next_state}),
    .pos(block5_pos)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block4_out}),
    .pos(block6_pos)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block5_pos}),
    .out_and(),
    .out_or(),
    .out_xor(block7_out_xor)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_out_xor}),
    .out(block8_out)
  );

endmodule
