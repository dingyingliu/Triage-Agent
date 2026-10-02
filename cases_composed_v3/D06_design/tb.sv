`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [7:0] block1_in;
  logic block3_load;
  logic [510:0] block3_data_hi;
  logic block4_b;
  logic block4_c;
  logic block4_e;
  logic block6_bump_right;
  logic block6_dig;
  logic [6:0] block7_d_hi;
  logic [1023:0] block8_in;
  logic [98:0] block9_in_hi;
  logic block10_a;
  logic block10_b;
  logic block10_c;
  logic [6:0] block11_b_hi;
  logic [7:0] block11_d;
  wire block6_walk_left;
  wire [3:0] block8_out;
  wire block10_out;
  wire [7:0] block11_min;

  // expected outputs {block6_walk_left, block8_out, block10_out, block11_min}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [19:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [19:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_walk_left = 0, errortime_block6_walk_left = 0;
  int errors_block8_out = 0, errortime_block8_out = 0;
  int errors_block10_out = 0, errortime_block10_out = 0;
  int errors_block11_min = 0, errortime_block11_min = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block3_load(block3_load),
    .block3_data_hi(block3_data_hi),
    .block4_b(block4_b),
    .block4_c(block4_c),
    .block4_e(block4_e),
    .block6_bump_right(block6_bump_right),
    .block6_dig(block6_dig),
    .block7_d_hi(block7_d_hi),
    .block8_in(block8_in),
    .block9_in_hi(block9_in_hi),
    .block10_a(block10_a),
    .block10_b(block10_b),
    .block10_c(block10_c),
    .block11_b_hi(block11_b_hi),
    .block11_d(block11_d),
    .block6_walk_left(block6_walk_left),
    .block8_out(block8_out),
    .block10_out(block10_out),
    .block11_min(block11_min)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block3_load = 0;
    block3_data_hi = 0;
    block4_b = 0;
    block4_c = 0;
    block4_e = 0;
    block6_bump_right = 0;
    block6_dig = 0;
    block7_d_hi = 0;
    block8_in = 0;
    block9_in_hi = 0;
    block10_a = 0;
    block10_b = 0;
    block10_c = 0;
    block11_b_hi = 0;
    block11_d = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block3_load = $random;
      block3_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block4_b = $random;
      block4_c = $random;
      block4_e = $random;
      block6_bump_right = $random;
      block6_dig = $random;
      block7_d_hi = $random;
      block8_in = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block9_in_hi = {$random, $random, $random, $random};
      block10_a = $random;
      block10_b = $random;
      block10_c = $random;
      block11_b_hi = $random;
      block11_d = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block6_walk_left}, block8_out, {3'b0, block10_out}, block11_min};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block3_load=%h, block3_data_hi=%h, block4_b=%h, block4_c=%h, block4_e=%h, block6_bump_right=%h, block6_dig=%h, block7_d_hi=%h, block8_in=%h, block9_in_hi=%h, block10_a=%h, block10_b=%h, block10_c=%h, block11_b_hi=%h, block11_d=%h. Got block6_walk_left=%h, block8_out=%h, block10_out=%h, block11_min=%h. Expected block6_walk_left=%h, block8_out=%h, block10_out=%h, block11_min=%h.", $time, reset, block1_in, block3_load, block3_data_hi, block4_b, block4_c, block4_e, block6_bump_right, block6_dig, block7_d_hi, block8_in, block9_in_hi, block10_a, block10_b, block10_c, block11_b_hi, block11_d, block6_walk_left, block8_out, block10_out, block11_min, exp_now[16], exp_now[15:12], exp_now[8], exp_now[7:0]);
      end
    end
    if (exp_now[16] !== (exp_now[16] ^ block6_walk_left ^ exp_now[16])) begin
      if (errors_block6_walk_left == 0) errortime_block6_walk_left = $time;
      errors_block6_walk_left++;
    end
    if (exp_now[15:12] !== (exp_now[15:12] ^ block8_out ^ exp_now[15:12])) begin
      if (errors_block8_out == 0) errortime_block8_out = $time;
      errors_block8_out++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block10_out ^ exp_now[8])) begin
      if (errors_block10_out == 0) errortime_block10_out = $time;
      errors_block10_out++;
    end
    if (exp_now[7:0] !== (exp_now[7:0] ^ block11_min ^ exp_now[7:0])) begin
      if (errors_block11_min == 0) errortime_block11_min = $time;
      errors_block11_min++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_walk_left", errors_block6_walk_left, errortime_block6_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block6_walk_left");
    if (errors_block8_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out", errors_block8_out, errortime_block8_out);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out");
    if (errors_block10_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_out", errors_block10_out, errortime_block10_out);
    else $display("Hint: Output '%s' has no mismatches.", "block10_out");
    if (errors_block11_min) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_min", errors_block11_min, errortime_block11_min);
    else $display("Hint: Output '%s' has no mismatches.", "block11_min");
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
