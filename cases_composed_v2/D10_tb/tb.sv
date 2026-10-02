`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block1_c;
  logic block3_p1b;
  logic block3_p1f;
  logic block3_p2a;
  logic block3_p2c;
  logic block5_c;
  logic [1:0] block6_in_hi;
  logic block7_b;
  logic block8_a;
  logic block8_c;
  wire block5_out;
  wire block8_q;

  // expected outputs {block5_out, block8_q}, one word per sample (both clock edges)
  logic [1:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [1:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_out = 0, errortime_block5_out = 0;
  int errors_block8_q = 0, errortime_block8_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block3_p1b(block3_p1b),
    .block3_p1f(block3_p1f),
    .block3_p2a(block3_p2a),
    .block3_p2c(block3_p2c),
    .block5_c(block5_c),
    .block6_in_hi(block6_in_hi),
    .block7_b(block7_b),
    .block8_a(block8_a),
    .block8_c(block8_c),
    .block5_out(block5_out),
    .block8_q(block8_q)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block3_p1b = 0;
    block3_p1f = 0;
    block3_p2a = 0;
    block3_p2c = 0;
    block5_c = 0;
    block6_in_hi = 0;
    block7_b = 0;
    block8_a = 0;
    block8_c = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block3_p1b = $random;
      block3_p1f = $random;
      block3_p2a = $random;
      block3_p2c = $random;
      block5_c = $random;
      block6_in_hi = $random;
      block7_b = $random;
      block8_a = $random;
      block8_c = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block5_out, block8_q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block1_c=%h, block3_p1b=%h, block3_p1f=%h, block3_p2a=%h, block3_p2c=%h, block5_c=%h, block6_in_hi=%h, block7_b=%h, block8_a=%h, block8_c=%h. Got block5_out=%h, block8_q=%h. Expected block5_out=%h, block8_q=%h.", $time, reset, block1_a, block1_b, block1_c, block3_p1b, block3_p1f, block3_p2a, block3_p2c, block5_c, block6_in_hi, block7_b, block8_a, block8_c, block5_out, block8_q, exp_now[1], exp_now[0]);
      end
    end
    if (exp_now[1] !== (exp_now[1] ^ block5_out ^ exp_now[1])) begin
      if (errors_block5_out == 0) errortime_block5_out = $time;
      errors_block5_out++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block8_q ^ exp_now[0])) begin
      if (errors_block8_q == 0) errortime_block8_q = $time;
      errors_block8_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out", errors_block5_out, errortime_block5_out);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out");
    if (errors_block8_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_q", errors_block8_q, errortime_block8_q);
    else $display("Hint: Output '%s' has no mismatches.", "block8_q");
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
