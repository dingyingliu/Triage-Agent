`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_x;
  logic block1_y;
  logic block3_b;
  logic [2:0] block4_in_hi;
  logic [95:0] block6_in_hi;
  logic block8_c;
  logic [6:0] block10_in_hi;
  logic block11_a;
  logic block11_b;
  logic block11_c;
  logic block12_train_mispredicted;
  logic block12_train_taken;
  logic [30:0] block12_train_history_hi;
  logic [503:0] block13_data_hi;
  logic block16_in;
  logic block16_state_hi;
  logic block18_a;
  logic block18_c;
  logic block21_x3;
  logic block21_x1;
  logic [6:0] block22_a_hi;
  logic [6:0] block22_b_hi;
  logic [6:0] block22_c_hi;
  logic [7:0] block22_d;
  logic block24_c;
  logic block24_d;
  logic [411:0] block25_data_hi;
  logic block26_mode;
  logic block26_fan_on;
  logic [1:0] block27_sel_hi;
  logic [3:0] block27_data0;
  logic [2:0] block27_data1_hi;
  logic [2:0] block27_data2_hi;
  logic [1:0] block27_data4_hi;
  logic [3:0] block27_data5;
  logic block28_a;
  logic [6:0] block30_d_hi;
  logic [7:0] block32_a;
  logic [3:0] block32_b_hi;
  logic [14:0] block33_a_hi;
  logic [7:0] block33_b_hi;
  logic [14:0] block33_c_hi;
  logic [14:0] block33_d_hi;
  logic [14:0] block33_e_hi;
  logic [15:0] block33_f;
  logic [13:0] block33_g_hi;
  logic [7:0] block33_h_hi;
  logic [238:0] block34_in_hi;
  logic [23:0] block35_in_hi;
  logic [1:0] block37_a_hi;
  logic [6:0] block39_in_hi;
  wire block38_aaah;
  wire block40_walk_left;
  wire block40_walk_right;
  wire block40_aaah;

  // expected outputs {block38_aaah, block40_walk_left, block40_walk_right, block40_aaah}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [15:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [15:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block38_aaah = 0, errortime_block38_aaah = 0;
  int errors_block40_walk_left = 0, errortime_block40_walk_left = 0;
  int errors_block40_walk_right = 0, errortime_block40_walk_right = 0;
  int errors_block40_aaah = 0, errortime_block40_aaah = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_x(block1_x),
    .block1_y(block1_y),
    .block3_b(block3_b),
    .block4_in_hi(block4_in_hi),
    .block6_in_hi(block6_in_hi),
    .block8_c(block8_c),
    .block10_in_hi(block10_in_hi),
    .block11_a(block11_a),
    .block11_b(block11_b),
    .block11_c(block11_c),
    .block12_train_mispredicted(block12_train_mispredicted),
    .block12_train_taken(block12_train_taken),
    .block12_train_history_hi(block12_train_history_hi),
    .block13_data_hi(block13_data_hi),
    .block16_in(block16_in),
    .block16_state_hi(block16_state_hi),
    .block18_a(block18_a),
    .block18_c(block18_c),
    .block21_x3(block21_x3),
    .block21_x1(block21_x1),
    .block22_a_hi(block22_a_hi),
    .block22_b_hi(block22_b_hi),
    .block22_c_hi(block22_c_hi),
    .block22_d(block22_d),
    .block24_c(block24_c),
    .block24_d(block24_d),
    .block25_data_hi(block25_data_hi),
    .block26_mode(block26_mode),
    .block26_fan_on(block26_fan_on),
    .block27_sel_hi(block27_sel_hi),
    .block27_data0(block27_data0),
    .block27_data1_hi(block27_data1_hi),
    .block27_data2_hi(block27_data2_hi),
    .block27_data4_hi(block27_data4_hi),
    .block27_data5(block27_data5),
    .block28_a(block28_a),
    .block30_d_hi(block30_d_hi),
    .block32_a(block32_a),
    .block32_b_hi(block32_b_hi),
    .block33_a_hi(block33_a_hi),
    .block33_b_hi(block33_b_hi),
    .block33_c_hi(block33_c_hi),
    .block33_d_hi(block33_d_hi),
    .block33_e_hi(block33_e_hi),
    .block33_f(block33_f),
    .block33_g_hi(block33_g_hi),
    .block33_h_hi(block33_h_hi),
    .block34_in_hi(block34_in_hi),
    .block35_in_hi(block35_in_hi),
    .block37_a_hi(block37_a_hi),
    .block39_in_hi(block39_in_hi),
    .block38_aaah(block38_aaah),
    .block40_walk_left(block40_walk_left),
    .block40_walk_right(block40_walk_right),
    .block40_aaah(block40_aaah)
  );

  initial begin
    reset = 1;
    block1_x = 0;
    block1_y = 0;
    block3_b = 0;
    block4_in_hi = 0;
    block6_in_hi = 0;
    block8_c = 0;
    block10_in_hi = 0;
    block11_a = 0;
    block11_b = 0;
    block11_c = 0;
    block12_train_mispredicted = 0;
    block12_train_taken = 0;
    block12_train_history_hi = 0;
    block13_data_hi = 0;
    block16_in = 0;
    block16_state_hi = 0;
    block18_a = 0;
    block18_c = 0;
    block21_x3 = 0;
    block21_x1 = 0;
    block22_a_hi = 0;
    block22_b_hi = 0;
    block22_c_hi = 0;
    block22_d = 0;
    block24_c = 0;
    block24_d = 0;
    block25_data_hi = 0;
    block26_mode = 0;
    block26_fan_on = 0;
    block27_sel_hi = 0;
    block27_data0 = 0;
    block27_data1_hi = 0;
    block27_data2_hi = 0;
    block27_data4_hi = 0;
    block27_data5 = 0;
    block28_a = 0;
    block30_d_hi = 0;
    block32_a = 0;
    block32_b_hi = 0;
    block33_a_hi = 0;
    block33_b_hi = 0;
    block33_c_hi = 0;
    block33_d_hi = 0;
    block33_e_hi = 0;
    block33_f = 0;
    block33_g_hi = 0;
    block33_h_hi = 0;
    block34_in_hi = 0;
    block35_in_hi = 0;
    block37_a_hi = 0;
    block39_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_x = $random;
      block1_y = $random;
      block3_b = $random;
      block4_in_hi = $random;
      block6_in_hi = {$random, $random, $random};
      block8_c = $random;
      block10_in_hi = $random;
      block11_a = $random;
      block11_b = $random;
      block11_c = $random;
      block12_train_mispredicted = $random;
      block12_train_taken = $random;
      block12_train_history_hi = $random;
      block13_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block16_in = $random;
      block16_state_hi = $random;
      block18_a = $random;
      block18_c = $random;
      block21_x3 = $random;
      block21_x1 = $random;
      block22_a_hi = $random;
      block22_b_hi = $random;
      block22_c_hi = $random;
      block22_d = $random;
      block24_c = $random;
      block24_d = $random;
      block25_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block26_mode = $random;
      block26_fan_on = $random;
      block27_sel_hi = $random;
      block27_data0 = $random;
      block27_data1_hi = $random;
      block27_data2_hi = $random;
      block27_data4_hi = $random;
      block27_data5 = $random;
      block28_a = $random;
      block30_d_hi = $random;
      block32_a = $random;
      block32_b_hi = $random;
      block33_a_hi = $random;
      block33_b_hi = $random;
      block33_c_hi = $random;
      block33_d_hi = $random;
      block33_e_hi = $random;
      block33_f = $random;
      block33_g_hi = $random;
      block33_h_hi = $random;
      block34_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block35_in_hi = $random;
      block37_a_hi = $random;
      block39_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block38_aaah}, {3'b0, block40_walk_left}, {3'b0, block40_walk_right}, {3'b0, block40_aaah}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_x=%h, block1_y=%h, block3_b=%h, block4_in_hi=%h, block6_in_hi=%h, block8_c=%h, block10_in_hi=%h, block11_a=%h, block11_b=%h, block11_c=%h, block12_train_mispredicted=%h, block12_train_taken=%h, block12_train_history_hi=%h, block13_data_hi=%h, block16_in=%h, block16_state_hi=%h, block18_a=%h, block18_c=%h, block21_x3=%h, block21_x1=%h, block22_a_hi=%h, block22_b_hi=%h, block22_c_hi=%h, block22_d=%h, block24_c=%h, block24_d=%h, block25_data_hi=%h, block26_mode=%h, block26_fan_on=%h, block27_sel_hi=%h, block27_data0=%h, block27_data1_hi=%h, block27_data2_hi=%h, block27_data4_hi=%h, block27_data5=%h, block28_a=%h, block30_d_hi=%h, block32_a=%h, block32_b_hi=%h, block33_a_hi=%h, block33_b_hi=%h, block33_c_hi=%h, block33_d_hi=%h, block33_e_hi=%h, block33_f=%h, block33_g_hi=%h, block33_h_hi=%h, block34_in_hi=%h, block35_in_hi=%h, block37_a_hi=%h, block39_in_hi=%h. Got block38_aaah=%h, block40_walk_left=%h, block40_walk_right=%h, block40_aaah=%h. Expected block38_aaah=%h, block40_walk_left=%h, block40_walk_right=%h, block40_aaah=%h.", $time, reset, block1_x, block1_y, block3_b, block4_in_hi, block6_in_hi, block8_c, block10_in_hi, block11_a, block11_b, block11_c, block12_train_mispredicted, block12_train_taken, block12_train_history_hi, block13_data_hi, block16_in, block16_state_hi, block18_a, block18_c, block21_x3, block21_x1, block22_a_hi, block22_b_hi, block22_c_hi, block22_d, block24_c, block24_d, block25_data_hi, block26_mode, block26_fan_on, block27_sel_hi, block27_data0, block27_data1_hi, block27_data2_hi, block27_data4_hi, block27_data5, block28_a, block30_d_hi, block32_a, block32_b_hi, block33_a_hi, block33_b_hi, block33_c_hi, block33_d_hi, block33_e_hi, block33_f, block33_g_hi, block33_h_hi, block34_in_hi, block35_in_hi, block37_a_hi, block39_in_hi, block38_aaah, block40_walk_left, block40_walk_right, block40_aaah, exp_now[12], exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[12] !== (exp_now[12] ^ block38_aaah ^ exp_now[12])) begin
      if (errors_block38_aaah == 0) errortime_block38_aaah = $time;
      errors_block38_aaah++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block40_walk_left ^ exp_now[8])) begin
      if (errors_block40_walk_left == 0) errortime_block40_walk_left = $time;
      errors_block40_walk_left++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block40_walk_right ^ exp_now[4])) begin
      if (errors_block40_walk_right == 0) errortime_block40_walk_right = $time;
      errors_block40_walk_right++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block40_aaah ^ exp_now[0])) begin
      if (errors_block40_aaah == 0) errortime_block40_aaah = $time;
      errors_block40_aaah++;
    end
    clocks++;
  end

  final begin
    if (errors_block38_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block38_aaah", errors_block38_aaah, errortime_block38_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block38_aaah");
    if (errors_block40_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block40_walk_left", errors_block40_walk_left, errortime_block40_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block40_walk_left");
    if (errors_block40_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block40_walk_right", errors_block40_walk_right, errortime_block40_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block40_walk_right");
    if (errors_block40_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block40_aaah", errors_block40_aaah, errortime_block40_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block40_aaah");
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
