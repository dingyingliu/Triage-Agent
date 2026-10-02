`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_x;
  logic block2_p1c;
  logic block2_p1e;
  logic block2_p1f;
  logic [2:0] block3_x_hi;
  logic [510:0] block4_data_hi;
  logic [2:0] block6_a;
  logic block7_a;
  logic [4:0] block8_code_hi;
  logic [510:0] block10_data_hi;
  logic [1023:0] block11_in;
  wire block7_out_alwaysblock;
  wire [3:0] block11_out;

  // expected outputs {block7_out_alwaysblock, block11_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [7:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [7:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block7_out_alwaysblock = 0, errortime_block7_out_alwaysblock = 0;
  int errors_block11_out = 0, errortime_block11_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_x(block1_x),
    .block2_p1c(block2_p1c),
    .block2_p1e(block2_p1e),
    .block2_p1f(block2_p1f),
    .block3_x_hi(block3_x_hi),
    .block4_data_hi(block4_data_hi),
    .block6_a(block6_a),
    .block7_a(block7_a),
    .block8_code_hi(block8_code_hi),
    .block10_data_hi(block10_data_hi),
    .block11_in(block11_in),
    .block7_out_alwaysblock(block7_out_alwaysblock),
    .block11_out(block11_out)
  );

  initial begin
    reset = 1;
    block1_x = 0;
    block2_p1c = 0;
    block2_p1e = 0;
    block2_p1f = 0;
    block3_x_hi = 0;
    block4_data_hi = 0;
    block6_a = 0;
    block7_a = 0;
    block8_code_hi = 0;
    block10_data_hi = 0;
    block11_in = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_x = $random;
      block2_p1c = $random;
      block2_p1e = $random;
      block2_p1f = $random;
      block3_x_hi = $random;
      block4_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block6_a = $random;
      block7_a = $random;
      block8_code_hi = $random;
      block10_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block11_in = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block7_out_alwaysblock}, block11_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_x=%h, block2_p1c=%h, block2_p1e=%h, block2_p1f=%h, block3_x_hi=%h, block4_data_hi=%h, block6_a=%h, block7_a=%h, block8_code_hi=%h, block10_data_hi=%h, block11_in=%h. Got block7_out_alwaysblock=%h, block11_out=%h. Expected block7_out_alwaysblock=%h, block11_out=%h.", $time, reset, block1_x, block2_p1c, block2_p1e, block2_p1f, block3_x_hi, block4_data_hi, block6_a, block7_a, block8_code_hi, block10_data_hi, block11_in, block7_out_alwaysblock, block11_out, exp_now[4], exp_now[3:0]);
      end
    end
    if (exp_now[4] !== (exp_now[4] ^ block7_out_alwaysblock ^ exp_now[4])) begin
      if (errors_block7_out_alwaysblock == 0) errortime_block7_out_alwaysblock = $time;
      errors_block7_out_alwaysblock++;
    end
    if (exp_now[3:0] !== (exp_now[3:0] ^ block11_out ^ exp_now[3:0])) begin
      if (errors_block11_out == 0) errortime_block11_out = $time;
      errors_block11_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block7_out_alwaysblock) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out_alwaysblock", errors_block7_out_alwaysblock, errortime_block7_out_alwaysblock);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out_alwaysblock");
    if (errors_block11_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_out", errors_block11_out, errortime_block11_out);
    else $display("Hint: Output '%s' has no mismatches.", "block11_out");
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
