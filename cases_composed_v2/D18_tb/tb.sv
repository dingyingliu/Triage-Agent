`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [31:0] block1_in;
  logic block2_b;
  logic block2_d;
  logic [1:0] block3_a_hi;
  logic block4_d;
  logic block5_too_hot;
  logic [6:0] block6_in_hi;
  logic block8_ground;
  logic [253:0] block9_in_hi;
  wire block8_walk_left;
  wire block8_walk_right;
  wire block8_digging;
  wire [7:0] block9_out;

  // expected outputs {block8_walk_left, block8_walk_right, block8_digging, block9_out}, one word per sample (both clock edges)
  logic [10:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [10:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block8_walk_left = 0, errortime_block8_walk_left = 0;
  int errors_block8_walk_right = 0, errortime_block8_walk_right = 0;
  int errors_block8_digging = 0, errortime_block8_digging = 0;
  int errors_block9_out = 0, errortime_block9_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_b(block2_b),
    .block2_d(block2_d),
    .block3_a_hi(block3_a_hi),
    .block4_d(block4_d),
    .block5_too_hot(block5_too_hot),
    .block6_in_hi(block6_in_hi),
    .block8_ground(block8_ground),
    .block9_in_hi(block9_in_hi),
    .block8_walk_left(block8_walk_left),
    .block8_walk_right(block8_walk_right),
    .block8_digging(block8_digging),
    .block9_out(block9_out)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_b = 0;
    block2_d = 0;
    block3_a_hi = 0;
    block4_d = 0;
    block5_too_hot = 0;
    block6_in_hi = 0;
    block8_ground = 0;
    block9_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_b = $random;
      block2_d = $random;
      block3_a_hi = $random;
      block4_d = $random;
      block5_too_hot = $random;
      block6_in_hi = $random;
      block8_ground = $random;
      block9_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block8_walk_left, block8_walk_right, block8_digging, block9_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block2_b=%h, block2_d=%h, block3_a_hi=%h, block4_d=%h, block5_too_hot=%h, block6_in_hi=%h, block8_ground=%h, block9_in_hi=%h. Got block8_walk_left=%h, block8_walk_right=%h, block8_digging=%h, block9_out=%h. Expected block8_walk_left=%h, block8_walk_right=%h, block8_digging=%h, block9_out=%h.", $time, reset, block1_in, block2_b, block2_d, block3_a_hi, block4_d, block5_too_hot, block6_in_hi, block8_ground, block9_in_hi, block8_walk_left, block8_walk_right, block8_digging, block9_out, exp_now[10], exp_now[9], exp_now[8], exp_now[7:0]);
      end
    end
    if (exp_now[10] !== (exp_now[10] ^ block8_walk_left ^ exp_now[10])) begin
      if (errors_block8_walk_left == 0) errortime_block8_walk_left = $time;
      errors_block8_walk_left++;
    end
    if (exp_now[9] !== (exp_now[9] ^ block8_walk_right ^ exp_now[9])) begin
      if (errors_block8_walk_right == 0) errortime_block8_walk_right = $time;
      errors_block8_walk_right++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block8_digging ^ exp_now[8])) begin
      if (errors_block8_digging == 0) errortime_block8_digging = $time;
      errors_block8_digging++;
    end
    if (exp_now[7:0] !== (exp_now[7:0] ^ block9_out ^ exp_now[7:0])) begin
      if (errors_block9_out == 0) errortime_block9_out = $time;
      errors_block9_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block8_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_walk_left", errors_block8_walk_left, errortime_block8_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block8_walk_left");
    if (errors_block8_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_walk_right", errors_block8_walk_right, errortime_block8_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block8_walk_right");
    if (errors_block8_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_digging", errors_block8_digging, errortime_block8_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block8_digging");
    if (errors_block9_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out", errors_block9_out, errortime_block9_out);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out");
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
