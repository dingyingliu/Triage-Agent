`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [7:0] block1_a;
  logic [7:0] block1_b;
  logic [7:0] block1_c;
  logic [7:0] block1_d;
  logic block2_a;
  logic block3_p1a;
  logic block3_p1b;
  logic block3_p1f;
  logic block3_p2c;
  logic [2:0] block4_in_hi;
  logic [6:0] block5_d_hi;
  logic [2:0] block8_in_hi;
  logic block9_a;
  logic [1:0] block10_a_hi;
  wire block9_sum;
  wire [15:0] block10_q;

  // expected outputs {block9_sum, block10_q}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [19:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [19:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block9_sum = 0, errortime_block9_sum = 0;
  int errors_block10_q = 0, errortime_block10_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block2_a(block2_a),
    .block3_p1a(block3_p1a),
    .block3_p1b(block3_p1b),
    .block3_p1f(block3_p1f),
    .block3_p2c(block3_p2c),
    .block4_in_hi(block4_in_hi),
    .block5_d_hi(block5_d_hi),
    .block8_in_hi(block8_in_hi),
    .block9_a(block9_a),
    .block10_a_hi(block10_a_hi),
    .block9_sum(block9_sum),
    .block10_q(block10_q)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block2_a = 0;
    block3_p1a = 0;
    block3_p1b = 0;
    block3_p1f = 0;
    block3_p2c = 0;
    block4_in_hi = 0;
    block5_d_hi = 0;
    block8_in_hi = 0;
    block9_a = 0;
    block10_a_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block1_d = $random;
      block2_a = $random;
      block3_p1a = $random;
      block3_p1b = $random;
      block3_p1f = $random;
      block3_p2c = $random;
      block4_in_hi = $random;
      block5_d_hi = $random;
      block8_in_hi = $random;
      block9_a = $random;
      block10_a_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block9_sum}, block10_q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block1_c=%h, block1_d=%h, block2_a=%h, block3_p1a=%h, block3_p1b=%h, block3_p1f=%h, block3_p2c=%h, block4_in_hi=%h, block5_d_hi=%h, block8_in_hi=%h, block9_a=%h, block10_a_hi=%h. Got block9_sum=%h, block10_q=%h. Expected block9_sum=%h, block10_q=%h.", $time, reset, block1_a, block1_b, block1_c, block1_d, block2_a, block3_p1a, block3_p1b, block3_p1f, block3_p2c, block4_in_hi, block5_d_hi, block8_in_hi, block9_a, block10_a_hi, block9_sum, block10_q, exp_now[16], exp_now[15:0]);
      end
    end
    if (exp_now[16] !== (exp_now[16] ^ block9_sum ^ exp_now[16])) begin
      if (errors_block9_sum == 0) errortime_block9_sum = $time;
      errors_block9_sum++;
    end
    if (exp_now[15:0] !== (exp_now[15:0] ^ block10_q ^ exp_now[15:0])) begin
      if (errors_block10_q == 0) errortime_block10_q = $time;
      errors_block10_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block9_sum) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_sum", errors_block9_sum, errortime_block9_sum);
    else $display("Hint: Output '%s' has no mismatches.", "block9_sum");
    if (errors_block10_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_q", errors_block10_q, errortime_block10_q);
    else $display("Hint: Output '%s' has no mismatches.", "block10_q");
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
