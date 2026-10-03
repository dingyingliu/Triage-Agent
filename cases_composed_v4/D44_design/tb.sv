`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_mode;
  logic block1_too_cold;
  logic block1_too_hot;
  logic block1_fan_on;
  logic [6:0] block2_in_hi;
  logic [253:0] block3_in_hi;
  logic [2:0] block4_in_hi;
  logic block5_b;
  logic block5_c;
  logic [510:0] block6_data_hi;
  wire block2_done;
  wire block4_out_and;
  wire [511:0] block6_q;
  wire block7_z;

  // expected outputs {block2_done, block4_out_and, block6_q, block7_z}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [523:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [523:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block2_done = 0, errortime_block2_done = 0;
  int errors_block4_out_and = 0, errortime_block4_out_and = 0;
  int errors_block6_q = 0, errortime_block6_q = 0;
  int errors_block7_z = 0, errortime_block7_z = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_mode(block1_mode),
    .block1_too_cold(block1_too_cold),
    .block1_too_hot(block1_too_hot),
    .block1_fan_on(block1_fan_on),
    .block2_in_hi(block2_in_hi),
    .block3_in_hi(block3_in_hi),
    .block4_in_hi(block4_in_hi),
    .block5_b(block5_b),
    .block5_c(block5_c),
    .block6_data_hi(block6_data_hi),
    .block2_done(block2_done),
    .block4_out_and(block4_out_and),
    .block6_q(block6_q),
    .block7_z(block7_z)
  );

  initial begin
    reset = 1;
    block1_mode = 0;
    block1_too_cold = 0;
    block1_too_hot = 0;
    block1_fan_on = 0;
    block2_in_hi = 0;
    block3_in_hi = 0;
    block4_in_hi = 0;
    block5_b = 0;
    block5_c = 0;
    block6_data_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_mode = $random;
      block1_too_cold = $random;
      block1_too_hot = $random;
      block1_fan_on = $random;
      block2_in_hi = $random;
      block3_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block4_in_hi = $random;
      block5_b = $random;
      block5_c = $random;
      block6_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block2_done}, {3'b0, block4_out_and}, block6_q, {3'b0, block7_z}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_mode=%h, block1_too_cold=%h, block1_too_hot=%h, block1_fan_on=%h, block2_in_hi=%h, block3_in_hi=%h, block4_in_hi=%h, block5_b=%h, block5_c=%h, block6_data_hi=%h. Got block2_done=%h, block4_out_and=%h, block6_q=%h, block7_z=%h. Expected block2_done=%h, block4_out_and=%h, block6_q=%h, block7_z=%h.", $time, reset, block1_mode, block1_too_cold, block1_too_hot, block1_fan_on, block2_in_hi, block3_in_hi, block4_in_hi, block5_b, block5_c, block6_data_hi, block2_done, block4_out_and, block6_q, block7_z, exp_now[520], exp_now[516], exp_now[515:4], exp_now[0]);
      end
    end
    if (exp_now[520] !== (exp_now[520] ^ block2_done ^ exp_now[520])) begin
      if (errors_block2_done == 0) errortime_block2_done = $time;
      errors_block2_done++;
    end
    if (exp_now[516] !== (exp_now[516] ^ block4_out_and ^ exp_now[516])) begin
      if (errors_block4_out_and == 0) errortime_block4_out_and = $time;
      errors_block4_out_and++;
    end
    if (exp_now[515:4] !== (exp_now[515:4] ^ block6_q ^ exp_now[515:4])) begin
      if (errors_block6_q == 0) errortime_block6_q = $time;
      errors_block6_q++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block7_z ^ exp_now[0])) begin
      if (errors_block7_z == 0) errortime_block7_z = $time;
      errors_block7_z++;
    end
    clocks++;
  end

  final begin
    if (errors_block2_done) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block2_done", errors_block2_done, errortime_block2_done);
    else $display("Hint: Output '%s' has no mismatches.", "block2_done");
    if (errors_block4_out_and) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block4_out_and", errors_block4_out_and, errortime_block4_out_and);
    else $display("Hint: Output '%s' has no mismatches.", "block4_out_and");
    if (errors_block6_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_q", errors_block6_q, errortime_block6_q);
    else $display("Hint: Output '%s' has no mismatches.", "block6_q");
    if (errors_block7_z) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_z", errors_block7_z, errortime_block7_z);
    else $display("Hint: Output '%s' has no mismatches.", "block7_z");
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
