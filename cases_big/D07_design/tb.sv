`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_bump_left;
  logic block1_bump_right;
  logic block1_ground;
  logic [6:0] block2_in_hi;
  logic [1:0] block3_b_hi;
  logic block4_a;
  logic [1:0] block5_d_hi;
  logic block6_c;
  logic [6:0] block8_in_hi;
  logic block9_b;
  logic [74:0] block10_in_hi;
  logic block14_predict_valid;
  logic block14_predict_taken;
  logic block14_train_mispredicted;
  logic [31:0] block14_train_history;
  logic block15_j;
  logic [1:0] block17_in_hi;
  logic [5:0] block18_a_hi;
  logic [7:0] block18_b;
  logic [6:0] block18_c_hi;
  logic [3:0] block18_d_hi;
  logic block20_x2;
  logic [98:0] block21_in_hi;
  logic block22_in;
  logic block22_state_hi;
  logic block23_B_hi;
  logic block24_bump_left;
  logic block25_b;
  logic [253:0] block26_in_hi;
  logic [510:0] block28_data_hi;
  logic block29_a;
  logic block30_bump_left;
  logic block31_mode;
  logic [510:0] block32_data_hi;
  logic block33_bump_left;
  logic block33_ground;
  logic block37_b;
  logic block37_c;
  logic block38_a;
  logic block39_p1b;
  logic block39_p1e;
  logic block39_p2a;
  logic block39_p2c;
  logic block39_p2d;
  logic [6:0] block40_d_hi;
  logic block41_b;
  logic [6:0] block42_in_hi;
  logic block43_in_hi;
  logic block44_a;
  logic [1022:0] block45_in_hi;
  logic [7:0] block45_sel;
  logic [30:0] block46_in_hi;
  logic [98:0] block47_in_hi;
  wire [1:0] block43_pos;
  wire block44_out_nand;
  wire block44_out_anotb;
  wire [3:0] block45_out;
  wire [99:0] block47_out;
  wire block48_out;
  wire block48_out_n;

  // expected outputs {block43_pos, block44_out_nand, block44_out_anotb, block45_out, block47_out, block48_out, block48_out_n}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [123:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [123:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block43_pos = 0, errortime_block43_pos = 0;
  int errors_block44_out_nand = 0, errortime_block44_out_nand = 0;
  int errors_block44_out_anotb = 0, errortime_block44_out_anotb = 0;
  int errors_block45_out = 0, errortime_block45_out = 0;
  int errors_block47_out = 0, errortime_block47_out = 0;
  int errors_block48_out = 0, errortime_block48_out = 0;
  int errors_block48_out_n = 0, errortime_block48_out_n = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_bump_left(block1_bump_left),
    .block1_bump_right(block1_bump_right),
    .block1_ground(block1_ground),
    .block2_in_hi(block2_in_hi),
    .block3_b_hi(block3_b_hi),
    .block4_a(block4_a),
    .block5_d_hi(block5_d_hi),
    .block6_c(block6_c),
    .block8_in_hi(block8_in_hi),
    .block9_b(block9_b),
    .block10_in_hi(block10_in_hi),
    .block14_predict_valid(block14_predict_valid),
    .block14_predict_taken(block14_predict_taken),
    .block14_train_mispredicted(block14_train_mispredicted),
    .block14_train_history(block14_train_history),
    .block15_j(block15_j),
    .block17_in_hi(block17_in_hi),
    .block18_a_hi(block18_a_hi),
    .block18_b(block18_b),
    .block18_c_hi(block18_c_hi),
    .block18_d_hi(block18_d_hi),
    .block20_x2(block20_x2),
    .block21_in_hi(block21_in_hi),
    .block22_in(block22_in),
    .block22_state_hi(block22_state_hi),
    .block23_B_hi(block23_B_hi),
    .block24_bump_left(block24_bump_left),
    .block25_b(block25_b),
    .block26_in_hi(block26_in_hi),
    .block28_data_hi(block28_data_hi),
    .block29_a(block29_a),
    .block30_bump_left(block30_bump_left),
    .block31_mode(block31_mode),
    .block32_data_hi(block32_data_hi),
    .block33_bump_left(block33_bump_left),
    .block33_ground(block33_ground),
    .block37_b(block37_b),
    .block37_c(block37_c),
    .block38_a(block38_a),
    .block39_p1b(block39_p1b),
    .block39_p1e(block39_p1e),
    .block39_p2a(block39_p2a),
    .block39_p2c(block39_p2c),
    .block39_p2d(block39_p2d),
    .block40_d_hi(block40_d_hi),
    .block41_b(block41_b),
    .block42_in_hi(block42_in_hi),
    .block43_in_hi(block43_in_hi),
    .block44_a(block44_a),
    .block45_in_hi(block45_in_hi),
    .block45_sel(block45_sel),
    .block46_in_hi(block46_in_hi),
    .block47_in_hi(block47_in_hi),
    .block43_pos(block43_pos),
    .block44_out_nand(block44_out_nand),
    .block44_out_anotb(block44_out_anotb),
    .block45_out(block45_out),
    .block47_out(block47_out),
    .block48_out(block48_out),
    .block48_out_n(block48_out_n)
  );

  initial begin
    reset = 1;
    block1_bump_left = 0;
    block1_bump_right = 0;
    block1_ground = 0;
    block2_in_hi = 0;
    block3_b_hi = 0;
    block4_a = 0;
    block5_d_hi = 0;
    block6_c = 0;
    block8_in_hi = 0;
    block9_b = 0;
    block10_in_hi = 0;
    block14_predict_valid = 0;
    block14_predict_taken = 0;
    block14_train_mispredicted = 0;
    block14_train_history = 0;
    block15_j = 0;
    block17_in_hi = 0;
    block18_a_hi = 0;
    block18_b = 0;
    block18_c_hi = 0;
    block18_d_hi = 0;
    block20_x2 = 0;
    block21_in_hi = 0;
    block22_in = 0;
    block22_state_hi = 0;
    block23_B_hi = 0;
    block24_bump_left = 0;
    block25_b = 0;
    block26_in_hi = 0;
    block28_data_hi = 0;
    block29_a = 0;
    block30_bump_left = 0;
    block31_mode = 0;
    block32_data_hi = 0;
    block33_bump_left = 0;
    block33_ground = 0;
    block37_b = 0;
    block37_c = 0;
    block38_a = 0;
    block39_p1b = 0;
    block39_p1e = 0;
    block39_p2a = 0;
    block39_p2c = 0;
    block39_p2d = 0;
    block40_d_hi = 0;
    block41_b = 0;
    block42_in_hi = 0;
    block43_in_hi = 0;
    block44_a = 0;
    block45_in_hi = 0;
    block45_sel = 0;
    block46_in_hi = 0;
    block47_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_bump_left = $random;
      block1_bump_right = $random;
      block1_ground = $random;
      block2_in_hi = $random;
      block3_b_hi = $random;
      block4_a = $random;
      block5_d_hi = $random;
      block6_c = $random;
      block8_in_hi = $random;
      block9_b = $random;
      block10_in_hi = {$random, $random, $random};
      block14_predict_valid = $random;
      block14_predict_taken = $random;
      block14_train_mispredicted = $random;
      block14_train_history = $random;
      block15_j = $random;
      block17_in_hi = $random;
      block18_a_hi = $random;
      block18_b = $random;
      block18_c_hi = $random;
      block18_d_hi = $random;
      block20_x2 = $random;
      block21_in_hi = {$random, $random, $random, $random};
      block22_in = $random;
      block22_state_hi = $random;
      block23_B_hi = $random;
      block24_bump_left = $random;
      block25_b = $random;
      block26_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block28_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block29_a = $random;
      block30_bump_left = $random;
      block31_mode = $random;
      block32_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block33_bump_left = $random;
      block33_ground = $random;
      block37_b = $random;
      block37_c = $random;
      block38_a = $random;
      block39_p1b = $random;
      block39_p1e = $random;
      block39_p2a = $random;
      block39_p2c = $random;
      block39_p2d = $random;
      block40_d_hi = $random;
      block41_b = $random;
      block42_in_hi = $random;
      block43_in_hi = $random;
      block44_a = $random;
      block45_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block45_sel = $random;
      block46_in_hi = $random;
      block47_in_hi = {$random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{2'b0, block43_pos}, {3'b0, block44_out_nand}, {3'b0, block44_out_anotb}, block45_out, block47_out, {3'b0, block48_out}, {3'b0, block48_out_n}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_bump_left=%h, block1_bump_right=%h, block1_ground=%h, block2_in_hi=%h, block3_b_hi=%h, block4_a=%h, block5_d_hi=%h, block6_c=%h, block8_in_hi=%h, block9_b=%h, block10_in_hi=%h, block14_predict_valid=%h, block14_predict_taken=%h, block14_train_mispredicted=%h, block14_train_history=%h, block15_j=%h, block17_in_hi=%h, block18_a_hi=%h, block18_b=%h, block18_c_hi=%h, block18_d_hi=%h, block20_x2=%h, block21_in_hi=%h, block22_in=%h, block22_state_hi=%h, block23_B_hi=%h, block24_bump_left=%h, block25_b=%h, block26_in_hi=%h, block28_data_hi=%h, block29_a=%h, block30_bump_left=%h, block31_mode=%h, block32_data_hi=%h, block33_bump_left=%h, block33_ground=%h, block37_b=%h, block37_c=%h, block38_a=%h, block39_p1b=%h, block39_p1e=%h, block39_p2a=%h, block39_p2c=%h, block39_p2d=%h, block40_d_hi=%h, block41_b=%h, block42_in_hi=%h, block43_in_hi=%h, block44_a=%h, block45_in_hi=%h, block45_sel=%h, block46_in_hi=%h, block47_in_hi=%h. Got block43_pos=%h, block44_out_nand=%h, block44_out_anotb=%h, block45_out=%h, block47_out=%h, block48_out=%h, block48_out_n=%h. Expected block43_pos=%h, block44_out_nand=%h, block44_out_anotb=%h, block45_out=%h, block47_out=%h, block48_out=%h, block48_out_n=%h.", $time, reset, block1_bump_left, block1_bump_right, block1_ground, block2_in_hi, block3_b_hi, block4_a, block5_d_hi, block6_c, block8_in_hi, block9_b, block10_in_hi, block14_predict_valid, block14_predict_taken, block14_train_mispredicted, block14_train_history, block15_j, block17_in_hi, block18_a_hi, block18_b, block18_c_hi, block18_d_hi, block20_x2, block21_in_hi, block22_in, block22_state_hi, block23_B_hi, block24_bump_left, block25_b, block26_in_hi, block28_data_hi, block29_a, block30_bump_left, block31_mode, block32_data_hi, block33_bump_left, block33_ground, block37_b, block37_c, block38_a, block39_p1b, block39_p1e, block39_p2a, block39_p2c, block39_p2d, block40_d_hi, block41_b, block42_in_hi, block43_in_hi, block44_a, block45_in_hi, block45_sel, block46_in_hi, block47_in_hi, block43_pos, block44_out_nand, block44_out_anotb, block45_out, block47_out, block48_out, block48_out_n, exp_now[121:120], exp_now[116], exp_now[112], exp_now[111:108], exp_now[107:8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[121:120] !== (exp_now[121:120] ^ block43_pos ^ exp_now[121:120])) begin
      if (errors_block43_pos == 0) errortime_block43_pos = $time;
      errors_block43_pos++;
    end
    if (exp_now[116] !== (exp_now[116] ^ block44_out_nand ^ exp_now[116])) begin
      if (errors_block44_out_nand == 0) errortime_block44_out_nand = $time;
      errors_block44_out_nand++;
    end
    if (exp_now[112] !== (exp_now[112] ^ block44_out_anotb ^ exp_now[112])) begin
      if (errors_block44_out_anotb == 0) errortime_block44_out_anotb = $time;
      errors_block44_out_anotb++;
    end
    if (exp_now[111:108] !== (exp_now[111:108] ^ block45_out ^ exp_now[111:108])) begin
      if (errors_block45_out == 0) errortime_block45_out = $time;
      errors_block45_out++;
    end
    if (exp_now[107:8] !== (exp_now[107:8] ^ block47_out ^ exp_now[107:8])) begin
      if (errors_block47_out == 0) errortime_block47_out = $time;
      errors_block47_out++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block48_out ^ exp_now[4])) begin
      if (errors_block48_out == 0) errortime_block48_out = $time;
      errors_block48_out++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block48_out_n ^ exp_now[0])) begin
      if (errors_block48_out_n == 0) errortime_block48_out_n = $time;
      errors_block48_out_n++;
    end
    clocks++;
  end

  final begin
    if (errors_block43_pos) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block43_pos", errors_block43_pos, errortime_block43_pos);
    else $display("Hint: Output '%s' has no mismatches.", "block43_pos");
    if (errors_block44_out_nand) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block44_out_nand", errors_block44_out_nand, errortime_block44_out_nand);
    else $display("Hint: Output '%s' has no mismatches.", "block44_out_nand");
    if (errors_block44_out_anotb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block44_out_anotb", errors_block44_out_anotb, errortime_block44_out_anotb);
    else $display("Hint: Output '%s' has no mismatches.", "block44_out_anotb");
    if (errors_block45_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block45_out", errors_block45_out, errortime_block45_out);
    else $display("Hint: Output '%s' has no mismatches.", "block45_out");
    if (errors_block47_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block47_out", errors_block47_out, errortime_block47_out);
    else $display("Hint: Output '%s' has no mismatches.", "block47_out");
    if (errors_block48_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block48_out", errors_block48_out, errortime_block48_out);
    else $display("Hint: Output '%s' has no mismatches.", "block48_out");
    if (errors_block48_out_n) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block48_out_n", errors_block48_out_n, errortime_block48_out_n);
    else $display("Hint: Output '%s' has no mismatches.", "block48_out_n");
    $display("Hint: Total mismatched samples is %1d out of %1d samples\n", errors, clocks);
    if (errors) $display("SIMULATION FAILED - %0d MISMATCHES DETECTED, FIRST AT TIME %0d", errors, errortime);
    else $display("SIMULATION PASSED");
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", errors, clocks);
  end

  initial begin
    #1000000
    $display("TIMEOUT");
    $finish();
  end

endmodule
