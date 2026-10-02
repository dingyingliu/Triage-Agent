`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in;
  logic [3:0] block3_code_hi;
  logic [98:0] block4_in_hi;
  logic [2:0] block5_x_hi;
  logic [3:0] block6_in_hi;
  logic [7:0] block7_a;
  logic [6:0] block7_b_hi;
  logic block8_a;
  logic block8_c;
  logic block8_d;
  logic block9_j;
  logic block10_bump_right;
  wire block9_Q;
  wire block10_walk_left;
  wire block10_walk_right;
  wire block10_aaah;
  wire block10_digging;

  // expected outputs {block9_Q, block10_walk_left, block10_walk_right, block10_aaah, block10_digging}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [19:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [19:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block9_Q = 0, errortime_block9_Q = 0;
  int errors_block10_walk_left = 0, errortime_block10_walk_left = 0;
  int errors_block10_walk_right = 0, errortime_block10_walk_right = 0;
  int errors_block10_aaah = 0, errortime_block10_aaah = 0;
  int errors_block10_digging = 0, errortime_block10_digging = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block3_code_hi(block3_code_hi),
    .block4_in_hi(block4_in_hi),
    .block5_x_hi(block5_x_hi),
    .block6_in_hi(block6_in_hi),
    .block7_a(block7_a),
    .block7_b_hi(block7_b_hi),
    .block8_a(block8_a),
    .block8_c(block8_c),
    .block8_d(block8_d),
    .block9_j(block9_j),
    .block10_bump_right(block10_bump_right),
    .block9_Q(block9_Q),
    .block10_walk_left(block10_walk_left),
    .block10_walk_right(block10_walk_right),
    .block10_aaah(block10_aaah),
    .block10_digging(block10_digging)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block3_code_hi = 0;
    block4_in_hi = 0;
    block5_x_hi = 0;
    block6_in_hi = 0;
    block7_a = 0;
    block7_b_hi = 0;
    block8_a = 0;
    block8_c = 0;
    block8_d = 0;
    block9_j = 0;
    block10_bump_right = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block3_code_hi = $random;
      block4_in_hi = {$random, $random, $random, $random};
      block5_x_hi = $random;
      block6_in_hi = $random;
      block7_a = $random;
      block7_b_hi = $random;
      block8_a = $random;
      block8_c = $random;
      block8_d = $random;
      block9_j = $random;
      block10_bump_right = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block9_Q}, {3'b0, block10_walk_left}, {3'b0, block10_walk_right}, {3'b0, block10_aaah}, {3'b0, block10_digging}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block3_code_hi=%h, block4_in_hi=%h, block5_x_hi=%h, block6_in_hi=%h, block7_a=%h, block7_b_hi=%h, block8_a=%h, block8_c=%h, block8_d=%h, block9_j=%h, block10_bump_right=%h. Got block9_Q=%h, block10_walk_left=%h, block10_walk_right=%h, block10_aaah=%h, block10_digging=%h. Expected block9_Q=%h, block10_walk_left=%h, block10_walk_right=%h, block10_aaah=%h, block10_digging=%h.", $time, reset, block1_in, block3_code_hi, block4_in_hi, block5_x_hi, block6_in_hi, block7_a, block7_b_hi, block8_a, block8_c, block8_d, block9_j, block10_bump_right, block9_Q, block10_walk_left, block10_walk_right, block10_aaah, block10_digging, exp_now[16], exp_now[12], exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[16] !== (exp_now[16] ^ block9_Q ^ exp_now[16])) begin
      if (errors_block9_Q == 0) errortime_block9_Q = $time;
      errors_block9_Q++;
    end
    if (exp_now[12] !== (exp_now[12] ^ block10_walk_left ^ exp_now[12])) begin
      if (errors_block10_walk_left == 0) errortime_block10_walk_left = $time;
      errors_block10_walk_left++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block10_walk_right ^ exp_now[8])) begin
      if (errors_block10_walk_right == 0) errortime_block10_walk_right = $time;
      errors_block10_walk_right++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block10_aaah ^ exp_now[4])) begin
      if (errors_block10_aaah == 0) errortime_block10_aaah = $time;
      errors_block10_aaah++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block10_digging ^ exp_now[0])) begin
      if (errors_block10_digging == 0) errortime_block10_digging = $time;
      errors_block10_digging++;
    end
    clocks++;
  end

  final begin
    if (errors_block9_Q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_Q", errors_block9_Q, errortime_block9_Q);
    else $display("Hint: Output '%s' has no mismatches.", "block9_Q");
    if (errors_block10_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_walk_left", errors_block10_walk_left, errortime_block10_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block10_walk_left");
    if (errors_block10_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_walk_right", errors_block10_walk_right, errortime_block10_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block10_walk_right");
    if (errors_block10_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_aaah", errors_block10_aaah, errortime_block10_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block10_aaah");
    if (errors_block10_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_digging", errors_block10_digging, errortime_block10_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block10_digging");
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
