`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [7:0] block1_d;
  logic [7:0] block2_b;
  logic [246:0] block3_in_hi;
  logic block5_a;
  logic [6:0] block7_in_hi;
  wire block5_out_assign;
  wire block6_out;
  wire [31:0] block7_out;

  // expected outputs {block5_out_assign, block6_out, block7_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [39:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [39:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_out_assign = 0, errortime_block5_out_assign = 0;
  int errors_block6_out = 0, errortime_block6_out = 0;
  int errors_block7_out = 0, errortime_block7_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_d(block1_d),
    .block2_b(block2_b),
    .block3_in_hi(block3_in_hi),
    .block5_a(block5_a),
    .block7_in_hi(block7_in_hi),
    .block5_out_assign(block5_out_assign),
    .block6_out(block6_out),
    .block7_out(block7_out)
  );

  initial begin
    reset = 1;
    block1_d = 0;
    block2_b = 0;
    block3_in_hi = 0;
    block5_a = 0;
    block7_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_d = $random;
      block2_b = $random;
      block3_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block5_a = $random;
      block7_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block5_out_assign}, {3'b0, block6_out}, block7_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_d=%h, block2_b=%h, block3_in_hi=%h, block5_a=%h, block7_in_hi=%h. Got block5_out_assign=%h, block6_out=%h, block7_out=%h. Expected block5_out_assign=%h, block6_out=%h, block7_out=%h.", $time, reset, block1_d, block2_b, block3_in_hi, block5_a, block7_in_hi, block5_out_assign, block6_out, block7_out, exp_now[36], exp_now[32], exp_now[31:0]);
      end
    end
    if (exp_now[36] !== (exp_now[36] ^ block5_out_assign ^ exp_now[36])) begin
      if (errors_block5_out_assign == 0) errortime_block5_out_assign = $time;
      errors_block5_out_assign++;
    end
    if (exp_now[32] !== (exp_now[32] ^ block6_out ^ exp_now[32])) begin
      if (errors_block6_out == 0) errortime_block6_out = $time;
      errors_block6_out++;
    end
    if (exp_now[31:0] !== (exp_now[31:0] ^ block7_out ^ exp_now[31:0])) begin
      if (errors_block7_out == 0) errortime_block7_out = $time;
      errors_block7_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_out_assign) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_assign", errors_block5_out_assign, errortime_block5_out_assign);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_assign");
    if (errors_block6_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out", errors_block6_out, errortime_block6_out);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out");
    if (errors_block7_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out", errors_block7_out, errortime_block7_out);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out");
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
