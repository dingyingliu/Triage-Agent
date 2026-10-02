`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block1_c;
  logic block1_d;
  logic block2_b;
  logic block2_d;
  logic block4_a;
  logic [2:0] block5_a;
  logic [1:0] block5_b_hi;
  logic [98:0] block6_in_hi;
  logic block8_a;
  logic block8_b;
  logic block8_c;
  logic block8_d;
  logic [510:0] block9_data_hi;
  wire block3_out_nor;
  wire [5:0] block5_out_not;
  wire [99:0] block6_out;
  wire block7_z;
  wire [24:0] block8_out;
  wire [511:0] block9_q;

  // expected outputs {block3_out_nor, block5_out_not, block6_out, block7_z, block8_out, block9_q}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [655:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [655:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block3_out_nor = 0, errortime_block3_out_nor = 0;
  int errors_block5_out_not = 0, errortime_block5_out_not = 0;
  int errors_block6_out = 0, errortime_block6_out = 0;
  int errors_block7_z = 0, errortime_block7_z = 0;
  int errors_block8_out = 0, errortime_block8_out = 0;
  int errors_block9_q = 0, errortime_block9_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block2_b(block2_b),
    .block2_d(block2_d),
    .block4_a(block4_a),
    .block5_a(block5_a),
    .block5_b_hi(block5_b_hi),
    .block6_in_hi(block6_in_hi),
    .block8_a(block8_a),
    .block8_b(block8_b),
    .block8_c(block8_c),
    .block8_d(block8_d),
    .block9_data_hi(block9_data_hi),
    .block3_out_nor(block3_out_nor),
    .block5_out_not(block5_out_not),
    .block6_out(block6_out),
    .block7_z(block7_z),
    .block8_out(block8_out),
    .block9_q(block9_q)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block2_b = 0;
    block2_d = 0;
    block4_a = 0;
    block5_a = 0;
    block5_b_hi = 0;
    block6_in_hi = 0;
    block8_a = 0;
    block8_b = 0;
    block8_c = 0;
    block8_d = 0;
    block9_data_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block1_d = $random;
      block2_b = $random;
      block2_d = $random;
      block4_a = $random;
      block5_a = $random;
      block5_b_hi = $random;
      block6_in_hi = {$random, $random, $random, $random};
      block8_a = $random;
      block8_b = $random;
      block8_c = $random;
      block8_d = $random;
      block9_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block3_out_nor}, {2'b0, block5_out_not}, block6_out, {3'b0, block7_z}, {3'b0, block8_out}, block9_q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block1_c=%h, block1_d=%h, block2_b=%h, block2_d=%h, block4_a=%h, block5_a=%h, block5_b_hi=%h, block6_in_hi=%h, block8_a=%h, block8_b=%h, block8_c=%h, block8_d=%h, block9_data_hi=%h. Got block3_out_nor=%h, block5_out_not=%h, block6_out=%h, block7_z=%h, block8_out=%h, block9_q=%h. Expected block3_out_nor=%h, block5_out_not=%h, block6_out=%h, block7_z=%h, block8_out=%h, block9_q=%h.", $time, reset, block1_a, block1_b, block1_c, block1_d, block2_b, block2_d, block4_a, block5_a, block5_b_hi, block6_in_hi, block8_a, block8_b, block8_c, block8_d, block9_data_hi, block3_out_nor, block5_out_not, block6_out, block7_z, block8_out, block9_q, exp_now[652], exp_now[649:644], exp_now[643:544], exp_now[540], exp_now[536:512], exp_now[511:0]);
      end
    end
    if (exp_now[652] !== (exp_now[652] ^ block3_out_nor ^ exp_now[652])) begin
      if (errors_block3_out_nor == 0) errortime_block3_out_nor = $time;
      errors_block3_out_nor++;
    end
    if (exp_now[649:644] !== (exp_now[649:644] ^ block5_out_not ^ exp_now[649:644])) begin
      if (errors_block5_out_not == 0) errortime_block5_out_not = $time;
      errors_block5_out_not++;
    end
    if (exp_now[643:544] !== (exp_now[643:544] ^ block6_out ^ exp_now[643:544])) begin
      if (errors_block6_out == 0) errortime_block6_out = $time;
      errors_block6_out++;
    end
    if (exp_now[540] !== (exp_now[540] ^ block7_z ^ exp_now[540])) begin
      if (errors_block7_z == 0) errortime_block7_z = $time;
      errors_block7_z++;
    end
    if (exp_now[536:512] !== (exp_now[536:512] ^ block8_out ^ exp_now[536:512])) begin
      if (errors_block8_out == 0) errortime_block8_out = $time;
      errors_block8_out++;
    end
    if (exp_now[511:0] !== (exp_now[511:0] ^ block9_q ^ exp_now[511:0])) begin
      if (errors_block9_q == 0) errortime_block9_q = $time;
      errors_block9_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block3_out_nor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block3_out_nor", errors_block3_out_nor, errortime_block3_out_nor);
    else $display("Hint: Output '%s' has no mismatches.", "block3_out_nor");
    if (errors_block5_out_not) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_not", errors_block5_out_not, errortime_block5_out_not);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_not");
    if (errors_block6_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out", errors_block6_out, errortime_block6_out);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out");
    if (errors_block7_z) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_z", errors_block7_z, errortime_block7_z);
    else $display("Hint: Output '%s' has no mismatches.", "block7_z");
    if (errors_block8_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out", errors_block8_out, errortime_block8_out);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out");
    if (errors_block9_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_q", errors_block9_q, errortime_block9_q);
    else $display("Hint: Output '%s' has no mismatches.", "block9_q");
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
