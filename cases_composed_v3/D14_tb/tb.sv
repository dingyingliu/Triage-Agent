`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_bump_left;
  logic block1_bump_right;
  logic [6:0] block2_d_hi;
  logic block4_a;
  logic block4_c;
  logic block5_a;
  logic [1:0] block7_a_hi;
  logic block8_b;
  logic [6:0] block9_code_hi;
  logic [3:0] block10_a_hi;
  logic [7:0] block10_b;
  logic [2:0] block12_in_hi;
  wire block9_valid;
  wire block11_Q;
  wire block12_out_and;
  wire block12_out_or;
  wire block12_out_xor;

  // expected outputs {block9_valid, block11_Q, block12_out_and, block12_out_or, block12_out_xor}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [19:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [19:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block9_valid = 0, errortime_block9_valid = 0;
  int errors_block11_Q = 0, errortime_block11_Q = 0;
  int errors_block12_out_and = 0, errortime_block12_out_and = 0;
  int errors_block12_out_or = 0, errortime_block12_out_or = 0;
  int errors_block12_out_xor = 0, errortime_block12_out_xor = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_bump_left(block1_bump_left),
    .block1_bump_right(block1_bump_right),
    .block2_d_hi(block2_d_hi),
    .block4_a(block4_a),
    .block4_c(block4_c),
    .block5_a(block5_a),
    .block7_a_hi(block7_a_hi),
    .block8_b(block8_b),
    .block9_code_hi(block9_code_hi),
    .block10_a_hi(block10_a_hi),
    .block10_b(block10_b),
    .block12_in_hi(block12_in_hi),
    .block9_valid(block9_valid),
    .block11_Q(block11_Q),
    .block12_out_and(block12_out_and),
    .block12_out_or(block12_out_or),
    .block12_out_xor(block12_out_xor)
  );

  initial begin
    reset = 1;
    block1_bump_left = 0;
    block1_bump_right = 0;
    block2_d_hi = 0;
    block4_a = 0;
    block4_c = 0;
    block5_a = 0;
    block7_a_hi = 0;
    block8_b = 0;
    block9_code_hi = 0;
    block10_a_hi = 0;
    block10_b = 0;
    block12_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_bump_left = $random;
      block1_bump_right = $random;
      block2_d_hi = $random;
      block4_a = $random;
      block4_c = $random;
      block5_a = $random;
      block7_a_hi = $random;
      block8_b = $random;
      block9_code_hi = $random;
      block10_a_hi = $random;
      block10_b = $random;
      block12_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block9_valid}, {3'b0, block11_Q}, {3'b0, block12_out_and}, {3'b0, block12_out_or}, {3'b0, block12_out_xor}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_bump_left=%h, block1_bump_right=%h, block2_d_hi=%h, block4_a=%h, block4_c=%h, block5_a=%h, block7_a_hi=%h, block8_b=%h, block9_code_hi=%h, block10_a_hi=%h, block10_b=%h, block12_in_hi=%h. Got block9_valid=%h, block11_Q=%h, block12_out_and=%h, block12_out_or=%h, block12_out_xor=%h. Expected block9_valid=%h, block11_Q=%h, block12_out_and=%h, block12_out_or=%h, block12_out_xor=%h.", $time, reset, block1_bump_left, block1_bump_right, block2_d_hi, block4_a, block4_c, block5_a, block7_a_hi, block8_b, block9_code_hi, block10_a_hi, block10_b, block12_in_hi, block9_valid, block11_Q, block12_out_and, block12_out_or, block12_out_xor, exp_now[16], exp_now[12], exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[16] !== (exp_now[16] ^ block9_valid ^ exp_now[16])) begin
      if (errors_block9_valid == 0) errortime_block9_valid = $time;
      errors_block9_valid++;
    end
    if (exp_now[12] !== (exp_now[12] ^ block11_Q ^ exp_now[12])) begin
      if (errors_block11_Q == 0) errortime_block11_Q = $time;
      errors_block11_Q++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block12_out_and ^ exp_now[8])) begin
      if (errors_block12_out_and == 0) errortime_block12_out_and = $time;
      errors_block12_out_and++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block12_out_or ^ exp_now[4])) begin
      if (errors_block12_out_or == 0) errortime_block12_out_or = $time;
      errors_block12_out_or++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block12_out_xor ^ exp_now[0])) begin
      if (errors_block12_out_xor == 0) errortime_block12_out_xor = $time;
      errors_block12_out_xor++;
    end
    clocks++;
  end

  final begin
    if (errors_block9_valid) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_valid", errors_block9_valid, errortime_block9_valid);
    else $display("Hint: Output '%s' has no mismatches.", "block9_valid");
    if (errors_block11_Q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_Q", errors_block11_Q, errortime_block11_Q);
    else $display("Hint: Output '%s' has no mismatches.", "block11_Q");
    if (errors_block12_out_and) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_out_and", errors_block12_out_and, errortime_block12_out_and);
    else $display("Hint: Output '%s' has no mismatches.", "block12_out_and");
    if (errors_block12_out_or) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_out_or", errors_block12_out_or, errortime_block12_out_or);
    else $display("Hint: Output '%s' has no mismatches.", "block12_out_or");
    if (errors_block12_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_out_xor", errors_block12_out_xor, errortime_block12_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block12_out_xor");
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
