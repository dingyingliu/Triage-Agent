`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_mode;
  logic block1_too_cold;
  logic block1_too_hot;
  logic block1_fan_on;
  logic [30:0] block2_in_hi;
  logic [6:0] block5_in_hi;
  logic [6:0] block6_d_hi;
  logic block11_train_mispredicted;
  logic [67:0] block12_in_hi;
  logic [98:0] block13_in_hi;
  logic block15_in2;
  logic block16_state_hi;
  logic [509:0] block17_data_hi;
  logic [6:0] block18_b_hi;
  logic block19_b;
  logic block20_ground;
  logic block20_dig;
  logic block21_b;
  logic [98:0] block22_in_hi;
  logic [1:0] block23_sel_hi;
  logic [2:0] block23_data0_hi;
  logic [3:0] block23_data1;
  logic [2:0] block23_data2_hi;
  logic [3:0] block23_data3;
  logic [2:0] block23_data4_hi;
  logic [3:0] block23_data5;
  logic block24_bump_left;
  logic block24_bump_right;
  logic block24_ground;
  logic block26_bump_left;
  logic [1:0] block28_a_hi;
  logic [14:0] block29_a_hi;
  logic [15:0] block29_b;
  logic [15:0] block29_c;
  logic [15:0] block29_d;
  logic [14:0] block29_e_hi;
  logic [14:0] block29_f_hi;
  logic [14:0] block29_g_hi;
  logic [14:0] block29_h_hi;
  logic [2:0] block29_sel_hi;
  logic [1022:0] block30_in_hi;
  logic [7:0] block30_sel;
  logic block31_a;
  logic block31_b;
  logic block31_c;
  logic block32_load;
  logic [510:0] block32_data_hi;
  logic [6:0] block33_d_hi;
  logic block34_a;
  logic [6:0] block36_a_hi;
  logic [6:0] block36_b_hi;
  logic [5:0] block36_c_hi;
  logic [6:0] block36_d_hi;
  logic block37_p2a;
  logic block37_p2c;
  logic block38_bump_left;
  logic block38_ground;
  logic [253:0] block39_in_hi;
  logic [2:0] block40_in_hi;
  logic block41_a;
  logic block41_d;
  logic [6:0] block42_d_hi;
  logic block45_b;
  logic block45_e;
  logic [6:0] block46_in_hi;
  logic block48_b;
  logic block48_c;
  wire [24:0] block45_out;
  wire block48_q;

  // expected outputs {block45_out, block48_q}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [31:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [31:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block45_out = 0, errortime_block45_out = 0;
  int errors_block48_q = 0, errortime_block48_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_mode(block1_mode),
    .block1_too_cold(block1_too_cold),
    .block1_too_hot(block1_too_hot),
    .block1_fan_on(block1_fan_on),
    .block2_in_hi(block2_in_hi),
    .block5_in_hi(block5_in_hi),
    .block6_d_hi(block6_d_hi),
    .block11_train_mispredicted(block11_train_mispredicted),
    .block12_in_hi(block12_in_hi),
    .block13_in_hi(block13_in_hi),
    .block15_in2(block15_in2),
    .block16_state_hi(block16_state_hi),
    .block17_data_hi(block17_data_hi),
    .block18_b_hi(block18_b_hi),
    .block19_b(block19_b),
    .block20_ground(block20_ground),
    .block20_dig(block20_dig),
    .block21_b(block21_b),
    .block22_in_hi(block22_in_hi),
    .block23_sel_hi(block23_sel_hi),
    .block23_data0_hi(block23_data0_hi),
    .block23_data1(block23_data1),
    .block23_data2_hi(block23_data2_hi),
    .block23_data3(block23_data3),
    .block23_data4_hi(block23_data4_hi),
    .block23_data5(block23_data5),
    .block24_bump_left(block24_bump_left),
    .block24_bump_right(block24_bump_right),
    .block24_ground(block24_ground),
    .block26_bump_left(block26_bump_left),
    .block28_a_hi(block28_a_hi),
    .block29_a_hi(block29_a_hi),
    .block29_b(block29_b),
    .block29_c(block29_c),
    .block29_d(block29_d),
    .block29_e_hi(block29_e_hi),
    .block29_f_hi(block29_f_hi),
    .block29_g_hi(block29_g_hi),
    .block29_h_hi(block29_h_hi),
    .block29_sel_hi(block29_sel_hi),
    .block30_in_hi(block30_in_hi),
    .block30_sel(block30_sel),
    .block31_a(block31_a),
    .block31_b(block31_b),
    .block31_c(block31_c),
    .block32_load(block32_load),
    .block32_data_hi(block32_data_hi),
    .block33_d_hi(block33_d_hi),
    .block34_a(block34_a),
    .block36_a_hi(block36_a_hi),
    .block36_b_hi(block36_b_hi),
    .block36_c_hi(block36_c_hi),
    .block36_d_hi(block36_d_hi),
    .block37_p2a(block37_p2a),
    .block37_p2c(block37_p2c),
    .block38_bump_left(block38_bump_left),
    .block38_ground(block38_ground),
    .block39_in_hi(block39_in_hi),
    .block40_in_hi(block40_in_hi),
    .block41_a(block41_a),
    .block41_d(block41_d),
    .block42_d_hi(block42_d_hi),
    .block45_b(block45_b),
    .block45_e(block45_e),
    .block46_in_hi(block46_in_hi),
    .block48_b(block48_b),
    .block48_c(block48_c),
    .block45_out(block45_out),
    .block48_q(block48_q)
  );

  initial begin
    reset = 1;
    block1_mode = 0;
    block1_too_cold = 0;
    block1_too_hot = 0;
    block1_fan_on = 0;
    block2_in_hi = 0;
    block5_in_hi = 0;
    block6_d_hi = 0;
    block11_train_mispredicted = 0;
    block12_in_hi = 0;
    block13_in_hi = 0;
    block15_in2 = 0;
    block16_state_hi = 0;
    block17_data_hi = 0;
    block18_b_hi = 0;
    block19_b = 0;
    block20_ground = 0;
    block20_dig = 0;
    block21_b = 0;
    block22_in_hi = 0;
    block23_sel_hi = 0;
    block23_data0_hi = 0;
    block23_data1 = 0;
    block23_data2_hi = 0;
    block23_data3 = 0;
    block23_data4_hi = 0;
    block23_data5 = 0;
    block24_bump_left = 0;
    block24_bump_right = 0;
    block24_ground = 0;
    block26_bump_left = 0;
    block28_a_hi = 0;
    block29_a_hi = 0;
    block29_b = 0;
    block29_c = 0;
    block29_d = 0;
    block29_e_hi = 0;
    block29_f_hi = 0;
    block29_g_hi = 0;
    block29_h_hi = 0;
    block29_sel_hi = 0;
    block30_in_hi = 0;
    block30_sel = 0;
    block31_a = 0;
    block31_b = 0;
    block31_c = 0;
    block32_load = 0;
    block32_data_hi = 0;
    block33_d_hi = 0;
    block34_a = 0;
    block36_a_hi = 0;
    block36_b_hi = 0;
    block36_c_hi = 0;
    block36_d_hi = 0;
    block37_p2a = 0;
    block37_p2c = 0;
    block38_bump_left = 0;
    block38_ground = 0;
    block39_in_hi = 0;
    block40_in_hi = 0;
    block41_a = 0;
    block41_d = 0;
    block42_d_hi = 0;
    block45_b = 0;
    block45_e = 0;
    block46_in_hi = 0;
    block48_b = 0;
    block48_c = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_mode = $random;
      block1_too_cold = $random;
      block1_too_hot = $random;
      block1_fan_on = $random;
      block2_in_hi = $random;
      block5_in_hi = $random;
      block6_d_hi = $random;
      block11_train_mispredicted = $random;
      block12_in_hi = {$random, $random, $random};
      block13_in_hi = {$random, $random, $random, $random};
      block15_in2 = $random;
      block16_state_hi = $random;
      block17_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block18_b_hi = $random;
      block19_b = $random;
      block20_ground = $random;
      block20_dig = $random;
      block21_b = $random;
      block22_in_hi = {$random, $random, $random, $random};
      block23_sel_hi = $random;
      block23_data0_hi = $random;
      block23_data1 = $random;
      block23_data2_hi = $random;
      block23_data3 = $random;
      block23_data4_hi = $random;
      block23_data5 = $random;
      block24_bump_left = $random;
      block24_bump_right = $random;
      block24_ground = $random;
      block26_bump_left = $random;
      block28_a_hi = $random;
      block29_a_hi = $random;
      block29_b = $random;
      block29_c = $random;
      block29_d = $random;
      block29_e_hi = $random;
      block29_f_hi = $random;
      block29_g_hi = $random;
      block29_h_hi = $random;
      block29_sel_hi = $random;
      block30_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block30_sel = $random;
      block31_a = $random;
      block31_b = $random;
      block31_c = $random;
      block32_load = $random;
      block32_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block33_d_hi = $random;
      block34_a = $random;
      block36_a_hi = $random;
      block36_b_hi = $random;
      block36_c_hi = $random;
      block36_d_hi = $random;
      block37_p2a = $random;
      block37_p2c = $random;
      block38_bump_left = $random;
      block38_ground = $random;
      block39_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block40_in_hi = $random;
      block41_a = $random;
      block41_d = $random;
      block42_d_hi = $random;
      block45_b = $random;
      block45_e = $random;
      block46_in_hi = $random;
      block48_b = $random;
      block48_c = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block45_out}, {3'b0, block48_q}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_mode=%h, block1_too_cold=%h, block1_too_hot=%h, block1_fan_on=%h, block2_in_hi=%h, block5_in_hi=%h, block6_d_hi=%h, block11_train_mispredicted=%h, block12_in_hi=%h, block13_in_hi=%h, block15_in2=%h, block16_state_hi=%h, block17_data_hi=%h, block18_b_hi=%h, block19_b=%h, block20_ground=%h, block20_dig=%h, block21_b=%h, block22_in_hi=%h, block23_sel_hi=%h, block23_data0_hi=%h, block23_data1=%h, block23_data2_hi=%h, block23_data3=%h, block23_data4_hi=%h, block23_data5=%h, block24_bump_left=%h, block24_bump_right=%h, block24_ground=%h, block26_bump_left=%h, block28_a_hi=%h, block29_a_hi=%h, block29_b=%h, block29_c=%h, block29_d=%h, block29_e_hi=%h, block29_f_hi=%h, block29_g_hi=%h, block29_h_hi=%h, block29_sel_hi=%h, block30_in_hi=%h, block30_sel=%h, block31_a=%h, block31_b=%h, block31_c=%h, block32_load=%h, block32_data_hi=%h, block33_d_hi=%h, block34_a=%h, block36_a_hi=%h, block36_b_hi=%h, block36_c_hi=%h, block36_d_hi=%h, block37_p2a=%h, block37_p2c=%h, block38_bump_left=%h, block38_ground=%h, block39_in_hi=%h, block40_in_hi=%h, block41_a=%h, block41_d=%h, block42_d_hi=%h, block45_b=%h, block45_e=%h, block46_in_hi=%h, block48_b=%h, block48_c=%h. Got block45_out=%h, block48_q=%h. Expected block45_out=%h, block48_q=%h.", $time, reset, block1_mode, block1_too_cold, block1_too_hot, block1_fan_on, block2_in_hi, block5_in_hi, block6_d_hi, block11_train_mispredicted, block12_in_hi, block13_in_hi, block15_in2, block16_state_hi, block17_data_hi, block18_b_hi, block19_b, block20_ground, block20_dig, block21_b, block22_in_hi, block23_sel_hi, block23_data0_hi, block23_data1, block23_data2_hi, block23_data3, block23_data4_hi, block23_data5, block24_bump_left, block24_bump_right, block24_ground, block26_bump_left, block28_a_hi, block29_a_hi, block29_b, block29_c, block29_d, block29_e_hi, block29_f_hi, block29_g_hi, block29_h_hi, block29_sel_hi, block30_in_hi, block30_sel, block31_a, block31_b, block31_c, block32_load, block32_data_hi, block33_d_hi, block34_a, block36_a_hi, block36_b_hi, block36_c_hi, block36_d_hi, block37_p2a, block37_p2c, block38_bump_left, block38_ground, block39_in_hi, block40_in_hi, block41_a, block41_d, block42_d_hi, block45_b, block45_e, block46_in_hi, block48_b, block48_c, block45_out, block48_q, exp_now[28:4], exp_now[0]);
      end
    end
    if (exp_now[28:4] !== (exp_now[28:4] ^ block45_out ^ exp_now[28:4])) begin
      if (errors_block45_out == 0) errortime_block45_out = $time;
      errors_block45_out++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block48_q ^ exp_now[0])) begin
      if (errors_block48_q == 0) errortime_block48_q = $time;
      errors_block48_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block45_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block45_out", errors_block45_out, errortime_block45_out);
    else $display("Hint: Output '%s' has no mismatches.", "block45_out");
    if (errors_block48_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block48_q", errors_block48_q, errortime_block48_q);
    else $display("Hint: Output '%s' has no mismatches.", "block48_q");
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
