`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [7:0] block1_in;
  logic [253:0] block2_in_hi;
  logic block4_state_hi;
  logic [5:0] block5_in_hi;
  logic [2:0] block6_in_hi;
  logic [96:0] block7_in_hi;
  logic [98:0] block8_in_hi;
  wire [1:0] block6_pos;
  wire [99:0] block8_out;

  // expected outputs {block6_pos, block8_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [103:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [103:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_pos = 0, errortime_block6_pos = 0;
  int errors_block8_out = 0, errortime_block8_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_in_hi(block2_in_hi),
    .block4_state_hi(block4_state_hi),
    .block5_in_hi(block5_in_hi),
    .block6_in_hi(block6_in_hi),
    .block7_in_hi(block7_in_hi),
    .block8_in_hi(block8_in_hi),
    .block6_pos(block6_pos),
    .block8_out(block8_out)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_in_hi = 0;
    block4_state_hi = 0;
    block5_in_hi = 0;
    block6_in_hi = 0;
    block7_in_hi = 0;
    block8_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block4_state_hi = $random;
      block5_in_hi = $random;
      block6_in_hi = $random;
      block7_in_hi = {$random, $random, $random, $random};
      block8_in_hi = {$random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{2'b0, block6_pos}, block8_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block2_in_hi=%h, block4_state_hi=%h, block5_in_hi=%h, block6_in_hi=%h, block7_in_hi=%h, block8_in_hi=%h. Got block6_pos=%h, block8_out=%h. Expected block6_pos=%h, block8_out=%h.", $time, reset, block1_in, block2_in_hi, block4_state_hi, block5_in_hi, block6_in_hi, block7_in_hi, block8_in_hi, block6_pos, block8_out, exp_now[101:100], exp_now[99:0]);
      end
    end
    if (exp_now[101:100] !== (exp_now[101:100] ^ block6_pos ^ exp_now[101:100])) begin
      if (errors_block6_pos == 0) errortime_block6_pos = $time;
      errors_block6_pos++;
    end
    if (exp_now[99:0] !== (exp_now[99:0] ^ block8_out ^ exp_now[99:0])) begin
      if (errors_block8_out == 0) errortime_block8_out = $time;
      errors_block8_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_pos) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_pos", errors_block6_pos, errortime_block6_pos);
    else $display("Hint: Output '%s' has no mismatches.", "block6_pos");
    if (errors_block8_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out", errors_block8_out, errortime_block8_out);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out");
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
