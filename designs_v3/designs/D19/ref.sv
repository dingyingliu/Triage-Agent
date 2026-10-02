
module ref_block1 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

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

  always @(*) begin
    out = '1;
    case (sel)
      4'h0: out = a;
      4'h1: out = b;
      4'h2: out = c;
      4'h3: out = d;
      4'h4: out = e;
      4'h5: out = f;
      4'h6: out = g;
      4'h7: out = h;
      4'h8: out = i;
    endcase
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

  assign fan = (mode ? too_cold : too_hot) | fan_on;
  assign heater = (mode & too_cold);
  assign aircon = (~mode & too_hot);

endmodule



module ref_block4 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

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

  assign p1y = &{p1a, p1b, p1c} | &{p1d, p1e, p1f};
  assign p2y = &{p2a, p2b} | &{p2c, p2d};

endmodule



module ref_block6 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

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



module ref_block8 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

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

  parameter WL=0, WR=1, FALLL=2, FALLR=3, DIGL=4, DIGR=5, DEAD=6;
  reg [2:0] state;
  reg [2:0] next;

  reg [4:0] fall_counter;

  always_comb begin
    case (state)
      WL: if (!ground) next = FALLL;
        else if (dig) next = DIGL;
        else if (bump_left) next = WR;
        else next = WL;
      WR:
        if (!ground) next = FALLR;
        else if (dig) next = DIGR;
        else if (bump_right) next = WL;
        else next = WR;
      FALLL: next = ground ? (fall_counter >= 20 ? DEAD : WL) : FALLL;
      FALLR: next = ground ? (fall_counter >= 20 ? DEAD : WR) : FALLR;
      DIGL: next = ground ? DIGL : FALLL;
      DIGR: next = ground ? DIGR : FALLR;
      DEAD: next = DEAD;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= WL;
      else state <= next;
  end

  always @(posedge clk) begin
    if (state == FALLL || state == FALLR) begin
      if (fall_counter < 20)
        fall_counter <= fall_counter + 1'b1;
    end
    else
      fall_counter <= 0;
  end

  assign walk_left = (state==WL);
  assign walk_right = (state==WR);
  assign aaah = (state == FALLL) || (state == FALLR);
  assign digging = (state == DIGL) || (state == DIGR);

endmodule



module ref_block10 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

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
