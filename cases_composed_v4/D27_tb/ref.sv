module ref_block1 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block2 (
  input x3,
  input x2,
  input x1,
  output f
);

  wire [2:0] sel = {x3, x2, x1};
  reg r;

  always @* begin
    case (sel)
      3'b010, 3'd3, 3'b101, 3'b111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign f = r;

endmodule

module ref_block3 (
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

module ref_block4 (
  input clk,
  input in,
  input areset,
  output out
);

  reg [1:0] cur;
  wire [1:0] nxt;

  assign nxt = {cur, in} == 3'b000 ? 2'd0 :
               {cur, in} == 3'b001 ? 2'd1 :
               {cur, in} == 3'b010 ? 2'd2 :
               {cur, in} == 3'b011 ? 2'd1 :
               {cur, in} == 3'b100 ? 2'd0 :
               {cur, in} == 3'b101 ? 2'd3 :
               {cur, in} == 3'b110 ? 2'd2 :
                                     2'd1;

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= 2'd0;
    else
      cur <= nxt;
  end

  assign out = &cur;

endmodule

module ref_block5 (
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

module ref_block6 (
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

module ref_block7 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire [3:0] sel = {a, b, c, d};
  reg r;

  always @* begin
    case (sel)
      4'b0000: r = 1'b1;
      4'b0001: r = 1'b1;
      4'b0010: r = 1'b1;
      4'b0011: r = 1'b1;
      4'b0100: r = 1'b1;
      4'b0101: r = 1'b0;
      4'b0110: r = 1'b1;
      4'b0111: r = 1'b1;
      4'b1000: r = 1'b1;
      4'b1001: r = 1'b1;
      4'b1010: r = 1'b1;
      4'b1011: r = 1'b0;
      4'b1100: r = 1'b0;
      4'b1101: r = 1'b0;
      4'b1110: r = 1'b0;
      4'b1111: r = 1'b1;
      default: r = 1'b0;
    endcase
  end

  assign out = (~c & ~b) | (~d & ~a) | (a & c & d) | (b & c & d);

endmodule

module ref_block8 (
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

  localparam [2:0] SL=3'd0, SR=3'd1, FL=3'd2, FR=3'd3, DL=3'd4, DR=3'd5, DD=3'd6;

  reg [2:0] cur = SL;
  reg [2:0] nxt;
  reg [4:0] cnt = 5'd0;

  wire falling = (cur == FL) || (cur == FR);
  wire long_fall = (cnt >= 5'd20);

  always @* begin
    nxt = cur;
    case (cur)
      SL: nxt = !ground ? FL : dig ? DL : bump_left ? SR : SL;
      SR: nxt = !ground ? FR : dig ? DR : bump_right ? SL : SR;
      FL: if (ground) nxt = long_fall ? DD : SL;
      FR: if (ground) nxt = long_fall ? DD : SR;
      DL: if (!ground) nxt = FL;
      DR: if (!ground) nxt = FR;
      default: nxt = DD;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) cur <= SL;
    else cur <= nxt;
  end

  always @(posedge clk) begin
    if (falling) begin
      if (cnt < 5'd20) cnt <= cnt + 5'd1;
    end else cnt <= 5'd0;
  end

  assign walk_left = (cur == SL);
  assign walk_right = (cur == SR);
  assign aaah = ground;
  assign digging = (cur == DL) || (cur == DR);

endmodule

module ref_block9 (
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

module ref_block10 (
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

module ref_block11 (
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

module RefModule (
  input clk,
  input reset,
  input [3:0] block1_x,
  input block2_x3,
  input block2_x2,
  input block3_a,
  input [98:0] block5_in_hi,
  input block6_predict_valid,
  input block6_train_mispredicted,
  input [30:0] block6_train_history_hi,
  input block7_c,
  input block8_bump_left,
  input block8_dig,
  input [6:0] block10_in_hi,
  input [246:0] block11_in_hi,
  output block8_walk_right,
  output block8_aaah,
  output block9_z,
  output [7:0] block11_out
);

  wire block1_f;
  wire block2_f;
  wire block3_out_assign;
  wire block3_out_always_comb;
  wire block3_out_always_ff;
  wire block4_out;
  wire [99:0] block5_out;
  wire [31:0] block6_predict_history;
  wire block7_out;
  wire block8_walk_left;
  wire block8_digging;
  wire [7:0] block10_out;

  ref_block1 u1 (
    .x(block1_x),
    .f(block1_f)
  );

  ref_block2 u2 (
    .x3(block2_x3),
    .x2(block2_x2),
    .x1(block1_f),
    .f(block2_f)
  );

  ref_block3 u3 (
    .clk(clk),
    .a(block3_a),
    .b(block2_f),
    .out_assign(block3_out_assign),
    .out_always_comb(block3_out_always_comb),
    .out_always_ff(block3_out_always_ff)
  );

  ref_block4 u4 (
    .clk(clk),
    .areset(reset),
    .in(block3_out_assign),
    .out(block4_out)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block3_out_always_ff}),
    .out(block5_out)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block6_predict_valid),
    .predict_taken(block5_out[0]),
    .train_mispredicted(block6_train_mispredicted),
    .train_taken(block4_out),
    .train_history({block6_train_history_hi, block3_out_always_comb}),
    .predict_history(block6_predict_history)
  );

  ref_block7 u7 (
    .a(block6_predict_history[0]),
    .b(block1_f),
    .c(block7_c),
    .d(block4_out),
    .out(block7_out)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .bump_left(block8_bump_left),
    .bump_right(block7_out),
    .ground(block7_out),
    .dig(block8_dig),
    .walk_left(block8_walk_left),
    .walk_right(block8_walk_right),
    .aaah(block8_aaah),
    .digging(block8_digging)
  );

  ref_block9 u9 (
    .clk(clk),
    .x(block8_walk_left),
    .z(block9_z)
  );

  ref_block10 u10 (
    .in({block10_in_hi, block8_digging}),
    .out(block10_out)
  );

  ref_block11 u11 (
    .in({block11_in_hi, block10_out}),
    .out(block11_out)
  );

endmodule
