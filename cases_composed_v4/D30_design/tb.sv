`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_load;
  logic [511:0] block1_data;
  logic [1:0] block2_B;
  logic [1023:0] block3_in;
  logic [6:0] block3_sel_hi;
  logic [11:0] block4_a_hi;
  logic [11:0] block4_b_hi;
  logic [14:0] block4_d_hi;
  logic [15:0] block4_f;
  logic [15:0] block4_g;
  logic [14:0] block4_i_hi;
  logic [3:0] block4_sel;
  logic block5_bump_left;
  logic block5_ground;
  logic [95:0] block7_in_hi;
  wire block5_walk_left;
  wire block5_walk_right;
  wire block5_aaah;
  wire block5_digging;
  wire [99:0] block7_out_both;
  wire [99:0] block7_out_any;
  wire [99:0] block7_out_different;

  // expected outputs {block5_walk_left, block5_walk_right, block5_aaah, block5_digging, block7_out_both, block7_out_any, block7_out_different}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [315:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [315:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_walk_left = 0, errortime_block5_walk_left = 0;
  int errors_block5_walk_right = 0, errortime_block5_walk_right = 0;
  int errors_block5_aaah = 0, errortime_block5_aaah = 0;
  int errors_block5_digging = 0, errortime_block5_digging = 0;
  int errors_block7_out_both = 0, errortime_block7_out_both = 0;
  int errors_block7_out_any = 0, errortime_block7_out_any = 0;
  int errors_block7_out_different = 0, errortime_block7_out_different = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_load(block1_load),
    .block1_data(block1_data),
    .block2_B(block2_B),
    .block3_in(block3_in),
    .block3_sel_hi(block3_sel_hi),
    .block4_a_hi(block4_a_hi),
    .block4_b_hi(block4_b_hi),
    .block4_d_hi(block4_d_hi),
    .block4_f(block4_f),
    .block4_g(block4_g),
    .block4_i_hi(block4_i_hi),
    .block4_sel(block4_sel),
    .block5_bump_left(block5_bump_left),
    .block5_ground(block5_ground),
    .block7_in_hi(block7_in_hi),
    .block5_walk_left(block5_walk_left),
    .block5_walk_right(block5_walk_right),
    .block5_aaah(block5_aaah),
    .block5_digging(block5_digging),
    .block7_out_both(block7_out_both),
    .block7_out_any(block7_out_any),
    .block7_out_different(block7_out_different)
  );

  initial begin
    reset = 1;
    block1_load = 0;
    block1_data = 0;
    block2_B = 0;
    block3_in = 0;
    block3_sel_hi = 0;
    block4_a_hi = 0;
    block4_b_hi = 0;
    block4_d_hi = 0;
    block4_f = 0;
    block4_g = 0;
    block4_i_hi = 0;
    block4_sel = 0;
    block5_bump_left = 0;
    block5_ground = 0;
    block7_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_load = $random;
      block1_data = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block2_B = $random;
      block3_in = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block3_sel_hi = $random;
      block4_a_hi = $random;
      block4_b_hi = $random;
      block4_d_hi = $random;
      block4_f = $random;
      block4_g = $random;
      block4_i_hi = $random;
      block4_sel = $random;
      block5_bump_left = $random;
      block5_ground = $random;
      block7_in_hi = {$random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block5_walk_left}, {3'b0, block5_walk_right}, {3'b0, block5_aaah}, {3'b0, block5_digging}, block7_out_both, block7_out_any, block7_out_different};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_load=%h, block1_data=%h, block2_B=%h, block3_in=%h, block3_sel_hi=%h, block4_a_hi=%h, block4_b_hi=%h, block4_d_hi=%h, block4_f=%h, block4_g=%h, block4_i_hi=%h, block4_sel=%h, block5_bump_left=%h, block5_ground=%h, block7_in_hi=%h. Got block5_walk_left=%h, block5_walk_right=%h, block5_aaah=%h, block5_digging=%h, block7_out_both=%h, block7_out_any=%h, block7_out_different=%h. Expected block5_walk_left=%h, block5_walk_right=%h, block5_aaah=%h, block5_digging=%h, block7_out_both=%h, block7_out_any=%h, block7_out_different=%h.", $time, reset, block1_load, block1_data, block2_B, block3_in, block3_sel_hi, block4_a_hi, block4_b_hi, block4_d_hi, block4_f, block4_g, block4_i_hi, block4_sel, block5_bump_left, block5_ground, block7_in_hi, block5_walk_left, block5_walk_right, block5_aaah, block5_digging, block7_out_both, block7_out_any, block7_out_different, exp_now[312], exp_now[308], exp_now[304], exp_now[300], exp_now[299:200], exp_now[199:100], exp_now[99:0]);
      end
    end
    if (exp_now[312] !== (exp_now[312] ^ block5_walk_left ^ exp_now[312])) begin
      if (errors_block5_walk_left == 0) errortime_block5_walk_left = $time;
      errors_block5_walk_left++;
    end
    if (exp_now[308] !== (exp_now[308] ^ block5_walk_right ^ exp_now[308])) begin
      if (errors_block5_walk_right == 0) errortime_block5_walk_right = $time;
      errors_block5_walk_right++;
    end
    if (exp_now[304] !== (exp_now[304] ^ block5_aaah ^ exp_now[304])) begin
      if (errors_block5_aaah == 0) errortime_block5_aaah = $time;
      errors_block5_aaah++;
    end
    if (exp_now[300] !== (exp_now[300] ^ block5_digging ^ exp_now[300])) begin
      if (errors_block5_digging == 0) errortime_block5_digging = $time;
      errors_block5_digging++;
    end
    if (exp_now[299:200] !== (exp_now[299:200] ^ block7_out_both ^ exp_now[299:200])) begin
      if (errors_block7_out_both == 0) errortime_block7_out_both = $time;
      errors_block7_out_both++;
    end
    if (exp_now[199:100] !== (exp_now[199:100] ^ block7_out_any ^ exp_now[199:100])) begin
      if (errors_block7_out_any == 0) errortime_block7_out_any = $time;
      errors_block7_out_any++;
    end
    if (exp_now[99:0] !== (exp_now[99:0] ^ block7_out_different ^ exp_now[99:0])) begin
      if (errors_block7_out_different == 0) errortime_block7_out_different = $time;
      errors_block7_out_different++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_walk_left", errors_block5_walk_left, errortime_block5_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block5_walk_left");
    if (errors_block5_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_walk_right", errors_block5_walk_right, errortime_block5_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block5_walk_right");
    if (errors_block5_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_aaah", errors_block5_aaah, errortime_block5_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block5_aaah");
    if (errors_block5_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_digging", errors_block5_digging, errortime_block5_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block5_digging");
    if (errors_block7_out_both) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out_both", errors_block7_out_both, errortime_block7_out_both);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out_both");
    if (errors_block7_out_any) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out_any", errors_block7_out_any, errortime_block7_out_any);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out_any");
    if (errors_block7_out_different) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out_different", errors_block7_out_different, errortime_block7_out_different);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out_different");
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
