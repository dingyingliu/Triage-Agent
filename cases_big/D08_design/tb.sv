`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in;
  logic block3_bump_left;
  logic block3_ground;
  logic block4_b;
  logic [1:0] block5_sel_hi;
  logic [2:0] block5_data0_hi;
  logic [3:0] block5_data1;
  logic [2:0] block5_data2_hi;
  logic [2:0] block5_data3_hi;
  logic [2:0] block5_data4_hi;
  logic [2:0] block5_data5_hi;
  logic [27:0] block6_in_hi;
  logic block10_x3;
  logic [1:0] block12_in_hi;
  logic [6:0] block13_d_hi;
  logic [7:0] block14_a;
  logic block15_ground;
  logic block16_a;
  logic [14:0] block17_a_hi;
  logic [15:0] block17_b;
  logic [14:0] block17_c_hi;
  logic [14:0] block17_d_hi;
  logic [14:0] block17_e_hi;
  logic [14:0] block17_f_hi;
  logic [13:0] block17_g_hi;
  logic [14:0] block17_h_hi;
  logic [15:0] block17_i;
  logic [2:0] block17_sel_hi;
  logic block18_p1b;
  logic block18_p1c;
  logic block18_p2a;
  logic block18_p2d;
  logic block19_b;
  logic block19_e;
  logic [2:0] block21_in_hi;
  logic block22_bump_right;
  logic [253:0] block23_in_hi;
  logic block24_c;
  wire block21_out_xor;
  wire block22_aaah;
  wire block24_out;

  // expected outputs {block21_out_xor, block22_aaah, block24_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [11:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [11:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block21_out_xor = 0, errortime_block21_out_xor = 0;
  int errors_block22_aaah = 0, errortime_block22_aaah = 0;
  int errors_block24_out = 0, errortime_block24_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block3_bump_left(block3_bump_left),
    .block3_ground(block3_ground),
    .block4_b(block4_b),
    .block5_sel_hi(block5_sel_hi),
    .block5_data0_hi(block5_data0_hi),
    .block5_data1(block5_data1),
    .block5_data2_hi(block5_data2_hi),
    .block5_data3_hi(block5_data3_hi),
    .block5_data4_hi(block5_data4_hi),
    .block5_data5_hi(block5_data5_hi),
    .block6_in_hi(block6_in_hi),
    .block10_x3(block10_x3),
    .block12_in_hi(block12_in_hi),
    .block13_d_hi(block13_d_hi),
    .block14_a(block14_a),
    .block15_ground(block15_ground),
    .block16_a(block16_a),
    .block17_a_hi(block17_a_hi),
    .block17_b(block17_b),
    .block17_c_hi(block17_c_hi),
    .block17_d_hi(block17_d_hi),
    .block17_e_hi(block17_e_hi),
    .block17_f_hi(block17_f_hi),
    .block17_g_hi(block17_g_hi),
    .block17_h_hi(block17_h_hi),
    .block17_i(block17_i),
    .block17_sel_hi(block17_sel_hi),
    .block18_p1b(block18_p1b),
    .block18_p1c(block18_p1c),
    .block18_p2a(block18_p2a),
    .block18_p2d(block18_p2d),
    .block19_b(block19_b),
    .block19_e(block19_e),
    .block21_in_hi(block21_in_hi),
    .block22_bump_right(block22_bump_right),
    .block23_in_hi(block23_in_hi),
    .block24_c(block24_c),
    .block21_out_xor(block21_out_xor),
    .block22_aaah(block22_aaah),
    .block24_out(block24_out)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block3_bump_left = 0;
    block3_ground = 0;
    block4_b = 0;
    block5_sel_hi = 0;
    block5_data0_hi = 0;
    block5_data1 = 0;
    block5_data2_hi = 0;
    block5_data3_hi = 0;
    block5_data4_hi = 0;
    block5_data5_hi = 0;
    block6_in_hi = 0;
    block10_x3 = 0;
    block12_in_hi = 0;
    block13_d_hi = 0;
    block14_a = 0;
    block15_ground = 0;
    block16_a = 0;
    block17_a_hi = 0;
    block17_b = 0;
    block17_c_hi = 0;
    block17_d_hi = 0;
    block17_e_hi = 0;
    block17_f_hi = 0;
    block17_g_hi = 0;
    block17_h_hi = 0;
    block17_i = 0;
    block17_sel_hi = 0;
    block18_p1b = 0;
    block18_p1c = 0;
    block18_p2a = 0;
    block18_p2d = 0;
    block19_b = 0;
    block19_e = 0;
    block21_in_hi = 0;
    block22_bump_right = 0;
    block23_in_hi = 0;
    block24_c = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block3_bump_left = $random;
      block3_ground = $random;
      block4_b = $random;
      block5_sel_hi = $random;
      block5_data0_hi = $random;
      block5_data1 = $random;
      block5_data2_hi = $random;
      block5_data3_hi = $random;
      block5_data4_hi = $random;
      block5_data5_hi = $random;
      block6_in_hi = $random;
      block10_x3 = $random;
      block12_in_hi = $random;
      block13_d_hi = $random;
      block14_a = $random;
      block15_ground = $random;
      block16_a = $random;
      block17_a_hi = $random;
      block17_b = $random;
      block17_c_hi = $random;
      block17_d_hi = $random;
      block17_e_hi = $random;
      block17_f_hi = $random;
      block17_g_hi = $random;
      block17_h_hi = $random;
      block17_i = $random;
      block17_sel_hi = $random;
      block18_p1b = $random;
      block18_p1c = $random;
      block18_p2a = $random;
      block18_p2d = $random;
      block19_b = $random;
      block19_e = $random;
      block21_in_hi = $random;
      block22_bump_right = $random;
      block23_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block24_c = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block21_out_xor}, {3'b0, block22_aaah}, {3'b0, block24_out}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block3_bump_left=%h, block3_ground=%h, block4_b=%h, block5_sel_hi=%h, block5_data0_hi=%h, block5_data1=%h, block5_data2_hi=%h, block5_data3_hi=%h, block5_data4_hi=%h, block5_data5_hi=%h, block6_in_hi=%h, block10_x3=%h, block12_in_hi=%h, block13_d_hi=%h, block14_a=%h, block15_ground=%h, block16_a=%h, block17_a_hi=%h, block17_b=%h, block17_c_hi=%h, block17_d_hi=%h, block17_e_hi=%h, block17_f_hi=%h, block17_g_hi=%h, block17_h_hi=%h, block17_i=%h, block17_sel_hi=%h, block18_p1b=%h, block18_p1c=%h, block18_p2a=%h, block18_p2d=%h, block19_b=%h, block19_e=%h, block21_in_hi=%h, block22_bump_right=%h, block23_in_hi=%h, block24_c=%h. Got block21_out_xor=%h, block22_aaah=%h, block24_out=%h. Expected block21_out_xor=%h, block22_aaah=%h, block24_out=%h.", $time, reset, block1_in, block3_bump_left, block3_ground, block4_b, block5_sel_hi, block5_data0_hi, block5_data1, block5_data2_hi, block5_data3_hi, block5_data4_hi, block5_data5_hi, block6_in_hi, block10_x3, block12_in_hi, block13_d_hi, block14_a, block15_ground, block16_a, block17_a_hi, block17_b, block17_c_hi, block17_d_hi, block17_e_hi, block17_f_hi, block17_g_hi, block17_h_hi, block17_i, block17_sel_hi, block18_p1b, block18_p1c, block18_p2a, block18_p2d, block19_b, block19_e, block21_in_hi, block22_bump_right, block23_in_hi, block24_c, block21_out_xor, block22_aaah, block24_out, exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[8] !== (exp_now[8] ^ block21_out_xor ^ exp_now[8])) begin
      if (errors_block21_out_xor == 0) errortime_block21_out_xor = $time;
      errors_block21_out_xor++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block22_aaah ^ exp_now[4])) begin
      if (errors_block22_aaah == 0) errortime_block22_aaah = $time;
      errors_block22_aaah++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block24_out ^ exp_now[0])) begin
      if (errors_block24_out == 0) errortime_block24_out = $time;
      errors_block24_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block21_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block21_out_xor", errors_block21_out_xor, errortime_block21_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block21_out_xor");
    if (errors_block22_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block22_aaah", errors_block22_aaah, errortime_block22_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block22_aaah");
    if (errors_block24_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block24_out", errors_block24_out, errortime_block24_out);
    else $display("Hint: Output '%s' has no mismatches.", "block24_out");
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
