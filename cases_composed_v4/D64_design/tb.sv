`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic [14:0] block2_a_hi;
  logic [14:0] block2_b_hi;
  logic [14:0] block2_c_hi;
  logic [14:0] block2_d_hi;
  logic [14:0] block2_e_hi;
  logic [14:0] block2_f_hi;
  logic [14:0] block2_g_hi;
  logic [14:0] block2_h_hi;
  logic [15:0] block2_i;
  logic [2:0] block2_sel_hi;
  logic [83:0] block3_in_hi;
  logic [3:0] block4_data2;
  logic [3:0] block4_data5;
  wire block5_out_always_comb;
  wire block6_walk_left;
  wire block6_walk_right;

  // expected outputs {block5_out_always_comb, block6_walk_left, block6_walk_right}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [11:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [11:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_out_always_comb = 0, errortime_block5_out_always_comb = 0;
  int errors_block6_walk_left = 0, errortime_block6_walk_left = 0;
  int errors_block6_walk_right = 0, errortime_block6_walk_right = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block2_a_hi(block2_a_hi),
    .block2_b_hi(block2_b_hi),
    .block2_c_hi(block2_c_hi),
    .block2_d_hi(block2_d_hi),
    .block2_e_hi(block2_e_hi),
    .block2_f_hi(block2_f_hi),
    .block2_g_hi(block2_g_hi),
    .block2_h_hi(block2_h_hi),
    .block2_i(block2_i),
    .block2_sel_hi(block2_sel_hi),
    .block3_in_hi(block3_in_hi),
    .block4_data2(block4_data2),
    .block4_data5(block4_data5),
    .block5_out_always_comb(block5_out_always_comb),
    .block6_walk_left(block6_walk_left),
    .block6_walk_right(block6_walk_right)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block2_a_hi = 0;
    block2_b_hi = 0;
    block2_c_hi = 0;
    block2_d_hi = 0;
    block2_e_hi = 0;
    block2_f_hi = 0;
    block2_g_hi = 0;
    block2_h_hi = 0;
    block2_i = 0;
    block2_sel_hi = 0;
    block3_in_hi = 0;
    block4_data2 = 0;
    block4_data5 = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block2_a_hi = $random;
      block2_b_hi = $random;
      block2_c_hi = $random;
      block2_d_hi = $random;
      block2_e_hi = $random;
      block2_f_hi = $random;
      block2_g_hi = $random;
      block2_h_hi = $random;
      block2_i = $random;
      block2_sel_hi = $random;
      block3_in_hi = {$random, $random, $random};
      block4_data2 = $random;
      block4_data5 = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block5_out_always_comb}, {3'b0, block6_walk_left}, {3'b0, block6_walk_right}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block2_a_hi=%h, block2_b_hi=%h, block2_c_hi=%h, block2_d_hi=%h, block2_e_hi=%h, block2_f_hi=%h, block2_g_hi=%h, block2_h_hi=%h, block2_i=%h, block2_sel_hi=%h, block3_in_hi=%h, block4_data2=%h, block4_data5=%h. Got block5_out_always_comb=%h, block6_walk_left=%h, block6_walk_right=%h. Expected block5_out_always_comb=%h, block6_walk_left=%h, block6_walk_right=%h.", $time, reset, block1_a, block1_b, block2_a_hi, block2_b_hi, block2_c_hi, block2_d_hi, block2_e_hi, block2_f_hi, block2_g_hi, block2_h_hi, block2_i, block2_sel_hi, block3_in_hi, block4_data2, block4_data5, block5_out_always_comb, block6_walk_left, block6_walk_right, exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[8] !== (exp_now[8] ^ block5_out_always_comb ^ exp_now[8])) begin
      if (errors_block5_out_always_comb == 0) errortime_block5_out_always_comb = $time;
      errors_block5_out_always_comb++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block6_walk_left ^ exp_now[4])) begin
      if (errors_block6_walk_left == 0) errortime_block6_walk_left = $time;
      errors_block6_walk_left++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block6_walk_right ^ exp_now[0])) begin
      if (errors_block6_walk_right == 0) errortime_block6_walk_right = $time;
      errors_block6_walk_right++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_out_always_comb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_always_comb", errors_block5_out_always_comb, errortime_block5_out_always_comb);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_always_comb");
    if (errors_block6_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_walk_left", errors_block6_walk_left, errortime_block6_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block6_walk_left");
    if (errors_block6_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_walk_right", errors_block6_walk_right, errortime_block6_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block6_walk_right");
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
