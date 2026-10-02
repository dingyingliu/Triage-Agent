`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_bump_left;
  logic block1_bump_right;
  logic block1_ground;
  logic block1_dig;
  logic [6:0] block2_d_hi;
  logic [6:0] block3_in_hi;
  logic block4_a;
  logic [2:0] block5_b;
  logic [1023:0] block6_in;
  logic [6:0] block6_sel_hi;
  logic [93:0] block7_in_hi;
  logic block8_j;
  logic [98:0] block9_in_hi;
  logic block10_a;
  wire [2:0] block5_out_or_bitwise;
  wire [3:0] block6_out;
  wire [99:0] block7_out;
  wire [99:0] block9_out_both;
  wire [99:0] block9_out_any;
  wire [99:0] block9_out_different;
  wire block10_out_assign;
  wire block10_out_alwaysblock;

  // expected outputs {block5_out_or_bitwise, block6_out, block7_out, block9_out_both, block9_out_any, block9_out_different, block10_out_assign, block10_out_alwaysblock}, one word per sample (both clock edges)
  logic [408:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [408:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_out_or_bitwise = 0, errortime_block5_out_or_bitwise = 0;
  int errors_block6_out = 0, errortime_block6_out = 0;
  int errors_block7_out = 0, errortime_block7_out = 0;
  int errors_block9_out_both = 0, errortime_block9_out_both = 0;
  int errors_block9_out_any = 0, errortime_block9_out_any = 0;
  int errors_block9_out_different = 0, errortime_block9_out_different = 0;
  int errors_block10_out_assign = 0, errortime_block10_out_assign = 0;
  int errors_block10_out_alwaysblock = 0, errortime_block10_out_alwaysblock = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_bump_left(block1_bump_left),
    .block1_bump_right(block1_bump_right),
    .block1_ground(block1_ground),
    .block1_dig(block1_dig),
    .block2_d_hi(block2_d_hi),
    .block3_in_hi(block3_in_hi),
    .block4_a(block4_a),
    .block5_b(block5_b),
    .block6_in(block6_in),
    .block6_sel_hi(block6_sel_hi),
    .block7_in_hi(block7_in_hi),
    .block8_j(block8_j),
    .block9_in_hi(block9_in_hi),
    .block10_a(block10_a),
    .block5_out_or_bitwise(block5_out_or_bitwise),
    .block6_out(block6_out),
    .block7_out(block7_out),
    .block9_out_both(block9_out_both),
    .block9_out_any(block9_out_any),
    .block9_out_different(block9_out_different),
    .block10_out_assign(block10_out_assign),
    .block10_out_alwaysblock(block10_out_alwaysblock)
  );

  initial begin
    reset = 1;
    block1_bump_left = 0;
    block1_bump_right = 0;
    block1_ground = 0;
    block1_dig = 0;
    block2_d_hi = 0;
    block3_in_hi = 0;
    block4_a = 0;
    block5_b = 0;
    block6_in = 0;
    block6_sel_hi = 0;
    block7_in_hi = 0;
    block8_j = 0;
    block9_in_hi = 0;
    block10_a = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_bump_left = $random;
      block1_bump_right = $random;
      block1_ground = $random;
      block1_dig = $random;
      block2_d_hi = $random;
      block3_in_hi = $random;
      block4_a = $random;
      block5_b = $random;
      block6_in = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block6_sel_hi = $random;
      block7_in_hi = {$random, $random, $random};
      block8_j = $random;
      block9_in_hi = {$random, $random, $random, $random};
      block10_a = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block5_out_or_bitwise, block6_out, block7_out, block9_out_both, block9_out_any, block9_out_different, block10_out_assign, block10_out_alwaysblock};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_bump_left=%h, block1_bump_right=%h, block1_ground=%h, block1_dig=%h, block2_d_hi=%h, block3_in_hi=%h, block4_a=%h, block5_b=%h, block6_in=%h, block6_sel_hi=%h, block7_in_hi=%h, block8_j=%h, block9_in_hi=%h, block10_a=%h. Got block5_out_or_bitwise=%h, block6_out=%h, block7_out=%h, block9_out_both=%h, block9_out_any=%h, block9_out_different=%h, block10_out_assign=%h, block10_out_alwaysblock=%h. Expected block5_out_or_bitwise=%h, block6_out=%h, block7_out=%h, block9_out_both=%h, block9_out_any=%h, block9_out_different=%h, block10_out_assign=%h, block10_out_alwaysblock=%h.", $time, reset, block1_bump_left, block1_bump_right, block1_ground, block1_dig, block2_d_hi, block3_in_hi, block4_a, block5_b, block6_in, block6_sel_hi, block7_in_hi, block8_j, block9_in_hi, block10_a, block5_out_or_bitwise, block6_out, block7_out, block9_out_both, block9_out_any, block9_out_different, block10_out_assign, block10_out_alwaysblock, exp_now[408:406], exp_now[405:402], exp_now[401:302], exp_now[301:202], exp_now[201:102], exp_now[101:2], exp_now[1], exp_now[0]);
      end
    end
    if (exp_now[408:406] !== (exp_now[408:406] ^ block5_out_or_bitwise ^ exp_now[408:406])) begin
      if (errors_block5_out_or_bitwise == 0) errortime_block5_out_or_bitwise = $time;
      errors_block5_out_or_bitwise++;
    end
    if (exp_now[405:402] !== (exp_now[405:402] ^ block6_out ^ exp_now[405:402])) begin
      if (errors_block6_out == 0) errortime_block6_out = $time;
      errors_block6_out++;
    end
    if (exp_now[401:302] !== (exp_now[401:302] ^ block7_out ^ exp_now[401:302])) begin
      if (errors_block7_out == 0) errortime_block7_out = $time;
      errors_block7_out++;
    end
    if (exp_now[301:202] !== (exp_now[301:202] ^ block9_out_both ^ exp_now[301:202])) begin
      if (errors_block9_out_both == 0) errortime_block9_out_both = $time;
      errors_block9_out_both++;
    end
    if (exp_now[201:102] !== (exp_now[201:102] ^ block9_out_any ^ exp_now[201:102])) begin
      if (errors_block9_out_any == 0) errortime_block9_out_any = $time;
      errors_block9_out_any++;
    end
    if (exp_now[101:2] !== (exp_now[101:2] ^ block9_out_different ^ exp_now[101:2])) begin
      if (errors_block9_out_different == 0) errortime_block9_out_different = $time;
      errors_block9_out_different++;
    end
    if (exp_now[1] !== (exp_now[1] ^ block10_out_assign ^ exp_now[1])) begin
      if (errors_block10_out_assign == 0) errortime_block10_out_assign = $time;
      errors_block10_out_assign++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block10_out_alwaysblock ^ exp_now[0])) begin
      if (errors_block10_out_alwaysblock == 0) errortime_block10_out_alwaysblock = $time;
      errors_block10_out_alwaysblock++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_out_or_bitwise) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_or_bitwise", errors_block5_out_or_bitwise, errortime_block5_out_or_bitwise);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_or_bitwise");
    if (errors_block6_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out", errors_block6_out, errortime_block6_out);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out");
    if (errors_block7_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out", errors_block7_out, errortime_block7_out);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out");
    if (errors_block9_out_both) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out_both", errors_block9_out_both, errortime_block9_out_both);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out_both");
    if (errors_block9_out_any) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out_any", errors_block9_out_any, errortime_block9_out_any);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out_any");
    if (errors_block9_out_different) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out_different", errors_block9_out_different, errortime_block9_out_different);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out_different");
    if (errors_block10_out_assign) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_out_assign", errors_block10_out_assign, errortime_block10_out_assign);
    else $display("Hint: Output '%s' has no mismatches.", "block10_out_assign");
    if (errors_block10_out_alwaysblock) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_out_alwaysblock", errors_block10_out_alwaysblock, errortime_block10_out_alwaysblock);
    else $display("Hint: Output '%s' has no mismatches.", "block10_out_alwaysblock");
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
