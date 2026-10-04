`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [7:0] block1_in;
  logic [28:0] block2_in_hi;
  logic block3_load;
  logic [479:0] block3_data_hi;
  logic [7:0] block4_b;
  logic [4:0] block4_c_hi;
  logic block5_x2;
  logic block7_in1;
  logic block7_in2;
  logic [2:0] block8_in_hi;
  logic block9_a_hi;
  logic [2:0] block9_b;
  logic [1:0] block10_sel_hi;
  logic [3:0] block10_data0;
  logic block10_data1_hi;
  logic [2:0] block10_data3_hi;
  logic [3:0] block10_data5;
  logic [3:0] block11_in_hi;
  logic block13_b;
  logic block14_A_hi;
  logic [1:0] block15_a_hi;
  logic block17_a;
  logic block17_c;
  logic block17_d;
  logic block18_c;
  logic block21_state_hi;
  logic [253:0] block22_in_hi;
  logic block23_bump_left;
  logic block23_ground;
  logic block23_dig;
  logic block24_train_mispredicted;
  logic [30:0] block24_train_history_hi;
  logic [2:0] block28_x_hi;
  logic [1:0] block29_in_hi;
  logic block30_a;
  logic block30_b;
  logic block30_c;
  logic [3:0] block31_code_hi;
  logic [95:0] block32_in_hi;
  logic [1022:0] block33_in_hi;
  logic [7:0] block33_sel;
  logic block34_a;
  logic block34_b;
  logic block35_p1b;
  logic block35_p1d;
  logic block35_p1e;
  logic [6:0] block36_in_hi;
  logic block37_mode;
  logic block37_fan_on;
  logic block38_a;
  logic [510:0] block39_data_hi;
  logic [6:0] block40_d_hi;
  logic [6:0] block41_a_hi;
  logic [98:0] block43_in_hi;
  logic [15:0] block44_a;
  logic [15:0] block44_b;
  logic [14:0] block44_d_hi;
  logic [15:0] block44_f;
  logic [14:0] block44_g_hi;
  logic [14:0] block44_i_hi;
  logic [2:0] block44_sel_hi;
  logic [6:0] block47_d_hi;
  logic block48_d;
  wire block42_out_always_comb;
  wire block45_out_or;
  wire block46_out_alwaysblock;
  wire [7:0] block47_q;
  wire block48_out;
  wire block48_out_n;

  // expected outputs {block42_out_always_comb, block45_out_or, block46_out_alwaysblock, block47_q, block48_out, block48_out_n}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [27:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [27:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block42_out_always_comb = 0, errortime_block42_out_always_comb = 0;
  int errors_block45_out_or = 0, errortime_block45_out_or = 0;
  int errors_block46_out_alwaysblock = 0, errortime_block46_out_alwaysblock = 0;
  int errors_block47_q = 0, errortime_block47_q = 0;
  int errors_block48_out = 0, errortime_block48_out = 0;
  int errors_block48_out_n = 0, errortime_block48_out_n = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_in_hi(block2_in_hi),
    .block3_load(block3_load),
    .block3_data_hi(block3_data_hi),
    .block4_b(block4_b),
    .block4_c_hi(block4_c_hi),
    .block5_x2(block5_x2),
    .block7_in1(block7_in1),
    .block7_in2(block7_in2),
    .block8_in_hi(block8_in_hi),
    .block9_a_hi(block9_a_hi),
    .block9_b(block9_b),
    .block10_sel_hi(block10_sel_hi),
    .block10_data0(block10_data0),
    .block10_data1_hi(block10_data1_hi),
    .block10_data3_hi(block10_data3_hi),
    .block10_data5(block10_data5),
    .block11_in_hi(block11_in_hi),
    .block13_b(block13_b),
    .block14_A_hi(block14_A_hi),
    .block15_a_hi(block15_a_hi),
    .block17_a(block17_a),
    .block17_c(block17_c),
    .block17_d(block17_d),
    .block18_c(block18_c),
    .block21_state_hi(block21_state_hi),
    .block22_in_hi(block22_in_hi),
    .block23_bump_left(block23_bump_left),
    .block23_ground(block23_ground),
    .block23_dig(block23_dig),
    .block24_train_mispredicted(block24_train_mispredicted),
    .block24_train_history_hi(block24_train_history_hi),
    .block28_x_hi(block28_x_hi),
    .block29_in_hi(block29_in_hi),
    .block30_a(block30_a),
    .block30_b(block30_b),
    .block30_c(block30_c),
    .block31_code_hi(block31_code_hi),
    .block32_in_hi(block32_in_hi),
    .block33_in_hi(block33_in_hi),
    .block33_sel(block33_sel),
    .block34_a(block34_a),
    .block34_b(block34_b),
    .block35_p1b(block35_p1b),
    .block35_p1d(block35_p1d),
    .block35_p1e(block35_p1e),
    .block36_in_hi(block36_in_hi),
    .block37_mode(block37_mode),
    .block37_fan_on(block37_fan_on),
    .block38_a(block38_a),
    .block39_data_hi(block39_data_hi),
    .block40_d_hi(block40_d_hi),
    .block41_a_hi(block41_a_hi),
    .block43_in_hi(block43_in_hi),
    .block44_a(block44_a),
    .block44_b(block44_b),
    .block44_d_hi(block44_d_hi),
    .block44_f(block44_f),
    .block44_g_hi(block44_g_hi),
    .block44_i_hi(block44_i_hi),
    .block44_sel_hi(block44_sel_hi),
    .block47_d_hi(block47_d_hi),
    .block48_d(block48_d),
    .block42_out_always_comb(block42_out_always_comb),
    .block45_out_or(block45_out_or),
    .block46_out_alwaysblock(block46_out_alwaysblock),
    .block47_q(block47_q),
    .block48_out(block48_out),
    .block48_out_n(block48_out_n)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_in_hi = 0;
    block3_load = 0;
    block3_data_hi = 0;
    block4_b = 0;
    block4_c_hi = 0;
    block5_x2 = 0;
    block7_in1 = 0;
    block7_in2 = 0;
    block8_in_hi = 0;
    block9_a_hi = 0;
    block9_b = 0;
    block10_sel_hi = 0;
    block10_data0 = 0;
    block10_data1_hi = 0;
    block10_data3_hi = 0;
    block10_data5 = 0;
    block11_in_hi = 0;
    block13_b = 0;
    block14_A_hi = 0;
    block15_a_hi = 0;
    block17_a = 0;
    block17_c = 0;
    block17_d = 0;
    block18_c = 0;
    block21_state_hi = 0;
    block22_in_hi = 0;
    block23_bump_left = 0;
    block23_ground = 0;
    block23_dig = 0;
    block24_train_mispredicted = 0;
    block24_train_history_hi = 0;
    block28_x_hi = 0;
    block29_in_hi = 0;
    block30_a = 0;
    block30_b = 0;
    block30_c = 0;
    block31_code_hi = 0;
    block32_in_hi = 0;
    block33_in_hi = 0;
    block33_sel = 0;
    block34_a = 0;
    block34_b = 0;
    block35_p1b = 0;
    block35_p1d = 0;
    block35_p1e = 0;
    block36_in_hi = 0;
    block37_mode = 0;
    block37_fan_on = 0;
    block38_a = 0;
    block39_data_hi = 0;
    block40_d_hi = 0;
    block41_a_hi = 0;
    block43_in_hi = 0;
    block44_a = 0;
    block44_b = 0;
    block44_d_hi = 0;
    block44_f = 0;
    block44_g_hi = 0;
    block44_i_hi = 0;
    block44_sel_hi = 0;
    block47_d_hi = 0;
    block48_d = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_in_hi = $random;
      block3_load = $random;
      block3_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block4_b = $random;
      block4_c_hi = $random;
      block5_x2 = $random;
      block7_in1 = $random;
      block7_in2 = $random;
      block8_in_hi = $random;
      block9_a_hi = $random;
      block9_b = $random;
      block10_sel_hi = $random;
      block10_data0 = $random;
      block10_data1_hi = $random;
      block10_data3_hi = $random;
      block10_data5 = $random;
      block11_in_hi = $random;
      block13_b = $random;
      block14_A_hi = $random;
      block15_a_hi = $random;
      block17_a = $random;
      block17_c = $random;
      block17_d = $random;
      block18_c = $random;
      block21_state_hi = $random;
      block22_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block23_bump_left = $random;
      block23_ground = $random;
      block23_dig = $random;
      block24_train_mispredicted = $random;
      block24_train_history_hi = $random;
      block28_x_hi = $random;
      block29_in_hi = $random;
      block30_a = $random;
      block30_b = $random;
      block30_c = $random;
      block31_code_hi = $random;
      block32_in_hi = {$random, $random, $random};
      block33_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block33_sel = $random;
      block34_a = $random;
      block34_b = $random;
      block35_p1b = $random;
      block35_p1d = $random;
      block35_p1e = $random;
      block36_in_hi = $random;
      block37_mode = $random;
      block37_fan_on = $random;
      block38_a = $random;
      block39_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block40_d_hi = $random;
      block41_a_hi = $random;
      block43_in_hi = {$random, $random, $random, $random};
      block44_a = $random;
      block44_b = $random;
      block44_d_hi = $random;
      block44_f = $random;
      block44_g_hi = $random;
      block44_i_hi = $random;
      block44_sel_hi = $random;
      block47_d_hi = $random;
      block48_d = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block42_out_always_comb}, {3'b0, block45_out_or}, {3'b0, block46_out_alwaysblock}, block47_q, {3'b0, block48_out}, {3'b0, block48_out_n}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block2_in_hi=%h, block3_load=%h, block3_data_hi=%h, block4_b=%h, block4_c_hi=%h, block5_x2=%h, block7_in1=%h, block7_in2=%h, block8_in_hi=%h, block9_a_hi=%h, block9_b=%h, block10_sel_hi=%h, block10_data0=%h, block10_data1_hi=%h, block10_data3_hi=%h, block10_data5=%h, block11_in_hi=%h, block13_b=%h, block14_A_hi=%h, block15_a_hi=%h, block17_a=%h, block17_c=%h, block17_d=%h, block18_c=%h, block21_state_hi=%h, block22_in_hi=%h, block23_bump_left=%h, block23_ground=%h, block23_dig=%h, block24_train_mispredicted=%h, block24_train_history_hi=%h, block28_x_hi=%h, block29_in_hi=%h, block30_a=%h, block30_b=%h, block30_c=%h, block31_code_hi=%h, block32_in_hi=%h, block33_in_hi=%h, block33_sel=%h, block34_a=%h, block34_b=%h, block35_p1b=%h, block35_p1d=%h, block35_p1e=%h, block36_in_hi=%h, block37_mode=%h, block37_fan_on=%h, block38_a=%h, block39_data_hi=%h, block40_d_hi=%h, block41_a_hi=%h, block43_in_hi=%h, block44_a=%h, block44_b=%h, block44_d_hi=%h, block44_f=%h, block44_g_hi=%h, block44_i_hi=%h, block44_sel_hi=%h, block47_d_hi=%h, block48_d=%h. Got block42_out_always_comb=%h, block45_out_or=%h, block46_out_alwaysblock=%h, block47_q=%h, block48_out=%h, block48_out_n=%h. Expected block42_out_always_comb=%h, block45_out_or=%h, block46_out_alwaysblock=%h, block47_q=%h, block48_out=%h, block48_out_n=%h.", $time, reset, block1_in, block2_in_hi, block3_load, block3_data_hi, block4_b, block4_c_hi, block5_x2, block7_in1, block7_in2, block8_in_hi, block9_a_hi, block9_b, block10_sel_hi, block10_data0, block10_data1_hi, block10_data3_hi, block10_data5, block11_in_hi, block13_b, block14_A_hi, block15_a_hi, block17_a, block17_c, block17_d, block18_c, block21_state_hi, block22_in_hi, block23_bump_left, block23_ground, block23_dig, block24_train_mispredicted, block24_train_history_hi, block28_x_hi, block29_in_hi, block30_a, block30_b, block30_c, block31_code_hi, block32_in_hi, block33_in_hi, block33_sel, block34_a, block34_b, block35_p1b, block35_p1d, block35_p1e, block36_in_hi, block37_mode, block37_fan_on, block38_a, block39_data_hi, block40_d_hi, block41_a_hi, block43_in_hi, block44_a, block44_b, block44_d_hi, block44_f, block44_g_hi, block44_i_hi, block44_sel_hi, block47_d_hi, block48_d, block42_out_always_comb, block45_out_or, block46_out_alwaysblock, block47_q, block48_out, block48_out_n, exp_now[24], exp_now[20], exp_now[16], exp_now[15:8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[24] !== (exp_now[24] ^ block42_out_always_comb ^ exp_now[24])) begin
      if (errors_block42_out_always_comb == 0) errortime_block42_out_always_comb = $time;
      errors_block42_out_always_comb++;
    end
    if (exp_now[20] !== (exp_now[20] ^ block45_out_or ^ exp_now[20])) begin
      if (errors_block45_out_or == 0) errortime_block45_out_or = $time;
      errors_block45_out_or++;
    end
    if (exp_now[16] !== (exp_now[16] ^ block46_out_alwaysblock ^ exp_now[16])) begin
      if (errors_block46_out_alwaysblock == 0) errortime_block46_out_alwaysblock = $time;
      errors_block46_out_alwaysblock++;
    end
    if (exp_now[15:8] !== (exp_now[15:8] ^ block47_q ^ exp_now[15:8])) begin
      if (errors_block47_q == 0) errortime_block47_q = $time;
      errors_block47_q++;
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
    if (errors_block42_out_always_comb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block42_out_always_comb", errors_block42_out_always_comb, errortime_block42_out_always_comb);
    else $display("Hint: Output '%s' has no mismatches.", "block42_out_always_comb");
    if (errors_block45_out_or) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block45_out_or", errors_block45_out_or, errortime_block45_out_or);
    else $display("Hint: Output '%s' has no mismatches.", "block45_out_or");
    if (errors_block46_out_alwaysblock) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block46_out_alwaysblock", errors_block46_out_alwaysblock, errortime_block46_out_alwaysblock);
    else $display("Hint: Output '%s' has no mismatches.", "block46_out_alwaysblock");
    if (errors_block47_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block47_q", errors_block47_q, errortime_block47_q);
    else $display("Hint: Output '%s' has no mismatches.", "block47_q");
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
