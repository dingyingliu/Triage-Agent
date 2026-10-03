`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [99:0] block1_in;
  logic block3_b;
  logic block3_c;
  logic block3_d;
  logic block5_b;
  logic block6_x2;
  logic block7_b;
  wire block8_walk_left;
  wire block8_walk_right;
  wire block8_aaah;
  wire block8_digging;

  // expected outputs {block8_walk_left, block8_walk_right, block8_aaah, block8_digging}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [15:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [15:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block8_walk_left = 0, errortime_block8_walk_left = 0;
  int errors_block8_walk_right = 0, errortime_block8_walk_right = 0;
  int errors_block8_aaah = 0, errortime_block8_aaah = 0;
  int errors_block8_digging = 0, errortime_block8_digging = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block3_b(block3_b),
    .block3_c(block3_c),
    .block3_d(block3_d),
    .block5_b(block5_b),
    .block6_x2(block6_x2),
    .block7_b(block7_b),
    .block8_walk_left(block8_walk_left),
    .block8_walk_right(block8_walk_right),
    .block8_aaah(block8_aaah),
    .block8_digging(block8_digging)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block3_b = 0;
    block3_c = 0;
    block3_d = 0;
    block5_b = 0;
    block6_x2 = 0;
    block7_b = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = {$random, $random, $random, $random};
      block3_b = $random;
      block3_c = $random;
      block3_d = $random;
      block5_b = $random;
      block6_x2 = $random;
      block7_b = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block8_walk_left}, {3'b0, block8_walk_right}, {3'b0, block8_aaah}, {3'b0, block8_digging}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block3_b=%h, block3_c=%h, block3_d=%h, block5_b=%h, block6_x2=%h, block7_b=%h. Got block8_walk_left=%h, block8_walk_right=%h, block8_aaah=%h, block8_digging=%h. Expected block8_walk_left=%h, block8_walk_right=%h, block8_aaah=%h, block8_digging=%h.", $time, reset, block1_in, block3_b, block3_c, block3_d, block5_b, block6_x2, block7_b, block8_walk_left, block8_walk_right, block8_aaah, block8_digging, exp_now[12], exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[12] !== (exp_now[12] ^ block8_walk_left ^ exp_now[12])) begin
      if (errors_block8_walk_left == 0) errortime_block8_walk_left = $time;
      errors_block8_walk_left++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block8_walk_right ^ exp_now[8])) begin
      if (errors_block8_walk_right == 0) errortime_block8_walk_right = $time;
      errors_block8_walk_right++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block8_aaah ^ exp_now[4])) begin
      if (errors_block8_aaah == 0) errortime_block8_aaah = $time;
      errors_block8_aaah++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block8_digging ^ exp_now[0])) begin
      if (errors_block8_digging == 0) errortime_block8_digging = $time;
      errors_block8_digging++;
    end
    clocks++;
  end

  final begin
    if (errors_block8_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_walk_left", errors_block8_walk_left, errortime_block8_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block8_walk_left");
    if (errors_block8_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_walk_right", errors_block8_walk_right, errortime_block8_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block8_walk_right");
    if (errors_block8_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_aaah", errors_block8_aaah, errortime_block8_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block8_aaah");
    if (errors_block8_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_digging", errors_block8_digging, errortime_block8_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block8_digging");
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
