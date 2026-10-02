`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [15:0] block1_a;
  logic [15:0] block1_b;
  logic [15:0] block1_c;
  logic [15:0] block1_d;
  logic [15:0] block1_e;
  logic [15:0] block1_f;
  logic [15:0] block1_g;
  logic [15:0] block1_h;
  logic [15:0] block1_i;
  logic [3:0] block1_sel;
  logic block2_bump_right;
  logic block2_ground;
  logic [253:0] block3_in_hi;
  logic [2:0] block5_in_hi;
  logic [6:0] block7_code_hi;
  wire block6_out_n;
  wire [3:0] block7_out;
  wire block7_valid;

  // expected outputs {block6_out_n, block7_out, block7_valid}, one word per sample (both clock edges)
  logic [5:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [5:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_out_n = 0, errortime_block6_out_n = 0;
  int errors_block7_out = 0, errortime_block7_out = 0;
  int errors_block7_valid = 0, errortime_block7_valid = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block1_e(block1_e),
    .block1_f(block1_f),
    .block1_g(block1_g),
    .block1_h(block1_h),
    .block1_i(block1_i),
    .block1_sel(block1_sel),
    .block2_bump_right(block2_bump_right),
    .block2_ground(block2_ground),
    .block3_in_hi(block3_in_hi),
    .block5_in_hi(block5_in_hi),
    .block7_code_hi(block7_code_hi),
    .block6_out_n(block6_out_n),
    .block7_out(block7_out),
    .block7_valid(block7_valid)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block1_e = 0;
    block1_f = 0;
    block1_g = 0;
    block1_h = 0;
    block1_i = 0;
    block1_sel = 0;
    block2_bump_right = 0;
    block2_ground = 0;
    block3_in_hi = 0;
    block5_in_hi = 0;
    block7_code_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block1_d = $random;
      block1_e = $random;
      block1_f = $random;
      block1_g = $random;
      block1_h = $random;
      block1_i = $random;
      block1_sel = $random;
      block2_bump_right = $random;
      block2_ground = $random;
      block3_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block5_in_hi = $random;
      block7_code_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block6_out_n, block7_out, block7_valid};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block1_c=%h, block1_d=%h, block1_e=%h, block1_f=%h, block1_g=%h, block1_h=%h, block1_i=%h, block1_sel=%h, block2_bump_right=%h, block2_ground=%h, block3_in_hi=%h, block5_in_hi=%h, block7_code_hi=%h. Got block6_out_n=%h, block7_out=%h, block7_valid=%h. Expected block6_out_n=%h, block7_out=%h, block7_valid=%h.", $time, reset, block1_a, block1_b, block1_c, block1_d, block1_e, block1_f, block1_g, block1_h, block1_i, block1_sel, block2_bump_right, block2_ground, block3_in_hi, block5_in_hi, block7_code_hi, block6_out_n, block7_out, block7_valid, exp_now[5], exp_now[4:1], exp_now[0]);
      end
    end
    if (exp_now[5] !== (exp_now[5] ^ block6_out_n ^ exp_now[5])) begin
      if (errors_block6_out_n == 0) errortime_block6_out_n = $time;
      errors_block6_out_n++;
    end
    if (exp_now[4:1] !== (exp_now[4:1] ^ block7_out ^ exp_now[4:1])) begin
      if (errors_block7_out == 0) errortime_block7_out = $time;
      errors_block7_out++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block7_valid ^ exp_now[0])) begin
      if (errors_block7_valid == 0) errortime_block7_valid = $time;
      errors_block7_valid++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_out_n) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_n", errors_block6_out_n, errortime_block6_out_n);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_n");
    if (errors_block7_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out", errors_block7_out, errortime_block7_out);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out");
    if (errors_block7_valid) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_valid", errors_block7_valid, errortime_block7_valid);
    else $display("Hint: Output '%s' has no mismatches.", "block7_valid");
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
