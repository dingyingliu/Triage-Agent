module ref_block1 (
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

  assign heater = fan_on;
  assign aircon = a_r;
  assign fan = h_r | a_r | fan_on;

endmodule

module ref_block2 (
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

module ref_block3 (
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

module ref_block4 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [31:0] base_idx = {22'b0, sel, 2'b00};
  wire [1023:0] shifted = in >> base_idx;
  assign out = shifted[3:0];

endmodule

module ref_block5 (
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

module ref_block6 (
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

module ref_block7 (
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

module ref_block8 (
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
      predict_history = 32'h00000000;
    else
      predict_history <= nxt;
  end

endmodule

module ref_block9 (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire [1:0] pair_hit = {c & d, a & b};

  assign out = |pair_hit;
  assign out_n = ~(|pair_hit);

endmodule

module RefModule (
  input clk,
  input reset,
  input block1_mode,
  input block1_too_cold,
  input block1_too_hot,
  input block1_fan_on,
  input [30:0] block2_in_hi,
  input [1023:0] block4_in,
  input [6:0] block4_sel_hi,
  input [95:0] block5_in_hi,
  input [98:0] block6_in_hi,
  input block8_predict_valid,
  input block8_train_mispredicted,
  input [30:0] block8_train_history_hi,
  input block9_d,
  output block9_out,
  output block9_out_n
);

  wire block1_heater;
  wire block1_aircon;
  wire block1_fan;
  wire [31:0] block2_out;
  wire block3_q;
  wire [3:0] block4_out;
  wire block5_out_xor;
  wire [99:0] block6_out;
  wire block7_out_assign;
  wire block7_out_always_comb;
  wire block7_out_always_ff;
  wire [31:0] block8_predict_history;

  ref_block1 u1 (
    .mode(block1_mode),
    .too_cold(block1_too_cold),
    .too_hot(block1_too_hot),
    .fan_on(block1_fan_on),
    .heater(block1_heater),
    .aircon(block1_aircon),
    .fan(block1_fan)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_fan}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a(block1_heater),
    .b(block1_aircon),
    .c(block2_out[0]),
    .d(block1_fan),
    .q(block3_q)
  );

  ref_block4 u4 (
    .in(block4_in),
    .sel({block4_sel_hi, block3_q}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block4_out}),
    .out_and(),
    .out_or(),
    .out_xor(block5_out_xor)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_out_xor}),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .a(block6_out[0]),
    .b(block2_out[0]),
    .out_assign(block7_out_assign),
    .out_always_comb(block7_out_always_comb),
    .out_always_ff(block7_out_always_ff)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block8_predict_valid),
    .predict_taken(block7_out_always_ff),
    .train_mispredicted(block8_train_mispredicted),
    .train_taken(block7_out_always_comb),
    .train_history({block8_train_history_hi, block7_out_assign}),
    .predict_history(block8_predict_history)
  );

  ref_block9 u9 (
    .a(block8_predict_history[0]),
    .b(block7_out_assign),
    .c(block1_heater),
    .d(block9_d),
    .out(block9_out),
    .out_n(block9_out_n)
  );

endmodule
