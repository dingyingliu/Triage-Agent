module ref_block1 (
  input [2:0] sel,
  input [3:0] data0,
  input [3:0] data1,
  input [3:0] data2,
  input [3:0] data3,
  input [3:0] data4,
  input [3:0] data5,
  output [3:0] out
);

  wire [3:0] pick [0:7];
  assign pick[0] = data0;
  assign pick[1] = data1;
  assign pick[2] = data2;
  assign pick[3] = data3;
  assign pick[4] = data4;
  assign pick[5] = data5;
  assign pick[6] = 4'b0;
  assign pick[7] = 4'b0;

  assign out = pick[sel];

endmodule

module ref_block2 (
  input [7:0] in,
  output [7:0] out
);

  genvar idx;
  generate
    for (idx = 0; idx < 8; idx = idx + 1) begin : rev_gen
      assign out[7-idx] = in[idx];
    end
  endgenerate

endmodule

module ref_block3 (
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
      acc = acc + {6'd0, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'd100);
  assign out_or  = (ones_count != 7'd0);
  assign out_xor = ones_count[0];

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
      3'b110: next_state = 2'd2;
      3'b111: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module ref_block5 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] total;
  wire carry_unused;
  assign {carry_unused, total} = {1'b0, a} + {1'b0, b};
  assign s = total;
  assign overflow = (a[7] & b[7] & ~total[7]) | (~a[7] & ~b[7] & total[7]);

endmodule

module ref_block6 (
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

module ref_block7 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  input dig,
  output walk_left,
  output walk_right,
  output aaah,
  output digging
);

  logic dir = 1'b0;
  logic [1:0] mode = 2'b00;

  logic nd;
  logic [1:0] nm;

  always_comb begin
    nd = dir;
    nm = mode;
    case (mode)
      2'd0: begin
        if (!ground) nm = 2'd1;
        else if (dig) nm = 2'd2;
        else if (dir ? bump_right : bump_left) begin
          nd = ~dir;
        end
      end
      2'd1: begin
        if (ground) nm = 2'd0;
      end
      default: begin
        if (!ground) nm = 2'd2;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      mode <= 2'd0;
    end else begin
      dir <= nd;
      mode <= nm;
    end
  end

  assign walk_left = (mode == 2'd0) & ~dir;
  assign walk_right = (mode == 2'd0) & dir;
  assign aaah = (mode == 2'd1);
  assign digging = (mode == 2'd2);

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
  input [2:0] block1_sel,
  input [3:0] block1_data0,
  input [3:0] block1_data1,
  input [3:0] block1_data2,
  input [3:0] block1_data3,
  input [3:0] block1_data4,
  input [3:0] block1_data5,
  input [3:0] block2_in_hi,
  input [91:0] block3_in_hi,
  input block4_in,
  input block4_state_hi,
  input [5:0] block5_a_hi,
  input [7:0] block5_b,
  input block7_ground,
  input [98:0] block8_in_hi,
  output block5_overflow,
  output block7_walk_left,
  output block7_aaah,
  output block7_digging,
  output [99:0] block8_out
);

  wire [3:0] block1_out;
  wire [7:0] block2_out;
  wire block3_out_xor;
  wire [1:0] block4_next_state;
  wire block4_out;
  wire [7:0] block5_s;
  wire block6_out_assign;
  wire block6_out_always_comb;
  wire block6_out_always_ff;
  wire block7_walk_right;

  ref_block1 u1 (
    .sel(block1_sel),
    .data0(block1_data0),
    .data1(block1_data1),
    .data2(block1_data2),
    .data3(block1_data3),
    .data4(block1_data4),
    .data5(block1_data5),
    .out(block1_out)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_out}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out}),
    .out_and(),
    .out_or(),
    .out_xor(block3_out_xor)
  );

  ref_block4 u4 (
    .in(block4_in),
    .state({block4_state_hi, block3_out_xor}),
    .next_state(block4_next_state),
    .out(block4_out)
  );

  ref_block5 u5 (
    .a({block5_a_hi, block4_next_state}),
    .b(block5_b),
    .s(block5_s),
    .overflow(block5_overflow)
  );

  ref_block6 u6 (
    .clk(clk),
    .a(block4_out),
    .b(block5_s[0]),
    .out_assign(block6_out_assign),
    .out_always_comb(block6_out_always_comb),
    .out_always_ff(block6_out_always_ff)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .bump_left(block6_out_always_ff),
    .bump_right(block6_out_always_comb),
    .ground(block7_ground),
    .dig(block6_out_assign),
    .walk_left(block7_walk_left),
    .walk_right(block7_walk_right),
    .aaah(block7_aaah),
    .digging(block7_digging)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_walk_right}),
    .out(block8_out)
  );

endmodule
