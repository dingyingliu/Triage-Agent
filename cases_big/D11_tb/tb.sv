`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [3:0] block1_x;
  logic [1:0] block2_sel_hi;
  logic [2:0] block2_data0_hi;
  logic [2:0] block2_data1_hi;
  logic [2:0] block2_data2_hi;
  logic [2:0] block2_data3_hi;
  logic [2:0] block2_data4_hi;
  logic [2:0] block2_data5_hi;
  logic block3_b;
  logic block3_c;
  logic [1:0] block4_in_hi;
  logic block5_a;
  logic block6_predict_taken;
  logic block6_train_mispredicted;
  logic block6_train_taken;
  logic [30:0] block6_train_history_hi;
  logic [6:0] block8_a_hi;
  logic [5:0] block8_b_hi;
  logic [6:0] block9_in_hi;
  logic [1:0] block10_state;
  logic [1022:0] block14_in_hi;
  logic [6:0] block14_sel_hi;
  logic [95:0] block15_in_hi;
  logic block16_bump_left;
  logic [6:0] block18_a_hi;
  logic [7:0] block18_b;
  logic [3:0] block18_c_hi;
  logic [6:0] block18_d_hi;
  logic block19_a;
  logic [14:0] block20_a_hi;
  logic [14:0] block20_b_hi;
  logic [15:0] block20_c;
  logic [15:0] block20_d;
  logic [14:0] block20_e_hi;
  logic [15:0] block20_f;
  logic [15:0] block20_g;
  logic [14:0] block20_h_hi;
  logic [14:0] block20_i_hi;
  logic [2:0] block20_sel_hi;
  logic [6:0] block21_d_hi;
  logic block22_x3;
  logic [510:0] block23_data_hi;
  logic block24_b;
  logic [1:0] block25_a_hi;
  logic [2:0] block25_b;
  logic [4:0] block26_d_hi;
  logic [6:0] block27_code_hi;
  logic block28_load;
  logic [507:0] block28_data_hi;
  logic [6:0] block30_d_hi;
  logic [2:0] block31_in_hi;
  logic [98:0] block32_in_hi;
  logic block33_too_cold;
  logic [98:0] block34_in_hi;
  logic block36_x;
  wire block29_out_assign;
  wire block31_out_xor;
  wire block32_out_xor;
  wire block33_heater;
  wire block33_aircon;
  wire block33_fan;
  wire [99:0] block34_out_different;
  wire [31:0] block35_out;
  wire block36_z;

  // expected outputs {block29_out_assign, block31_out_xor, block32_out_xor, block33_heater, block33_aircon, block33_fan, block34_out_different, block35_out, block36_z}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [159:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [159:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block29_out_assign = 0, errortime_block29_out_assign = 0;
  int errors_block31_out_xor = 0, errortime_block31_out_xor = 0;
  int errors_block32_out_xor = 0, errortime_block32_out_xor = 0;
  int errors_block33_heater = 0, errortime_block33_heater = 0;
  int errors_block33_aircon = 0, errortime_block33_aircon = 0;
  int errors_block33_fan = 0, errortime_block33_fan = 0;
  int errors_block34_out_different = 0, errortime_block34_out_different = 0;
  int errors_block35_out = 0, errortime_block35_out = 0;
  int errors_block36_z = 0, errortime_block36_z = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_x(block1_x),
    .block2_sel_hi(block2_sel_hi),
    .block2_data0_hi(block2_data0_hi),
    .block2_data1_hi(block2_data1_hi),
    .block2_data2_hi(block2_data2_hi),
    .block2_data3_hi(block2_data3_hi),
    .block2_data4_hi(block2_data4_hi),
    .block2_data5_hi(block2_data5_hi),
    .block3_b(block3_b),
    .block3_c(block3_c),
    .block4_in_hi(block4_in_hi),
    .block5_a(block5_a),
    .block6_predict_taken(block6_predict_taken),
    .block6_train_mispredicted(block6_train_mispredicted),
    .block6_train_taken(block6_train_taken),
    .block6_train_history_hi(block6_train_history_hi),
    .block8_a_hi(block8_a_hi),
    .block8_b_hi(block8_b_hi),
    .block9_in_hi(block9_in_hi),
    .block10_state(block10_state),
    .block14_in_hi(block14_in_hi),
    .block14_sel_hi(block14_sel_hi),
    .block15_in_hi(block15_in_hi),
    .block16_bump_left(block16_bump_left),
    .block18_a_hi(block18_a_hi),
    .block18_b(block18_b),
    .block18_c_hi(block18_c_hi),
    .block18_d_hi(block18_d_hi),
    .block19_a(block19_a),
    .block20_a_hi(block20_a_hi),
    .block20_b_hi(block20_b_hi),
    .block20_c(block20_c),
    .block20_d(block20_d),
    .block20_e_hi(block20_e_hi),
    .block20_f(block20_f),
    .block20_g(block20_g),
    .block20_h_hi(block20_h_hi),
    .block20_i_hi(block20_i_hi),
    .block20_sel_hi(block20_sel_hi),
    .block21_d_hi(block21_d_hi),
    .block22_x3(block22_x3),
    .block23_data_hi(block23_data_hi),
    .block24_b(block24_b),
    .block25_a_hi(block25_a_hi),
    .block25_b(block25_b),
    .block26_d_hi(block26_d_hi),
    .block27_code_hi(block27_code_hi),
    .block28_load(block28_load),
    .block28_data_hi(block28_data_hi),
    .block30_d_hi(block30_d_hi),
    .block31_in_hi(block31_in_hi),
    .block32_in_hi(block32_in_hi),
    .block33_too_cold(block33_too_cold),
    .block34_in_hi(block34_in_hi),
    .block36_x(block36_x),
    .block29_out_assign(block29_out_assign),
    .block31_out_xor(block31_out_xor),
    .block32_out_xor(block32_out_xor),
    .block33_heater(block33_heater),
    .block33_aircon(block33_aircon),
    .block33_fan(block33_fan),
    .block34_out_different(block34_out_different),
    .block35_out(block35_out),
    .block36_z(block36_z)
  );

  initial begin
    reset = 1;
    block1_x = 0;
    block2_sel_hi = 0;
    block2_data0_hi = 0;
    block2_data1_hi = 0;
    block2_data2_hi = 0;
    block2_data3_hi = 0;
    block2_data4_hi = 0;
    block2_data5_hi = 0;
    block3_b = 0;
    block3_c = 0;
    block4_in_hi = 0;
    block5_a = 0;
    block6_predict_taken = 0;
    block6_train_mispredicted = 0;
    block6_train_taken = 0;
    block6_train_history_hi = 0;
    block8_a_hi = 0;
    block8_b_hi = 0;
    block9_in_hi = 0;
    block10_state = 0;
    block14_in_hi = 0;
    block14_sel_hi = 0;
    block15_in_hi = 0;
    block16_bump_left = 0;
    block18_a_hi = 0;
    block18_b = 0;
    block18_c_hi = 0;
    block18_d_hi = 0;
    block19_a = 0;
    block20_a_hi = 0;
    block20_b_hi = 0;
    block20_c = 0;
    block20_d = 0;
    block20_e_hi = 0;
    block20_f = 0;
    block20_g = 0;
    block20_h_hi = 0;
    block20_i_hi = 0;
    block20_sel_hi = 0;
    block21_d_hi = 0;
    block22_x3 = 0;
    block23_data_hi = 0;
    block24_b = 0;
    block25_a_hi = 0;
    block25_b = 0;
    block26_d_hi = 0;
    block27_code_hi = 0;
    block28_load = 0;
    block28_data_hi = 0;
    block30_d_hi = 0;
    block31_in_hi = 0;
    block32_in_hi = 0;
    block33_too_cold = 0;
    block34_in_hi = 0;
    block36_x = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_x = $random;
      block2_sel_hi = $random;
      block2_data0_hi = $random;
      block2_data1_hi = $random;
      block2_data2_hi = $random;
      block2_data3_hi = $random;
      block2_data4_hi = $random;
      block2_data5_hi = $random;
      block3_b = $random;
      block3_c = $random;
      block4_in_hi = $random;
      block5_a = $random;
      block6_predict_taken = $random;
      block6_train_mispredicted = $random;
      block6_train_taken = $random;
      block6_train_history_hi = $random;
      block8_a_hi = $random;
      block8_b_hi = $random;
      block9_in_hi = $random;
      block10_state = $random;
      block14_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block14_sel_hi = $random;
      block15_in_hi = {$random, $random, $random};
      block16_bump_left = $random;
      block18_a_hi = $random;
      block18_b = $random;
      block18_c_hi = $random;
      block18_d_hi = $random;
      block19_a = $random;
      block20_a_hi = $random;
      block20_b_hi = $random;
      block20_c = $random;
      block20_d = $random;
      block20_e_hi = $random;
      block20_f = $random;
      block20_g = $random;
      block20_h_hi = $random;
      block20_i_hi = $random;
      block20_sel_hi = $random;
      block21_d_hi = $random;
      block22_x3 = $random;
      block23_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block24_b = $random;
      block25_a_hi = $random;
      block25_b = $random;
      block26_d_hi = $random;
      block27_code_hi = $random;
      block28_load = $random;
      block28_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block30_d_hi = $random;
      block31_in_hi = $random;
      block32_in_hi = {$random, $random, $random, $random};
      block33_too_cold = $random;
      block34_in_hi = {$random, $random, $random, $random};
      block36_x = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block29_out_assign}, {3'b0, block31_out_xor}, {3'b0, block32_out_xor}, {3'b0, block33_heater}, {3'b0, block33_aircon}, {3'b0, block33_fan}, block34_out_different, block35_out, {3'b0, block36_z}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_x=%h, block2_sel_hi=%h, block2_data0_hi=%h, block2_data1_hi=%h, block2_data2_hi=%h, block2_data3_hi=%h, block2_data4_hi=%h, block2_data5_hi=%h, block3_b=%h, block3_c=%h, block4_in_hi=%h, block5_a=%h, block6_predict_taken=%h, block6_train_mispredicted=%h, block6_train_taken=%h, block6_train_history_hi=%h, block8_a_hi=%h, block8_b_hi=%h, block9_in_hi=%h, block10_state=%h, block14_in_hi=%h, block14_sel_hi=%h, block15_in_hi=%h, block16_bump_left=%h, block18_a_hi=%h, block18_b=%h, block18_c_hi=%h, block18_d_hi=%h, block19_a=%h, block20_a_hi=%h, block20_b_hi=%h, block20_c=%h, block20_d=%h, block20_e_hi=%h, block20_f=%h, block20_g=%h, block20_h_hi=%h, block20_i_hi=%h, block20_sel_hi=%h, block21_d_hi=%h, block22_x3=%h, block23_data_hi=%h, block24_b=%h, block25_a_hi=%h, block25_b=%h, block26_d_hi=%h, block27_code_hi=%h, block28_load=%h, block28_data_hi=%h, block30_d_hi=%h, block31_in_hi=%h, block32_in_hi=%h, block33_too_cold=%h, block34_in_hi=%h, block36_x=%h. Got block29_out_assign=%h, block31_out_xor=%h, block32_out_xor=%h, block33_heater=%h, block33_aircon=%h, block33_fan=%h, block34_out_different=%h, block35_out=%h, block36_z=%h. Expected block29_out_assign=%h, block31_out_xor=%h, block32_out_xor=%h, block33_heater=%h, block33_aircon=%h, block33_fan=%h, block34_out_different=%h, block35_out=%h, block36_z=%h.", $time, reset, block1_x, block2_sel_hi, block2_data0_hi, block2_data1_hi, block2_data2_hi, block2_data3_hi, block2_data4_hi, block2_data5_hi, block3_b, block3_c, block4_in_hi, block5_a, block6_predict_taken, block6_train_mispredicted, block6_train_taken, block6_train_history_hi, block8_a_hi, block8_b_hi, block9_in_hi, block10_state, block14_in_hi, block14_sel_hi, block15_in_hi, block16_bump_left, block18_a_hi, block18_b, block18_c_hi, block18_d_hi, block19_a, block20_a_hi, block20_b_hi, block20_c, block20_d, block20_e_hi, block20_f, block20_g, block20_h_hi, block20_i_hi, block20_sel_hi, block21_d_hi, block22_x3, block23_data_hi, block24_b, block25_a_hi, block25_b, block26_d_hi, block27_code_hi, block28_load, block28_data_hi, block30_d_hi, block31_in_hi, block32_in_hi, block33_too_cold, block34_in_hi, block36_x, block29_out_assign, block31_out_xor, block32_out_xor, block33_heater, block33_aircon, block33_fan, block34_out_different, block35_out, block36_z, exp_now[156], exp_now[152], exp_now[148], exp_now[144], exp_now[140], exp_now[136], exp_now[135:36], exp_now[35:4], exp_now[0]);
      end
    end
    if (exp_now[156] !== (exp_now[156] ^ block29_out_assign ^ exp_now[156])) begin
      if (errors_block29_out_assign == 0) errortime_block29_out_assign = $time;
      errors_block29_out_assign++;
    end
    if (exp_now[152] !== (exp_now[152] ^ block31_out_xor ^ exp_now[152])) begin
      if (errors_block31_out_xor == 0) errortime_block31_out_xor = $time;
      errors_block31_out_xor++;
    end
    if (exp_now[148] !== (exp_now[148] ^ block32_out_xor ^ exp_now[148])) begin
      if (errors_block32_out_xor == 0) errortime_block32_out_xor = $time;
      errors_block32_out_xor++;
    end
    if (exp_now[144] !== (exp_now[144] ^ block33_heater ^ exp_now[144])) begin
      if (errors_block33_heater == 0) errortime_block33_heater = $time;
      errors_block33_heater++;
    end
    if (exp_now[140] !== (exp_now[140] ^ block33_aircon ^ exp_now[140])) begin
      if (errors_block33_aircon == 0) errortime_block33_aircon = $time;
      errors_block33_aircon++;
    end
    if (exp_now[136] !== (exp_now[136] ^ block33_fan ^ exp_now[136])) begin
      if (errors_block33_fan == 0) errortime_block33_fan = $time;
      errors_block33_fan++;
    end
    if (exp_now[135:36] !== (exp_now[135:36] ^ block34_out_different ^ exp_now[135:36])) begin
      if (errors_block34_out_different == 0) errortime_block34_out_different = $time;
      errors_block34_out_different++;
    end
    if (exp_now[35:4] !== (exp_now[35:4] ^ block35_out ^ exp_now[35:4])) begin
      if (errors_block35_out == 0) errortime_block35_out = $time;
      errors_block35_out++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block36_z ^ exp_now[0])) begin
      if (errors_block36_z == 0) errortime_block36_z = $time;
      errors_block36_z++;
    end
    clocks++;
  end

  final begin
    if (errors_block29_out_assign) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block29_out_assign", errors_block29_out_assign, errortime_block29_out_assign);
    else $display("Hint: Output '%s' has no mismatches.", "block29_out_assign");
    if (errors_block31_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block31_out_xor", errors_block31_out_xor, errortime_block31_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block31_out_xor");
    if (errors_block32_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block32_out_xor", errors_block32_out_xor, errortime_block32_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block32_out_xor");
    if (errors_block33_heater) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block33_heater", errors_block33_heater, errortime_block33_heater);
    else $display("Hint: Output '%s' has no mismatches.", "block33_heater");
    if (errors_block33_aircon) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block33_aircon", errors_block33_aircon, errortime_block33_aircon);
    else $display("Hint: Output '%s' has no mismatches.", "block33_aircon");
    if (errors_block33_fan) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block33_fan", errors_block33_fan, errortime_block33_fan);
    else $display("Hint: Output '%s' has no mismatches.", "block33_fan");
    if (errors_block34_out_different) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block34_out_different", errors_block34_out_different, errortime_block34_out_different);
    else $display("Hint: Output '%s' has no mismatches.", "block34_out_different");
    if (errors_block35_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block35_out", errors_block35_out, errortime_block35_out);
    else $display("Hint: Output '%s' has no mismatches.", "block35_out");
    if (errors_block36_z) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block36_z", errors_block36_z, errortime_block36_z);
    else $display("Hint: Output '%s' has no mismatches.", "block36_z");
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
