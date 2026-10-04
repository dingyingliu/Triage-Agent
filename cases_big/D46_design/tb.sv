`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in1;
  logic block1_in2;
  logic block1_in3;
  logic [6:0] block2_code_hi;
  logic block3_b;
  logic [1022:0] block4_in_hi;
  logic [6:0] block4_sel_hi;
  logic [1:0] block6_A;
  logic block6_B_hi;
  logic block7_load;
  logic [510:0] block7_data_hi;
  logic [98:0] block8_in_hi;
  logic block9_a;
  logic block9_b;
  logic block10_d;
  logic block12_bump_left;
  logic block12_ground;
  logic [15:0] block13_a;
  logic [14:0] block13_b_hi;
  logic [15:0] block13_c;
  logic [14:0] block13_d_hi;
  logic [15:0] block13_e;
  logic [15:0] block13_f;
  logic [14:0] block13_g_hi;
  logic [14:0] block13_h_hi;
  logic [15:0] block13_i;
  logic [3:0] block13_sel;
  logic [6:0] block14_in_hi;
  logic [98:0] block15_in_hi;
  logic [6:0] block16_a_hi;
  logic [6:0] block16_b_hi;
  logic [7:0] block16_c;
  logic [7:0] block16_d;
  logic block17_too_hot;
  logic block18_x1;
  logic block19_train_taken;
  logic [30:0] block19_train_history_hi;
  logic [2:0] block20_a;
  logic block21_a;
  logic block22_b;
  logic block22_d;
  logic [2:0] block23_x_hi;
  logic [1:0] block24_in_hi;
  logic [1:0] block25_a_hi;
  logic block28_j;
  logic [6:0] block29_in_hi;
  logic block30_a;
  logic [2:0] block32_in_hi;
  logic [5:0] block33_d_hi;
  logic [91:0] block34_in_hi;
  logic block35_p1e;
  logic block35_p2c;
  wire block35_p1y;
  wire block35_p2y;
  wire [3:0] block36_q;

  // expected outputs {block35_p1y, block35_p2y, block36_q}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [11:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [11:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block35_p1y = 0, errortime_block35_p1y = 0;
  int errors_block35_p2y = 0, errortime_block35_p2y = 0;
  int errors_block36_q = 0, errortime_block36_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in1(block1_in1),
    .block1_in2(block1_in2),
    .block1_in3(block1_in3),
    .block2_code_hi(block2_code_hi),
    .block3_b(block3_b),
    .block4_in_hi(block4_in_hi),
    .block4_sel_hi(block4_sel_hi),
    .block6_A(block6_A),
    .block6_B_hi(block6_B_hi),
    .block7_load(block7_load),
    .block7_data_hi(block7_data_hi),
    .block8_in_hi(block8_in_hi),
    .block9_a(block9_a),
    .block9_b(block9_b),
    .block10_d(block10_d),
    .block12_bump_left(block12_bump_left),
    .block12_ground(block12_ground),
    .block13_a(block13_a),
    .block13_b_hi(block13_b_hi),
    .block13_c(block13_c),
    .block13_d_hi(block13_d_hi),
    .block13_e(block13_e),
    .block13_f(block13_f),
    .block13_g_hi(block13_g_hi),
    .block13_h_hi(block13_h_hi),
    .block13_i(block13_i),
    .block13_sel(block13_sel),
    .block14_in_hi(block14_in_hi),
    .block15_in_hi(block15_in_hi),
    .block16_a_hi(block16_a_hi),
    .block16_b_hi(block16_b_hi),
    .block16_c(block16_c),
    .block16_d(block16_d),
    .block17_too_hot(block17_too_hot),
    .block18_x1(block18_x1),
    .block19_train_taken(block19_train_taken),
    .block19_train_history_hi(block19_train_history_hi),
    .block20_a(block20_a),
    .block21_a(block21_a),
    .block22_b(block22_b),
    .block22_d(block22_d),
    .block23_x_hi(block23_x_hi),
    .block24_in_hi(block24_in_hi),
    .block25_a_hi(block25_a_hi),
    .block28_j(block28_j),
    .block29_in_hi(block29_in_hi),
    .block30_a(block30_a),
    .block32_in_hi(block32_in_hi),
    .block33_d_hi(block33_d_hi),
    .block34_in_hi(block34_in_hi),
    .block35_p1e(block35_p1e),
    .block35_p2c(block35_p2c),
    .block35_p1y(block35_p1y),
    .block35_p2y(block35_p2y),
    .block36_q(block36_q)
  );

  initial begin
    reset = 1;
    block1_in1 = 0;
    block1_in2 = 0;
    block1_in3 = 0;
    block2_code_hi = 0;
    block3_b = 0;
    block4_in_hi = 0;
    block4_sel_hi = 0;
    block6_A = 0;
    block6_B_hi = 0;
    block7_load = 0;
    block7_data_hi = 0;
    block8_in_hi = 0;
    block9_a = 0;
    block9_b = 0;
    block10_d = 0;
    block12_bump_left = 0;
    block12_ground = 0;
    block13_a = 0;
    block13_b_hi = 0;
    block13_c = 0;
    block13_d_hi = 0;
    block13_e = 0;
    block13_f = 0;
    block13_g_hi = 0;
    block13_h_hi = 0;
    block13_i = 0;
    block13_sel = 0;
    block14_in_hi = 0;
    block15_in_hi = 0;
    block16_a_hi = 0;
    block16_b_hi = 0;
    block16_c = 0;
    block16_d = 0;
    block17_too_hot = 0;
    block18_x1 = 0;
    block19_train_taken = 0;
    block19_train_history_hi = 0;
    block20_a = 0;
    block21_a = 0;
    block22_b = 0;
    block22_d = 0;
    block23_x_hi = 0;
    block24_in_hi = 0;
    block25_a_hi = 0;
    block28_j = 0;
    block29_in_hi = 0;
    block30_a = 0;
    block32_in_hi = 0;
    block33_d_hi = 0;
    block34_in_hi = 0;
    block35_p1e = 0;
    block35_p2c = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in1 = $random;
      block1_in2 = $random;
      block1_in3 = $random;
      block2_code_hi = $random;
      block3_b = $random;
      block4_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block4_sel_hi = $random;
      block6_A = $random;
      block6_B_hi = $random;
      block7_load = $random;
      block7_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block8_in_hi = {$random, $random, $random, $random};
      block9_a = $random;
      block9_b = $random;
      block10_d = $random;
      block12_bump_left = $random;
      block12_ground = $random;
      block13_a = $random;
      block13_b_hi = $random;
      block13_c = $random;
      block13_d_hi = $random;
      block13_e = $random;
      block13_f = $random;
      block13_g_hi = $random;
      block13_h_hi = $random;
      block13_i = $random;
      block13_sel = $random;
      block14_in_hi = $random;
      block15_in_hi = {$random, $random, $random, $random};
      block16_a_hi = $random;
      block16_b_hi = $random;
      block16_c = $random;
      block16_d = $random;
      block17_too_hot = $random;
      block18_x1 = $random;
      block19_train_taken = $random;
      block19_train_history_hi = $random;
      block20_a = $random;
      block21_a = $random;
      block22_b = $random;
      block22_d = $random;
      block23_x_hi = $random;
      block24_in_hi = $random;
      block25_a_hi = $random;
      block28_j = $random;
      block29_in_hi = $random;
      block30_a = $random;
      block32_in_hi = $random;
      block33_d_hi = $random;
      block34_in_hi = {$random, $random, $random};
      block35_p1e = $random;
      block35_p2c = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block35_p1y}, {3'b0, block35_p2y}, block36_q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in1=%h, block1_in2=%h, block1_in3=%h, block2_code_hi=%h, block3_b=%h, block4_in_hi=%h, block4_sel_hi=%h, block6_A=%h, block6_B_hi=%h, block7_load=%h, block7_data_hi=%h, block8_in_hi=%h, block9_a=%h, block9_b=%h, block10_d=%h, block12_bump_left=%h, block12_ground=%h, block13_a=%h, block13_b_hi=%h, block13_c=%h, block13_d_hi=%h, block13_e=%h, block13_f=%h, block13_g_hi=%h, block13_h_hi=%h, block13_i=%h, block13_sel=%h, block14_in_hi=%h, block15_in_hi=%h, block16_a_hi=%h, block16_b_hi=%h, block16_c=%h, block16_d=%h, block17_too_hot=%h, block18_x1=%h, block19_train_taken=%h, block19_train_history_hi=%h, block20_a=%h, block21_a=%h, block22_b=%h, block22_d=%h, block23_x_hi=%h, block24_in_hi=%h, block25_a_hi=%h, block28_j=%h, block29_in_hi=%h, block30_a=%h, block32_in_hi=%h, block33_d_hi=%h, block34_in_hi=%h, block35_p1e=%h, block35_p2c=%h. Got block35_p1y=%h, block35_p2y=%h, block36_q=%h. Expected block35_p1y=%h, block35_p2y=%h, block36_q=%h.", $time, reset, block1_in1, block1_in2, block1_in3, block2_code_hi, block3_b, block4_in_hi, block4_sel_hi, block6_A, block6_B_hi, block7_load, block7_data_hi, block8_in_hi, block9_a, block9_b, block10_d, block12_bump_left, block12_ground, block13_a, block13_b_hi, block13_c, block13_d_hi, block13_e, block13_f, block13_g_hi, block13_h_hi, block13_i, block13_sel, block14_in_hi, block15_in_hi, block16_a_hi, block16_b_hi, block16_c, block16_d, block17_too_hot, block18_x1, block19_train_taken, block19_train_history_hi, block20_a, block21_a, block22_b, block22_d, block23_x_hi, block24_in_hi, block25_a_hi, block28_j, block29_in_hi, block30_a, block32_in_hi, block33_d_hi, block34_in_hi, block35_p1e, block35_p2c, block35_p1y, block35_p2y, block36_q, exp_now[8], exp_now[4], exp_now[3:0]);
      end
    end
    if (exp_now[8] !== (exp_now[8] ^ block35_p1y ^ exp_now[8])) begin
      if (errors_block35_p1y == 0) errortime_block35_p1y = $time;
      errors_block35_p1y++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block35_p2y ^ exp_now[4])) begin
      if (errors_block35_p2y == 0) errortime_block35_p2y = $time;
      errors_block35_p2y++;
    end
    if (exp_now[3:0] !== (exp_now[3:0] ^ block36_q ^ exp_now[3:0])) begin
      if (errors_block36_q == 0) errortime_block36_q = $time;
      errors_block36_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block35_p1y) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block35_p1y", errors_block35_p1y, errortime_block35_p1y);
    else $display("Hint: Output '%s' has no mismatches.", "block35_p1y");
    if (errors_block35_p2y) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block35_p2y", errors_block35_p2y, errortime_block35_p2y);
    else $display("Hint: Output '%s' has no mismatches.", "block35_p2y");
    if (errors_block36_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block36_q", errors_block36_q, errortime_block36_q);
    else $display("Hint: Output '%s' has no mismatches.", "block36_q");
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
