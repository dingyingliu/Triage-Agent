`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [99:0] block1_in;
  logic [98:0] block2_in_hi;
  logic [6:0] block5_in_hi;
  logic block6_bump_left;
  wire [31:0] block3_out;
  wire block5_done;
  wire block6_walk_left;
  wire block6_walk_right;

  // expected outputs {block3_out, block5_done, block6_walk_left, block6_walk_right}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [43:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [43:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block3_out = 0, errortime_block3_out = 0;
  int errors_block5_done = 0, errortime_block5_done = 0;
  int errors_block6_walk_left = 0, errortime_block6_walk_left = 0;
  int errors_block6_walk_right = 0, errortime_block6_walk_right = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_in_hi(block2_in_hi),
    .block5_in_hi(block5_in_hi),
    .block6_bump_left(block6_bump_left),
    .block3_out(block3_out),
    .block5_done(block5_done),
    .block6_walk_left(block6_walk_left),
    .block6_walk_right(block6_walk_right)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_in_hi = 0;
    block5_in_hi = 0;
    block6_bump_left = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = {$random, $random, $random, $random};
      block2_in_hi = {$random, $random, $random, $random};
      block5_in_hi = $random;
      block6_bump_left = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block3_out, {3'b0, block5_done}, {3'b0, block6_walk_left}, {3'b0, block6_walk_right}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block2_in_hi=%h, block5_in_hi=%h, block6_bump_left=%h. Got block3_out=%h, block5_done=%h, block6_walk_left=%h, block6_walk_right=%h. Expected block3_out=%h, block5_done=%h, block6_walk_left=%h, block6_walk_right=%h.", $time, reset, block1_in, block2_in_hi, block5_in_hi, block6_bump_left, block3_out, block5_done, block6_walk_left, block6_walk_right, exp_now[43:12], exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[43:12] !== (exp_now[43:12] ^ block3_out ^ exp_now[43:12])) begin
      if (errors_block3_out == 0) errortime_block3_out = $time;
      errors_block3_out++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block5_done ^ exp_now[8])) begin
      if (errors_block5_done == 0) errortime_block5_done = $time;
      errors_block5_done++;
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
    if (errors_block3_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block3_out", errors_block3_out, errortime_block3_out);
    else $display("Hint: Output '%s' has no mismatches.", "block3_out");
    if (errors_block5_done) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_done", errors_block5_done, errortime_block5_done);
    else $display("Hint: Output '%s' has no mismatches.", "block5_done");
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
