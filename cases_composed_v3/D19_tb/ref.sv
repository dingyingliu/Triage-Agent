module ref_block1 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff_bits = A ^ B;
  assign z = ~(diff_bits[1] | diff_bits[0]);

endmodule

module ref_block2 (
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

module ref_block3 (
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
  assign fan = h_r | a_r | fan_on;

endmodule

module ref_block4 (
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

module ref_block5 (
  input p1a,
  input p1b,
  input p1c,
  input p1d,
  input p1e,
  input p1f,
  output p1y,
  input p2a,
  input p2b,
  input p2c,
  input p2d,
  output p2y
);

  wire t_abc = p1a & p1b & p1c;
  wire t_def = p1d & p1e & p1f;
  wire t_ab = p2a & p2b;
  wire t_cd = p2c & p2d;

  assign p1y = ~(~t_abc & ~t_def);
  assign p2y = ~(~t_ab & ~t_cd);

endmodule

module ref_block6 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  wire parity_all = in1 ^ in2 ^ in3;

  assign out = ~parity_all;

endmodule

module ref_block7 (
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

module ref_block8 (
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

module ref_block9 (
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
    if (!falling) begin
      if (cnt < 5'd20) cnt <= cnt + 5'd1;
    end else cnt <= 5'd0;
  end

  assign walk_left = (cur == SL);
  assign walk_right = (cur == SR);
  assign aaah = falling;
  assign digging = (cur == DL) || (cur == DR);

endmodule

module ref_block10 (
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

module RefModule (
  input clk,
  input reset,
  input [1:0] block1_A,
  input [1:0] block1_B,
  input [15:0] block2_a,
  input [14:0] block2_b_hi,
  input [15:0] block2_c,
  input [14:0] block2_d_hi,
  input [14:0] block2_e_hi,
  input [14:0] block2_f_hi,
  input [15:0] block2_g,
  input [14:0] block2_h_hi,
  input [15:0] block2_i,
  input [2:0] block2_sel_hi,
  input block3_too_hot,
  input block3_fan_on,
  input [6:0] block4_in_hi,
  input block5_p1a,
  input block5_p1c,
  input block6_in2,
  input block7_predict_valid,
  input block7_train_mispredicted,
  input block7_train_taken,
  input [30:0] block7_train_history_hi,
  input block8_b,
  input block8_cin,
  input block9_dig,
  input [98:0] block10_in_hi,
  output block9_walk_left,
  output block9_walk_right,
  output block9_aaah,
  output block10_out_xor
);

  wire block1_z;
  wire [15:0] block2_out;
  wire block3_heater;
  wire block3_aircon;
  wire block3_fan;
  wire [7:0] block4_out;
  wire block5_p1y;
  wire block5_p2y;
  wire block6_out;
  wire [31:0] block7_predict_history;
  wire block8_cout;
  wire block8_sum;
  wire block9_digging;

  ref_block1 u1 (
    .A(block1_A),
    .B(block1_B),
    .z(block1_z)
  );

  ref_block2 u2 (
    .a(block2_a),
    .b({block2_b_hi, block1_z}),
    .c(block2_c),
    .d({block2_d_hi, block1_z}),
    .e({block2_e_hi, block1_z}),
    .f({block2_f_hi, block1_z}),
    .g(block2_g),
    .h({block2_h_hi, block1_z}),
    .i(block2_i),
    .sel({block2_sel_hi, block1_z}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .mode(block2_out[0]),
    .too_cold(block2_out[0]),
    .too_hot(block3_too_hot),
    .fan_on(block3_fan_on),
    .heater(block3_heater),
    .aircon(block3_aircon),
    .fan(block3_fan)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_fan}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .p1a(block5_p1a),
    .p1b(block4_out[0]),
    .p1c(block5_p1c),
    .p1d(block3_heater),
    .p1e(block3_aircon),
    .p1f(block1_z),
    .p2a(block1_z),
    .p2b(block3_fan),
    .p2c(block3_fan),
    .p2d(block3_heater),
    .p1y(block5_p1y),
    .p2y(block5_p2y)
  );

  ref_block6 u6 (
    .in1(block5_p2y),
    .in2(block6_in2),
    .in3(block5_p1y),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block7_predict_valid),
    .predict_taken(block6_out),
    .train_mispredicted(block7_train_mispredicted),
    .train_taken(block7_train_taken),
    .train_history({block7_train_history_hi, block3_fan}),
    .predict_history(block7_predict_history)
  );

  ref_block8 u8 (
    .a(block7_predict_history[0]),
    .b(block8_b),
    .cin(block8_cin),
    .cout(block8_cout),
    .sum(block8_sum)
  );

  ref_block9 u9 (
    .clk(clk),
    .areset(reset),
    .bump_left(block8_cout),
    .bump_right(block8_sum),
    .ground(block5_p1y),
    .dig(block9_dig),
    .walk_left(block9_walk_left),
    .walk_right(block9_walk_right),
    .aaah(block9_aaah),
    .digging(block9_digging)
  );

  ref_block10 u10 (
    .in({block10_in_hi, block9_digging}),
    .out_and(),
    .out_or(),
    .out_xor(block10_out_xor)
  );

endmodule
