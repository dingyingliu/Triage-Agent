`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_j;
  logic block1_k;
  logic [6:0] block2_in_hi;
  logic [222:0] block3_in_hi;
  logic [6:0] block5_code_hi;
  logic [2:0] block6_in_hi;
  wire block4_walk_right;
  wire [3:0] block5_out;
  wire block6_out_and;
  wire block6_out_or;
  wire block6_out_xor;

  // expected outputs {block4_walk_right, block5_out, block6_out_and, block6_out_or, block6_out_xor}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [19:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [19:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block4_walk_right = 0, errortime_block4_walk_right = 0;
  int errors_block5_out = 0, errortime_block5_out = 0;
  int errors_block6_out_and = 0, errortime_block6_out_and = 0;
  int errors_block6_out_or = 0, errortime_block6_out_or = 0;
  int errors_block6_out_xor = 0, errortime_block6_out_xor = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_j(block1_j),
    .block1_k(block1_k),
    .block2_in_hi(block2_in_hi),
    .block3_in_hi(block3_in_hi),
    .block5_code_hi(block5_code_hi),
    .block6_in_hi(block6_in_hi),
    .block4_walk_right(block4_walk_right),
    .block5_out(block5_out),
    .block6_out_and(block6_out_and),
    .block6_out_or(block6_out_or),
    .block6_out_xor(block6_out_xor)
  );

  initial begin
    reset = 1;
    block1_j = 0;
    block1_k = 0;
    block2_in_hi = 0;
    block3_in_hi = 0;
    block5_code_hi = 0;
    block6_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_j = $random;
      block1_k = $random;
      block2_in_hi = $random;
      block3_in_hi = {$random, $random, $random, $random, $random, $random, $random};
      block5_code_hi = $random;
      block6_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block4_walk_right}, block5_out, {3'b0, block6_out_and}, {3'b0, block6_out_or}, {3'b0, block6_out_xor}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_j=%h, block1_k=%h, block2_in_hi=%h, block3_in_hi=%h, block5_code_hi=%h, block6_in_hi=%h. Got block4_walk_right=%h, block5_out=%h, block6_out_and=%h, block6_out_or=%h, block6_out_xor=%h. Expected block4_walk_right=%h, block5_out=%h, block6_out_and=%h, block6_out_or=%h, block6_out_xor=%h.", $time, reset, block1_j, block1_k, block2_in_hi, block3_in_hi, block5_code_hi, block6_in_hi, block4_walk_right, block5_out, block6_out_and, block6_out_or, block6_out_xor, exp_now[16], exp_now[15:12], exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[16] !== (exp_now[16] ^ block4_walk_right ^ exp_now[16])) begin
      if (errors_block4_walk_right == 0) errortime_block4_walk_right = $time;
      errors_block4_walk_right++;
    end
    if (exp_now[15:12] !== (exp_now[15:12] ^ block5_out ^ exp_now[15:12])) begin
      if (errors_block5_out == 0) errortime_block5_out = $time;
      errors_block5_out++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block6_out_and ^ exp_now[8])) begin
      if (errors_block6_out_and == 0) errortime_block6_out_and = $time;
      errors_block6_out_and++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block6_out_or ^ exp_now[4])) begin
      if (errors_block6_out_or == 0) errortime_block6_out_or = $time;
      errors_block6_out_or++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block6_out_xor ^ exp_now[0])) begin
      if (errors_block6_out_xor == 0) errortime_block6_out_xor = $time;
      errors_block6_out_xor++;
    end
    clocks++;
  end

  final begin
    if (errors_block4_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block4_walk_right", errors_block4_walk_right, errortime_block4_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block4_walk_right");
    if (errors_block5_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out", errors_block5_out, errortime_block5_out);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out");
    if (errors_block6_out_and) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_and", errors_block6_out_and, errortime_block6_out_and);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_and");
    if (errors_block6_out_or) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_or", errors_block6_out_or, errortime_block6_out_or);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_or");
    if (errors_block6_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_xor", errors_block6_out_xor, errortime_block6_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_xor");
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
