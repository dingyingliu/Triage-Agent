`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in;
  logic [1:0] block1_state;
  logic block2_b;
  logic block2_c;
  logic block3_a;
  logic block4_load;
  logic [509:0] block4_data_hi;
  logic [98:0] block5_in_hi;
  logic block6_a;
  logic block6_c;
  logic [6:0] block8_in_hi;
  logic [1:0] block9_in_hi;
  logic [1:0] block13_a_hi;
  logic [6:0] block14_a_hi;
  logic [6:0] block14_c_hi;
  logic [7:0] block14_d;
  logic [1023:0] block16_in;
  logic block17_b;
  logic [98:0] block18_in_hi;
  logic block19_a;
  logic [2:0] block20_in_hi;
  logic [2:0] block21_data0_hi;
  logic [2:0] block21_data2_hi;
  logic [3:0] block21_data3;
  logic [2:0] block21_data4_hi;
  logic [3:0] block21_data5;
  logic block22_A_hi;
  logic [30:0] block24_in_hi;
  logic [479:0] block25_data_hi;
  logic block27_predict_valid;
  logic block27_predict_taken;
  logic block27_train_taken;
  logic [29:0] block27_train_history_hi;
  logic [6:0] block30_in_hi;
  logic block33_in1;
  logic block33_in2;
  logic [2:0] block34_in_hi;
  logic block35_bump_left;
  logic [6:0] block36_a_hi;
  logic [6:0] block36_b_hi;
  wire [7:0] block31_q;
  wire block35_walk_left;
  wire block35_aaah;
  wire [7:0] block36_s;
  wire block36_overflow;

  // expected outputs {block31_q, block35_walk_left, block35_aaah, block36_s, block36_overflow}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [27:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [27:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block31_q = 0, errortime_block31_q = 0;
  int errors_block35_walk_left = 0, errortime_block35_walk_left = 0;
  int errors_block35_aaah = 0, errortime_block35_aaah = 0;
  int errors_block36_s = 0, errortime_block36_s = 0;
  int errors_block36_overflow = 0, errortime_block36_overflow = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block1_state(block1_state),
    .block2_b(block2_b),
    .block2_c(block2_c),
    .block3_a(block3_a),
    .block4_load(block4_load),
    .block4_data_hi(block4_data_hi),
    .block5_in_hi(block5_in_hi),
    .block6_a(block6_a),
    .block6_c(block6_c),
    .block8_in_hi(block8_in_hi),
    .block9_in_hi(block9_in_hi),
    .block13_a_hi(block13_a_hi),
    .block14_a_hi(block14_a_hi),
    .block14_c_hi(block14_c_hi),
    .block14_d(block14_d),
    .block16_in(block16_in),
    .block17_b(block17_b),
    .block18_in_hi(block18_in_hi),
    .block19_a(block19_a),
    .block20_in_hi(block20_in_hi),
    .block21_data0_hi(block21_data0_hi),
    .block21_data2_hi(block21_data2_hi),
    .block21_data3(block21_data3),
    .block21_data4_hi(block21_data4_hi),
    .block21_data5(block21_data5),
    .block22_A_hi(block22_A_hi),
    .block24_in_hi(block24_in_hi),
    .block25_data_hi(block25_data_hi),
    .block27_predict_valid(block27_predict_valid),
    .block27_predict_taken(block27_predict_taken),
    .block27_train_taken(block27_train_taken),
    .block27_train_history_hi(block27_train_history_hi),
    .block30_in_hi(block30_in_hi),
    .block33_in1(block33_in1),
    .block33_in2(block33_in2),
    .block34_in_hi(block34_in_hi),
    .block35_bump_left(block35_bump_left),
    .block36_a_hi(block36_a_hi),
    .block36_b_hi(block36_b_hi),
    .block31_q(block31_q),
    .block35_walk_left(block35_walk_left),
    .block35_aaah(block35_aaah),
    .block36_s(block36_s),
    .block36_overflow(block36_overflow)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block1_state = 0;
    block2_b = 0;
    block2_c = 0;
    block3_a = 0;
    block4_load = 0;
    block4_data_hi = 0;
    block5_in_hi = 0;
    block6_a = 0;
    block6_c = 0;
    block8_in_hi = 0;
    block9_in_hi = 0;
    block13_a_hi = 0;
    block14_a_hi = 0;
    block14_c_hi = 0;
    block14_d = 0;
    block16_in = 0;
    block17_b = 0;
    block18_in_hi = 0;
    block19_a = 0;
    block20_in_hi = 0;
    block21_data0_hi = 0;
    block21_data2_hi = 0;
    block21_data3 = 0;
    block21_data4_hi = 0;
    block21_data5 = 0;
    block22_A_hi = 0;
    block24_in_hi = 0;
    block25_data_hi = 0;
    block27_predict_valid = 0;
    block27_predict_taken = 0;
    block27_train_taken = 0;
    block27_train_history_hi = 0;
    block30_in_hi = 0;
    block33_in1 = 0;
    block33_in2 = 0;
    block34_in_hi = 0;
    block35_bump_left = 0;
    block36_a_hi = 0;
    block36_b_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block1_state = $random;
      block2_b = $random;
      block2_c = $random;
      block3_a = $random;
      block4_load = $random;
      block4_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block5_in_hi = {$random, $random, $random, $random};
      block6_a = $random;
      block6_c = $random;
      block8_in_hi = $random;
      block9_in_hi = $random;
      block13_a_hi = $random;
      block14_a_hi = $random;
      block14_c_hi = $random;
      block14_d = $random;
      block16_in = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block17_b = $random;
      block18_in_hi = {$random, $random, $random, $random};
      block19_a = $random;
      block20_in_hi = $random;
      block21_data0_hi = $random;
      block21_data2_hi = $random;
      block21_data3 = $random;
      block21_data4_hi = $random;
      block21_data5 = $random;
      block22_A_hi = $random;
      block24_in_hi = $random;
      block25_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block27_predict_valid = $random;
      block27_predict_taken = $random;
      block27_train_taken = $random;
      block27_train_history_hi = $random;
      block30_in_hi = $random;
      block33_in1 = $random;
      block33_in2 = $random;
      block34_in_hi = $random;
      block35_bump_left = $random;
      block36_a_hi = $random;
      block36_b_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block31_q, {3'b0, block35_walk_left}, {3'b0, block35_aaah}, block36_s, {3'b0, block36_overflow}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block1_state=%h, block2_b=%h, block2_c=%h, block3_a=%h, block4_load=%h, block4_data_hi=%h, block5_in_hi=%h, block6_a=%h, block6_c=%h, block8_in_hi=%h, block9_in_hi=%h, block13_a_hi=%h, block14_a_hi=%h, block14_c_hi=%h, block14_d=%h, block16_in=%h, block17_b=%h, block18_in_hi=%h, block19_a=%h, block20_in_hi=%h, block21_data0_hi=%h, block21_data2_hi=%h, block21_data3=%h, block21_data4_hi=%h, block21_data5=%h, block22_A_hi=%h, block24_in_hi=%h, block25_data_hi=%h, block27_predict_valid=%h, block27_predict_taken=%h, block27_train_taken=%h, block27_train_history_hi=%h, block30_in_hi=%h, block33_in1=%h, block33_in2=%h, block34_in_hi=%h, block35_bump_left=%h, block36_a_hi=%h, block36_b_hi=%h. Got block31_q=%h, block35_walk_left=%h, block35_aaah=%h, block36_s=%h, block36_overflow=%h. Expected block31_q=%h, block35_walk_left=%h, block35_aaah=%h, block36_s=%h, block36_overflow=%h.", $time, reset, block1_in, block1_state, block2_b, block2_c, block3_a, block4_load, block4_data_hi, block5_in_hi, block6_a, block6_c, block8_in_hi, block9_in_hi, block13_a_hi, block14_a_hi, block14_c_hi, block14_d, block16_in, block17_b, block18_in_hi, block19_a, block20_in_hi, block21_data0_hi, block21_data2_hi, block21_data3, block21_data4_hi, block21_data5, block22_A_hi, block24_in_hi, block25_data_hi, block27_predict_valid, block27_predict_taken, block27_train_taken, block27_train_history_hi, block30_in_hi, block33_in1, block33_in2, block34_in_hi, block35_bump_left, block36_a_hi, block36_b_hi, block31_q, block35_walk_left, block35_aaah, block36_s, block36_overflow, exp_now[27:20], exp_now[16], exp_now[12], exp_now[11:4], exp_now[0]);
      end
    end
    if (exp_now[27:20] !== (exp_now[27:20] ^ block31_q ^ exp_now[27:20])) begin
      if (errors_block31_q == 0) errortime_block31_q = $time;
      errors_block31_q++;
    end
    if (exp_now[16] !== (exp_now[16] ^ block35_walk_left ^ exp_now[16])) begin
      if (errors_block35_walk_left == 0) errortime_block35_walk_left = $time;
      errors_block35_walk_left++;
    end
    if (exp_now[12] !== (exp_now[12] ^ block35_aaah ^ exp_now[12])) begin
      if (errors_block35_aaah == 0) errortime_block35_aaah = $time;
      errors_block35_aaah++;
    end
    if (exp_now[11:4] !== (exp_now[11:4] ^ block36_s ^ exp_now[11:4])) begin
      if (errors_block36_s == 0) errortime_block36_s = $time;
      errors_block36_s++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block36_overflow ^ exp_now[0])) begin
      if (errors_block36_overflow == 0) errortime_block36_overflow = $time;
      errors_block36_overflow++;
    end
    clocks++;
  end

  final begin
    if (errors_block31_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block31_q", errors_block31_q, errortime_block31_q);
    else $display("Hint: Output '%s' has no mismatches.", "block31_q");
    if (errors_block35_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block35_walk_left", errors_block35_walk_left, errortime_block35_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block35_walk_left");
    if (errors_block35_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block35_aaah", errors_block35_aaah, errortime_block35_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block35_aaah");
    if (errors_block36_s) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block36_s", errors_block36_s, errortime_block36_s);
    else $display("Hint: Output '%s' has no mismatches.", "block36_s");
    if (errors_block36_overflow) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block36_overflow", errors_block36_overflow, errortime_block36_overflow);
    else $display("Hint: Output '%s' has no mismatches.", "block36_overflow");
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
