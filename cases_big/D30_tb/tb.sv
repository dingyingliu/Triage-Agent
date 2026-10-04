`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [7:0] block1_d;
  logic [6:0] block3_d_hi;
  logic block4_a;
  logic [2:0] block5_in_hi;
  logic block6_a;
  logic [14:0] block7_a_hi;
  logic [15:0] block7_b;
  logic [14:0] block7_c_hi;
  logic [14:0] block7_d_hi;
  logic [14:0] block7_e_hi;
  logic [14:0] block7_f_hi;
  logic [14:0] block7_g_hi;
  logic [14:0] block7_h_hi;
  logic [15:0] block7_i;
  logic [2:0] block7_sel_hi;
  logic block8_ground;
  logic block10_ground;
  logic [1:0] block11_in_hi;
  logic [30:0] block13_in_hi;
  logic [222:0] block15_in_hi;
  logic block16_in2;
  logic block16_in3;
  logic block17_a;
  logic block17_b;
  logic [511:0] block18_data;
  logic block19_a;
  logic [6:0] block21_d_hi;
  logic block23_b;
  logic block24_p1a;
  logic block24_p1d;
  logic block24_p1e;
  logic block24_p1f;
  logic block24_p2c;
  logic [6:0] block25_in_hi;
  logic [98:0] block26_in_hi;
  logic [96:0] block27_in_hi;
  logic block28_bump_left;
  wire [99:0] block27_out_both;
  wire [99:0] block27_out_any;
  wire [99:0] block27_out_different;
  wire block28_walk_left;
  wire block28_walk_right;

  // expected outputs {block27_out_both, block27_out_any, block27_out_different, block28_walk_left, block28_walk_right}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [307:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [307:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block27_out_both = 0, errortime_block27_out_both = 0;
  int errors_block27_out_any = 0, errortime_block27_out_any = 0;
  int errors_block27_out_different = 0, errortime_block27_out_different = 0;
  int errors_block28_walk_left = 0, errortime_block28_walk_left = 0;
  int errors_block28_walk_right = 0, errortime_block28_walk_right = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_d(block1_d),
    .block3_d_hi(block3_d_hi),
    .block4_a(block4_a),
    .block5_in_hi(block5_in_hi),
    .block6_a(block6_a),
    .block7_a_hi(block7_a_hi),
    .block7_b(block7_b),
    .block7_c_hi(block7_c_hi),
    .block7_d_hi(block7_d_hi),
    .block7_e_hi(block7_e_hi),
    .block7_f_hi(block7_f_hi),
    .block7_g_hi(block7_g_hi),
    .block7_h_hi(block7_h_hi),
    .block7_i(block7_i),
    .block7_sel_hi(block7_sel_hi),
    .block8_ground(block8_ground),
    .block10_ground(block10_ground),
    .block11_in_hi(block11_in_hi),
    .block13_in_hi(block13_in_hi),
    .block15_in_hi(block15_in_hi),
    .block16_in2(block16_in2),
    .block16_in3(block16_in3),
    .block17_a(block17_a),
    .block17_b(block17_b),
    .block18_data(block18_data),
    .block19_a(block19_a),
    .block21_d_hi(block21_d_hi),
    .block23_b(block23_b),
    .block24_p1a(block24_p1a),
    .block24_p1d(block24_p1d),
    .block24_p1e(block24_p1e),
    .block24_p1f(block24_p1f),
    .block24_p2c(block24_p2c),
    .block25_in_hi(block25_in_hi),
    .block26_in_hi(block26_in_hi),
    .block27_in_hi(block27_in_hi),
    .block28_bump_left(block28_bump_left),
    .block27_out_both(block27_out_both),
    .block27_out_any(block27_out_any),
    .block27_out_different(block27_out_different),
    .block28_walk_left(block28_walk_left),
    .block28_walk_right(block28_walk_right)
  );

  initial begin
    reset = 1;
    block1_d = 0;
    block3_d_hi = 0;
    block4_a = 0;
    block5_in_hi = 0;
    block6_a = 0;
    block7_a_hi = 0;
    block7_b = 0;
    block7_c_hi = 0;
    block7_d_hi = 0;
    block7_e_hi = 0;
    block7_f_hi = 0;
    block7_g_hi = 0;
    block7_h_hi = 0;
    block7_i = 0;
    block7_sel_hi = 0;
    block8_ground = 0;
    block10_ground = 0;
    block11_in_hi = 0;
    block13_in_hi = 0;
    block15_in_hi = 0;
    block16_in2 = 0;
    block16_in3 = 0;
    block17_a = 0;
    block17_b = 0;
    block18_data = 0;
    block19_a = 0;
    block21_d_hi = 0;
    block23_b = 0;
    block24_p1a = 0;
    block24_p1d = 0;
    block24_p1e = 0;
    block24_p1f = 0;
    block24_p2c = 0;
    block25_in_hi = 0;
    block26_in_hi = 0;
    block27_in_hi = 0;
    block28_bump_left = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_d = $random;
      block3_d_hi = $random;
      block4_a = $random;
      block5_in_hi = $random;
      block6_a = $random;
      block7_a_hi = $random;
      block7_b = $random;
      block7_c_hi = $random;
      block7_d_hi = $random;
      block7_e_hi = $random;
      block7_f_hi = $random;
      block7_g_hi = $random;
      block7_h_hi = $random;
      block7_i = $random;
      block7_sel_hi = $random;
      block8_ground = $random;
      block10_ground = $random;
      block11_in_hi = $random;
      block13_in_hi = $random;
      block15_in_hi = {$random, $random, $random, $random, $random, $random, $random};
      block16_in2 = $random;
      block16_in3 = $random;
      block17_a = $random;
      block17_b = $random;
      block18_data = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block19_a = $random;
      block21_d_hi = $random;
      block23_b = $random;
      block24_p1a = $random;
      block24_p1d = $random;
      block24_p1e = $random;
      block24_p1f = $random;
      block24_p2c = $random;
      block25_in_hi = $random;
      block26_in_hi = {$random, $random, $random, $random};
      block27_in_hi = {$random, $random, $random, $random};
      block28_bump_left = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block27_out_both, block27_out_any, block27_out_different, {3'b0, block28_walk_left}, {3'b0, block28_walk_right}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_d=%h, block3_d_hi=%h, block4_a=%h, block5_in_hi=%h, block6_a=%h, block7_a_hi=%h, block7_b=%h, block7_c_hi=%h, block7_d_hi=%h, block7_e_hi=%h, block7_f_hi=%h, block7_g_hi=%h, block7_h_hi=%h, block7_i=%h, block7_sel_hi=%h, block8_ground=%h, block10_ground=%h, block11_in_hi=%h, block13_in_hi=%h, block15_in_hi=%h, block16_in2=%h, block16_in3=%h, block17_a=%h, block17_b=%h, block18_data=%h, block19_a=%h, block21_d_hi=%h, block23_b=%h, block24_p1a=%h, block24_p1d=%h, block24_p1e=%h, block24_p1f=%h, block24_p2c=%h, block25_in_hi=%h, block26_in_hi=%h, block27_in_hi=%h, block28_bump_left=%h. Got block27_out_both=%h, block27_out_any=%h, block27_out_different=%h, block28_walk_left=%h, block28_walk_right=%h. Expected block27_out_both=%h, block27_out_any=%h, block27_out_different=%h, block28_walk_left=%h, block28_walk_right=%h.", $time, reset, block1_d, block3_d_hi, block4_a, block5_in_hi, block6_a, block7_a_hi, block7_b, block7_c_hi, block7_d_hi, block7_e_hi, block7_f_hi, block7_g_hi, block7_h_hi, block7_i, block7_sel_hi, block8_ground, block10_ground, block11_in_hi, block13_in_hi, block15_in_hi, block16_in2, block16_in3, block17_a, block17_b, block18_data, block19_a, block21_d_hi, block23_b, block24_p1a, block24_p1d, block24_p1e, block24_p1f, block24_p2c, block25_in_hi, block26_in_hi, block27_in_hi, block28_bump_left, block27_out_both, block27_out_any, block27_out_different, block28_walk_left, block28_walk_right, exp_now[307:208], exp_now[207:108], exp_now[107:8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[307:208] !== (exp_now[307:208] ^ block27_out_both ^ exp_now[307:208])) begin
      if (errors_block27_out_both == 0) errortime_block27_out_both = $time;
      errors_block27_out_both++;
    end
    if (exp_now[207:108] !== (exp_now[207:108] ^ block27_out_any ^ exp_now[207:108])) begin
      if (errors_block27_out_any == 0) errortime_block27_out_any = $time;
      errors_block27_out_any++;
    end
    if (exp_now[107:8] !== (exp_now[107:8] ^ block27_out_different ^ exp_now[107:8])) begin
      if (errors_block27_out_different == 0) errortime_block27_out_different = $time;
      errors_block27_out_different++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block28_walk_left ^ exp_now[4])) begin
      if (errors_block28_walk_left == 0) errortime_block28_walk_left = $time;
      errors_block28_walk_left++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block28_walk_right ^ exp_now[0])) begin
      if (errors_block28_walk_right == 0) errortime_block28_walk_right = $time;
      errors_block28_walk_right++;
    end
    clocks++;
  end

  final begin
    if (errors_block27_out_both) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block27_out_both", errors_block27_out_both, errortime_block27_out_both);
    else $display("Hint: Output '%s' has no mismatches.", "block27_out_both");
    if (errors_block27_out_any) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block27_out_any", errors_block27_out_any, errortime_block27_out_any);
    else $display("Hint: Output '%s' has no mismatches.", "block27_out_any");
    if (errors_block27_out_different) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block27_out_different", errors_block27_out_different, errortime_block27_out_different);
    else $display("Hint: Output '%s' has no mismatches.", "block27_out_different");
    if (errors_block28_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block28_walk_left", errors_block28_walk_left, errortime_block28_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block28_walk_left");
    if (errors_block28_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block28_walk_right", errors_block28_walk_right, errortime_block28_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block28_walk_right");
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
