`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [2:0] block1_a;
  logic [2:0] block1_b;
  logic [508:0] block2_data_hi;
  logic [31:0] block4_train_history;
  logic block6_ground;
  logic [6:0] block7_in_hi;
  logic [7:0] block8_a;
  logic [6:0] block8_b_hi;
  logic [1:0] block9_a_hi;
  logic block10_in1;
  logic block10_in2;
  logic block15_a;
  logic block15_c;
  logic [6:0] block19_a_hi;
  logic [7:0] block19_b;
  logic [6:0] block19_c_hi;
  logic [6:0] block19_d_hi;
  logic block20_b;
  logic block21_a;
  logic block21_b;
  logic block21_c;
  logic [6:0] block22_d_hi;
  logic block25_b;
  logic [1:0] block29_in_hi;
  logic [5:0] block30_in_hi;
  logic [1020:0] block31_in_hi;
  logic [6:0] block31_sel_hi;
  logic [95:0] block32_in_hi;
  logic block33_bump_left;
  logic block34_b;
  logic block35_c;
  wire block33_aaah;
  wire block34_out_and;
  wire block34_out_xor;
  wire block34_out_nor;
  wire block34_out_anotb;
  wire block36_walk_left;
  wire block36_walk_right;
  wire block36_aaah;

  // expected outputs {block33_aaah, block34_out_and, block34_out_xor, block34_out_nor, block34_out_anotb, block36_walk_left, block36_walk_right, block36_aaah}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [31:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [31:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block33_aaah = 0, errortime_block33_aaah = 0;
  int errors_block34_out_and = 0, errortime_block34_out_and = 0;
  int errors_block34_out_xor = 0, errortime_block34_out_xor = 0;
  int errors_block34_out_nor = 0, errortime_block34_out_nor = 0;
  int errors_block34_out_anotb = 0, errortime_block34_out_anotb = 0;
  int errors_block36_walk_left = 0, errortime_block36_walk_left = 0;
  int errors_block36_walk_right = 0, errortime_block36_walk_right = 0;
  int errors_block36_aaah = 0, errortime_block36_aaah = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block2_data_hi(block2_data_hi),
    .block4_train_history(block4_train_history),
    .block6_ground(block6_ground),
    .block7_in_hi(block7_in_hi),
    .block8_a(block8_a),
    .block8_b_hi(block8_b_hi),
    .block9_a_hi(block9_a_hi),
    .block10_in1(block10_in1),
    .block10_in2(block10_in2),
    .block15_a(block15_a),
    .block15_c(block15_c),
    .block19_a_hi(block19_a_hi),
    .block19_b(block19_b),
    .block19_c_hi(block19_c_hi),
    .block19_d_hi(block19_d_hi),
    .block20_b(block20_b),
    .block21_a(block21_a),
    .block21_b(block21_b),
    .block21_c(block21_c),
    .block22_d_hi(block22_d_hi),
    .block25_b(block25_b),
    .block29_in_hi(block29_in_hi),
    .block30_in_hi(block30_in_hi),
    .block31_in_hi(block31_in_hi),
    .block31_sel_hi(block31_sel_hi),
    .block32_in_hi(block32_in_hi),
    .block33_bump_left(block33_bump_left),
    .block34_b(block34_b),
    .block35_c(block35_c),
    .block33_aaah(block33_aaah),
    .block34_out_and(block34_out_and),
    .block34_out_xor(block34_out_xor),
    .block34_out_nor(block34_out_nor),
    .block34_out_anotb(block34_out_anotb),
    .block36_walk_left(block36_walk_left),
    .block36_walk_right(block36_walk_right),
    .block36_aaah(block36_aaah)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block2_data_hi = 0;
    block4_train_history = 0;
    block6_ground = 0;
    block7_in_hi = 0;
    block8_a = 0;
    block8_b_hi = 0;
    block9_a_hi = 0;
    block10_in1 = 0;
    block10_in2 = 0;
    block15_a = 0;
    block15_c = 0;
    block19_a_hi = 0;
    block19_b = 0;
    block19_c_hi = 0;
    block19_d_hi = 0;
    block20_b = 0;
    block21_a = 0;
    block21_b = 0;
    block21_c = 0;
    block22_d_hi = 0;
    block25_b = 0;
    block29_in_hi = 0;
    block30_in_hi = 0;
    block31_in_hi = 0;
    block31_sel_hi = 0;
    block32_in_hi = 0;
    block33_bump_left = 0;
    block34_b = 0;
    block35_c = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block2_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block4_train_history = $random;
      block6_ground = $random;
      block7_in_hi = $random;
      block8_a = $random;
      block8_b_hi = $random;
      block9_a_hi = $random;
      block10_in1 = $random;
      block10_in2 = $random;
      block15_a = $random;
      block15_c = $random;
      block19_a_hi = $random;
      block19_b = $random;
      block19_c_hi = $random;
      block19_d_hi = $random;
      block20_b = $random;
      block21_a = $random;
      block21_b = $random;
      block21_c = $random;
      block22_d_hi = $random;
      block25_b = $random;
      block29_in_hi = $random;
      block30_in_hi = $random;
      block31_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block31_sel_hi = $random;
      block32_in_hi = {$random, $random, $random};
      block33_bump_left = $random;
      block34_b = $random;
      block35_c = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block33_aaah}, {3'b0, block34_out_and}, {3'b0, block34_out_xor}, {3'b0, block34_out_nor}, {3'b0, block34_out_anotb}, {3'b0, block36_walk_left}, {3'b0, block36_walk_right}, {3'b0, block36_aaah}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block2_data_hi=%h, block4_train_history=%h, block6_ground=%h, block7_in_hi=%h, block8_a=%h, block8_b_hi=%h, block9_a_hi=%h, block10_in1=%h, block10_in2=%h, block15_a=%h, block15_c=%h, block19_a_hi=%h, block19_b=%h, block19_c_hi=%h, block19_d_hi=%h, block20_b=%h, block21_a=%h, block21_b=%h, block21_c=%h, block22_d_hi=%h, block25_b=%h, block29_in_hi=%h, block30_in_hi=%h, block31_in_hi=%h, block31_sel_hi=%h, block32_in_hi=%h, block33_bump_left=%h, block34_b=%h, block35_c=%h. Got block33_aaah=%h, block34_out_and=%h, block34_out_xor=%h, block34_out_nor=%h, block34_out_anotb=%h, block36_walk_left=%h, block36_walk_right=%h, block36_aaah=%h. Expected block33_aaah=%h, block34_out_and=%h, block34_out_xor=%h, block34_out_nor=%h, block34_out_anotb=%h, block36_walk_left=%h, block36_walk_right=%h, block36_aaah=%h.", $time, reset, block1_a, block1_b, block2_data_hi, block4_train_history, block6_ground, block7_in_hi, block8_a, block8_b_hi, block9_a_hi, block10_in1, block10_in2, block15_a, block15_c, block19_a_hi, block19_b, block19_c_hi, block19_d_hi, block20_b, block21_a, block21_b, block21_c, block22_d_hi, block25_b, block29_in_hi, block30_in_hi, block31_in_hi, block31_sel_hi, block32_in_hi, block33_bump_left, block34_b, block35_c, block33_aaah, block34_out_and, block34_out_xor, block34_out_nor, block34_out_anotb, block36_walk_left, block36_walk_right, block36_aaah, exp_now[28], exp_now[24], exp_now[20], exp_now[16], exp_now[12], exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[28] !== (exp_now[28] ^ block33_aaah ^ exp_now[28])) begin
      if (errors_block33_aaah == 0) errortime_block33_aaah = $time;
      errors_block33_aaah++;
    end
    if (exp_now[24] !== (exp_now[24] ^ block34_out_and ^ exp_now[24])) begin
      if (errors_block34_out_and == 0) errortime_block34_out_and = $time;
      errors_block34_out_and++;
    end
    if (exp_now[20] !== (exp_now[20] ^ block34_out_xor ^ exp_now[20])) begin
      if (errors_block34_out_xor == 0) errortime_block34_out_xor = $time;
      errors_block34_out_xor++;
    end
    if (exp_now[16] !== (exp_now[16] ^ block34_out_nor ^ exp_now[16])) begin
      if (errors_block34_out_nor == 0) errortime_block34_out_nor = $time;
      errors_block34_out_nor++;
    end
    if (exp_now[12] !== (exp_now[12] ^ block34_out_anotb ^ exp_now[12])) begin
      if (errors_block34_out_anotb == 0) errortime_block34_out_anotb = $time;
      errors_block34_out_anotb++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block36_walk_left ^ exp_now[8])) begin
      if (errors_block36_walk_left == 0) errortime_block36_walk_left = $time;
      errors_block36_walk_left++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block36_walk_right ^ exp_now[4])) begin
      if (errors_block36_walk_right == 0) errortime_block36_walk_right = $time;
      errors_block36_walk_right++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block36_aaah ^ exp_now[0])) begin
      if (errors_block36_aaah == 0) errortime_block36_aaah = $time;
      errors_block36_aaah++;
    end
    clocks++;
  end

  final begin
    if (errors_block33_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block33_aaah", errors_block33_aaah, errortime_block33_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block33_aaah");
    if (errors_block34_out_and) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block34_out_and", errors_block34_out_and, errortime_block34_out_and);
    else $display("Hint: Output '%s' has no mismatches.", "block34_out_and");
    if (errors_block34_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block34_out_xor", errors_block34_out_xor, errortime_block34_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block34_out_xor");
    if (errors_block34_out_nor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block34_out_nor", errors_block34_out_nor, errortime_block34_out_nor);
    else $display("Hint: Output '%s' has no mismatches.", "block34_out_nor");
    if (errors_block34_out_anotb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block34_out_anotb", errors_block34_out_anotb, errortime_block34_out_anotb);
    else $display("Hint: Output '%s' has no mismatches.", "block34_out_anotb");
    if (errors_block36_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block36_walk_left", errors_block36_walk_left, errortime_block36_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block36_walk_left");
    if (errors_block36_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block36_walk_right", errors_block36_walk_right, errortime_block36_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block36_walk_right");
    if (errors_block36_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block36_aaah", errors_block36_aaah, errortime_block36_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block36_aaah");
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
