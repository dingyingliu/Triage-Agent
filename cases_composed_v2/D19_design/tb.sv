`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block4_in1;
  logic [510:0] block5_data_hi;
  logic [6:0] block7_in_hi;
  logic block9_p1a;
  logic block9_p1b;
  logic block9_p1c;
  logic block9_p1d;
  logic block9_p1e;
  logic block9_p2a;
  logic block9_p2b;
  logic block9_p2c;
  logic block10_ground;
  wire block10_walk_left;
  wire block10_walk_right;
  wire block10_aaah;
  wire block10_digging;

  // expected outputs {block10_walk_left, block10_walk_right, block10_aaah, block10_digging}, one word per sample (both clock edges)
  logic [3:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [3:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block10_walk_left = 0, errortime_block10_walk_left = 0;
  int errors_block10_walk_right = 0, errortime_block10_walk_right = 0;
  int errors_block10_aaah = 0, errortime_block10_aaah = 0;
  int errors_block10_digging = 0, errortime_block10_digging = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block4_in1(block4_in1),
    .block5_data_hi(block5_data_hi),
    .block7_in_hi(block7_in_hi),
    .block9_p1a(block9_p1a),
    .block9_p1b(block9_p1b),
    .block9_p1c(block9_p1c),
    .block9_p1d(block9_p1d),
    .block9_p1e(block9_p1e),
    .block9_p2a(block9_p2a),
    .block9_p2b(block9_p2b),
    .block9_p2c(block9_p2c),
    .block10_ground(block10_ground),
    .block10_walk_left(block10_walk_left),
    .block10_walk_right(block10_walk_right),
    .block10_aaah(block10_aaah),
    .block10_digging(block10_digging)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block4_in1 = 0;
    block5_data_hi = 0;
    block7_in_hi = 0;
    block9_p1a = 0;
    block9_p1b = 0;
    block9_p1c = 0;
    block9_p1d = 0;
    block9_p1e = 0;
    block9_p2a = 0;
    block9_p2b = 0;
    block9_p2c = 0;
    block10_ground = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block4_in1 = $random;
      block5_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block7_in_hi = $random;
      block9_p1a = $random;
      block9_p1b = $random;
      block9_p1c = $random;
      block9_p1d = $random;
      block9_p1e = $random;
      block9_p2a = $random;
      block9_p2b = $random;
      block9_p2c = $random;
      block10_ground = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block10_walk_left, block10_walk_right, block10_aaah, block10_digging};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block4_in1=%h, block5_data_hi=%h, block7_in_hi=%h, block9_p1a=%h, block9_p1b=%h, block9_p1c=%h, block9_p1d=%h, block9_p1e=%h, block9_p2a=%h, block9_p2b=%h, block9_p2c=%h, block10_ground=%h. Got block10_walk_left=%h, block10_walk_right=%h, block10_aaah=%h, block10_digging=%h. Expected block10_walk_left=%h, block10_walk_right=%h, block10_aaah=%h, block10_digging=%h.", $time, reset, block1_a, block1_b, block4_in1, block5_data_hi, block7_in_hi, block9_p1a, block9_p1b, block9_p1c, block9_p1d, block9_p1e, block9_p2a, block9_p2b, block9_p2c, block10_ground, block10_walk_left, block10_walk_right, block10_aaah, block10_digging, exp_now[3], exp_now[2], exp_now[1], exp_now[0]);
      end
    end
    if (exp_now[3] !== (exp_now[3] ^ block10_walk_left ^ exp_now[3])) begin
      if (errors_block10_walk_left == 0) errortime_block10_walk_left = $time;
      errors_block10_walk_left++;
    end
    if (exp_now[2] !== (exp_now[2] ^ block10_walk_right ^ exp_now[2])) begin
      if (errors_block10_walk_right == 0) errortime_block10_walk_right = $time;
      errors_block10_walk_right++;
    end
    if (exp_now[1] !== (exp_now[1] ^ block10_aaah ^ exp_now[1])) begin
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
