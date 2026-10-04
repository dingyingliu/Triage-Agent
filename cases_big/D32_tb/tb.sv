`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [7:0] block1_in;
  logic [253:0] block3_in_hi;
  logic [510:0] block4_data_hi;
  logic [1015:0] block6_in_hi;
  logic [7:0] block6_sel;
  logic [98:0] block11_in_hi;
  logic [7:0] block12_a;
  logic [6:0] block12_b_hi;
  logic [6:0] block12_c_hi;
  logic [7:0] block12_d;
  logic [2:0] block14_in_hi;
  logic [1:0] block15_sel_hi;
  logic [2:0] block15_data0_hi;
  logic [2:0] block15_data1_hi;
  logic [2:0] block15_data2_hi;
  logic [2:0] block15_data3_hi;
  logic [3:0] block15_data4;
  logic [2:0] block21_in_hi;
  logic [13:0] block22_a_hi;
  logic [11:0] block22_b_hi;
  logic [15:0] block22_c;
  logic [14:0] block22_d_hi;
  logic [14:0] block22_e_hi;
  logic [14:0] block22_f_hi;
  logic [15:0] block22_g;
  logic [15:0] block22_h;
  logic [15:0] block22_i;
  logic [2:0] block22_sel_hi;
  logic block23_in3;
  logic [6:0] block24_code_hi;
  logic [6:0] block25_a_hi;
  logic [3:0] block25_b_hi;
  logic block26_p1b;
  logic block26_p1d;
  logic block26_p2c;
  logic [98:0] block27_in_hi;
  logic block28_B_hi;
  logic block29_predict_valid;
  logic [31:0] block29_train_history;
  logic block31_bump_left;
  logic [98:0] block32_in_hi;
  logic block34_load;
  logic [510:0] block34_data_hi;
  logic block36_bump_left;
  wire block31_aaah;
  wire block36_walk_left;
  wire block36_walk_right;

  // expected outputs {block31_aaah, block36_walk_left, block36_walk_right}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [11:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [11:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block31_aaah = 0, errortime_block31_aaah = 0;
  int errors_block36_walk_left = 0, errortime_block36_walk_left = 0;
  int errors_block36_walk_right = 0, errortime_block36_walk_right = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block3_in_hi(block3_in_hi),
    .block4_data_hi(block4_data_hi),
    .block6_in_hi(block6_in_hi),
    .block6_sel(block6_sel),
    .block11_in_hi(block11_in_hi),
    .block12_a(block12_a),
    .block12_b_hi(block12_b_hi),
    .block12_c_hi(block12_c_hi),
    .block12_d(block12_d),
    .block14_in_hi(block14_in_hi),
    .block15_sel_hi(block15_sel_hi),
    .block15_data0_hi(block15_data0_hi),
    .block15_data1_hi(block15_data1_hi),
    .block15_data2_hi(block15_data2_hi),
    .block15_data3_hi(block15_data3_hi),
    .block15_data4(block15_data4),
    .block21_in_hi(block21_in_hi),
    .block22_a_hi(block22_a_hi),
    .block22_b_hi(block22_b_hi),
    .block22_c(block22_c),
    .block22_d_hi(block22_d_hi),
    .block22_e_hi(block22_e_hi),
    .block22_f_hi(block22_f_hi),
    .block22_g(block22_g),
    .block22_h(block22_h),
    .block22_i(block22_i),
    .block22_sel_hi(block22_sel_hi),
    .block23_in3(block23_in3),
    .block24_code_hi(block24_code_hi),
    .block25_a_hi(block25_a_hi),
    .block25_b_hi(block25_b_hi),
    .block26_p1b(block26_p1b),
    .block26_p1d(block26_p1d),
    .block26_p2c(block26_p2c),
    .block27_in_hi(block27_in_hi),
    .block28_B_hi(block28_B_hi),
    .block29_predict_valid(block29_predict_valid),
    .block29_train_history(block29_train_history),
    .block31_bump_left(block31_bump_left),
    .block32_in_hi(block32_in_hi),
    .block34_load(block34_load),
    .block34_data_hi(block34_data_hi),
    .block36_bump_left(block36_bump_left),
    .block31_aaah(block31_aaah),
    .block36_walk_left(block36_walk_left),
    .block36_walk_right(block36_walk_right)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block3_in_hi = 0;
    block4_data_hi = 0;
    block6_in_hi = 0;
    block6_sel = 0;
    block11_in_hi = 0;
    block12_a = 0;
    block12_b_hi = 0;
    block12_c_hi = 0;
    block12_d = 0;
    block14_in_hi = 0;
    block15_sel_hi = 0;
    block15_data0_hi = 0;
    block15_data1_hi = 0;
    block15_data2_hi = 0;
    block15_data3_hi = 0;
    block15_data4 = 0;
    block21_in_hi = 0;
    block22_a_hi = 0;
    block22_b_hi = 0;
    block22_c = 0;
    block22_d_hi = 0;
    block22_e_hi = 0;
    block22_f_hi = 0;
    block22_g = 0;
    block22_h = 0;
    block22_i = 0;
    block22_sel_hi = 0;
    block23_in3 = 0;
    block24_code_hi = 0;
    block25_a_hi = 0;
    block25_b_hi = 0;
    block26_p1b = 0;
    block26_p1d = 0;
    block26_p2c = 0;
    block27_in_hi = 0;
    block28_B_hi = 0;
    block29_predict_valid = 0;
    block29_train_history = 0;
    block31_bump_left = 0;
    block32_in_hi = 0;
    block34_load = 0;
    block34_data_hi = 0;
    block36_bump_left = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block3_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block4_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block6_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block6_sel = $random;
      block11_in_hi = {$random, $random, $random, $random};
      block12_a = $random;
      block12_b_hi = $random;
      block12_c_hi = $random;
      block12_d = $random;
      block14_in_hi = $random;
      block15_sel_hi = $random;
      block15_data0_hi = $random;
      block15_data1_hi = $random;
      block15_data2_hi = $random;
      block15_data3_hi = $random;
      block15_data4 = $random;
      block21_in_hi = $random;
      block22_a_hi = $random;
      block22_b_hi = $random;
      block22_c = $random;
      block22_d_hi = $random;
      block22_e_hi = $random;
      block22_f_hi = $random;
      block22_g = $random;
      block22_h = $random;
      block22_i = $random;
      block22_sel_hi = $random;
      block23_in3 = $random;
      block24_code_hi = $random;
      block25_a_hi = $random;
      block25_b_hi = $random;
      block26_p1b = $random;
      block26_p1d = $random;
      block26_p2c = $random;
      block27_in_hi = {$random, $random, $random, $random};
      block28_B_hi = $random;
      block29_predict_valid = $random;
      block29_train_history = $random;
      block31_bump_left = $random;
      block32_in_hi = {$random, $random, $random, $random};
      block34_load = $random;
      block34_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block36_bump_left = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block31_aaah}, {3'b0, block36_walk_left}, {3'b0, block36_walk_right}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block3_in_hi=%h, block4_data_hi=%h, block6_in_hi=%h, block6_sel=%h, block11_in_hi=%h, block12_a=%h, block12_b_hi=%h, block12_c_hi=%h, block12_d=%h, block14_in_hi=%h, block15_sel_hi=%h, block15_data0_hi=%h, block15_data1_hi=%h, block15_data2_hi=%h, block15_data3_hi=%h, block15_data4=%h, block21_in_hi=%h, block22_a_hi=%h, block22_b_hi=%h, block22_c=%h, block22_d_hi=%h, block22_e_hi=%h, block22_f_hi=%h, block22_g=%h, block22_h=%h, block22_i=%h, block22_sel_hi=%h, block23_in3=%h, block24_code_hi=%h, block25_a_hi=%h, block25_b_hi=%h, block26_p1b=%h, block26_p1d=%h, block26_p2c=%h, block27_in_hi=%h, block28_B_hi=%h, block29_predict_valid=%h, block29_train_history=%h, block31_bump_left=%h, block32_in_hi=%h, block34_load=%h, block34_data_hi=%h, block36_bump_left=%h. Got block31_aaah=%h, block36_walk_left=%h, block36_walk_right=%h. Expected block31_aaah=%h, block36_walk_left=%h, block36_walk_right=%h.", $time, reset, block1_in, block3_in_hi, block4_data_hi, block6_in_hi, block6_sel, block11_in_hi, block12_a, block12_b_hi, block12_c_hi, block12_d, block14_in_hi, block15_sel_hi, block15_data0_hi, block15_data1_hi, block15_data2_hi, block15_data3_hi, block15_data4, block21_in_hi, block22_a_hi, block22_b_hi, block22_c, block22_d_hi, block22_e_hi, block22_f_hi, block22_g, block22_h, block22_i, block22_sel_hi, block23_in3, block24_code_hi, block25_a_hi, block25_b_hi, block26_p1b, block26_p1d, block26_p2c, block27_in_hi, block28_B_hi, block29_predict_valid, block29_train_history, block31_bump_left, block32_in_hi, block34_load, block34_data_hi, block36_bump_left, block31_aaah, block36_walk_left, block36_walk_right, exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[8] !== (exp_now[8] ^ block31_aaah ^ exp_now[8])) begin
      if (errors_block31_aaah == 0) errortime_block31_aaah = $time;
      errors_block31_aaah++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block36_walk_left ^ exp_now[4])) begin
      if (errors_block36_walk_left == 0) errortime_block36_walk_left = $time;
      errors_block36_walk_left++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block36_walk_right ^ exp_now[0])) begin
      if (errors_block36_walk_right == 0) errortime_block36_walk_right = $time;
      errors_block36_walk_right++;
    end
    clocks++;
  end

  final begin
    if (errors_block31_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block31_aaah", errors_block31_aaah, errortime_block31_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block31_aaah");
    if (errors_block36_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block36_walk_left", errors_block36_walk_left, errortime_block36_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block36_walk_left");
    if (errors_block36_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block36_walk_right", errors_block36_walk_right, errortime_block36_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block36_walk_right");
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
