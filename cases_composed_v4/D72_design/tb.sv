`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_p1a;
  logic block1_p1b;
  logic block1_p1c;
  logic block1_p1d;
  logic block1_p1e;
  logic block1_p1f;
  logic block1_p2a;
  logic block1_p2b;
  logic block1_p2c;
  logic block1_p2d;
  logic [1022:0] block2_in_hi;
  logic [6:0] block2_sel_hi;
  logic [6:0] block4_d_hi;
  logic block6_d;
  wire block3_out_nand;
  wire block3_out_xnor;
  wire block5_out_always_comb;
  wire block5_out_always_ff;
  wire block6_q;
  wire block7_z;

  // expected outputs {block3_out_nand, block3_out_xnor, block5_out_always_comb, block5_out_always_ff, block6_q, block7_z}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [23:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [23:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block3_out_nand = 0, errortime_block3_out_nand = 0;
  int errors_block3_out_xnor = 0, errortime_block3_out_xnor = 0;
  int errors_block5_out_always_comb = 0, errortime_block5_out_always_comb = 0;
  int errors_block5_out_always_ff = 0, errortime_block5_out_always_ff = 0;
  int errors_block6_q = 0, errortime_block6_q = 0;
  int errors_block7_z = 0, errortime_block7_z = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_p1a(block1_p1a),
    .block1_p1b(block1_p1b),
    .block1_p1c(block1_p1c),
    .block1_p1d(block1_p1d),
    .block1_p1e(block1_p1e),
    .block1_p1f(block1_p1f),
    .block1_p2a(block1_p2a),
    .block1_p2b(block1_p2b),
    .block1_p2c(block1_p2c),
    .block1_p2d(block1_p2d),
    .block2_in_hi(block2_in_hi),
    .block2_sel_hi(block2_sel_hi),
    .block4_d_hi(block4_d_hi),
    .block6_d(block6_d),
    .block3_out_nand(block3_out_nand),
    .block3_out_xnor(block3_out_xnor),
    .block5_out_always_comb(block5_out_always_comb),
    .block5_out_always_ff(block5_out_always_ff),
    .block6_q(block6_q),
    .block7_z(block7_z)
  );

  initial begin
    reset = 1;
    block1_p1a = 0;
    block1_p1b = 0;
    block1_p1c = 0;
    block1_p1d = 0;
    block1_p1e = 0;
    block1_p1f = 0;
    block1_p2a = 0;
    block1_p2b = 0;
    block1_p2c = 0;
    block1_p2d = 0;
    block2_in_hi = 0;
    block2_sel_hi = 0;
    block4_d_hi = 0;
    block6_d = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_p1a = $random;
      block1_p1b = $random;
      block1_p1c = $random;
      block1_p1d = $random;
      block1_p1e = $random;
      block1_p1f = $random;
      block1_p2a = $random;
      block1_p2b = $random;
      block1_p2c = $random;
      block1_p2d = $random;
      block2_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block2_sel_hi = $random;
      block4_d_hi = $random;
      block6_d = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block3_out_nand}, {3'b0, block3_out_xnor}, {3'b0, block5_out_always_comb}, {3'b0, block5_out_always_ff}, {3'b0, block6_q}, {3'b0, block7_z}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_p1a=%h, block1_p1b=%h, block1_p1c=%h, block1_p1d=%h, block1_p1e=%h, block1_p1f=%h, block1_p2a=%h, block1_p2b=%h, block1_p2c=%h, block1_p2d=%h, block2_in_hi=%h, block2_sel_hi=%h, block4_d_hi=%h, block6_d=%h. Got block3_out_nand=%h, block3_out_xnor=%h, block5_out_always_comb=%h, block5_out_always_ff=%h, block6_q=%h, block7_z=%h. Expected block3_out_nand=%h, block3_out_xnor=%h, block5_out_always_comb=%h, block5_out_always_ff=%h, block6_q=%h, block7_z=%h.", $time, reset, block1_p1a, block1_p1b, block1_p1c, block1_p1d, block1_p1e, block1_p1f, block1_p2a, block1_p2b, block1_p2c, block1_p2d, block2_in_hi, block2_sel_hi, block4_d_hi, block6_d, block3_out_nand, block3_out_xnor, block5_out_always_comb, block5_out_always_ff, block6_q, block7_z, exp_now[20], exp_now[16], exp_now[12], exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[20] !== (exp_now[20] ^ block3_out_nand ^ exp_now[20])) begin
      if (errors_block3_out_nand == 0) errortime_block3_out_nand = $time;
      errors_block3_out_nand++;
    end
    if (exp_now[16] !== (exp_now[16] ^ block3_out_xnor ^ exp_now[16])) begin
      if (errors_block3_out_xnor == 0) errortime_block3_out_xnor = $time;
      errors_block3_out_xnor++;
    end
    if (exp_now[12] !== (exp_now[12] ^ block5_out_always_comb ^ exp_now[12])) begin
      if (errors_block5_out_always_comb == 0) errortime_block5_out_always_comb = $time;
      errors_block5_out_always_comb++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block5_out_always_ff ^ exp_now[8])) begin
      if (errors_block5_out_always_ff == 0) errortime_block5_out_always_ff = $time;
      errors_block5_out_always_ff++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block6_q ^ exp_now[4])) begin
      if (errors_block6_q == 0) errortime_block6_q = $time;
      errors_block6_q++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block7_z ^ exp_now[0])) begin
      if (errors_block7_z == 0) errortime_block7_z = $time;
      errors_block7_z++;
    end
    clocks++;
  end

  final begin
    if (errors_block3_out_nand) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block3_out_nand", errors_block3_out_nand, errortime_block3_out_nand);
    else $display("Hint: Output '%s' has no mismatches.", "block3_out_nand");
    if (errors_block3_out_xnor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block3_out_xnor", errors_block3_out_xnor, errortime_block3_out_xnor);
    else $display("Hint: Output '%s' has no mismatches.", "block3_out_xnor");
    if (errors_block5_out_always_comb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_always_comb", errors_block5_out_always_comb, errortime_block5_out_always_comb);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_always_comb");
    if (errors_block5_out_always_ff) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_always_ff", errors_block5_out_always_ff, errortime_block5_out_always_ff);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_always_ff");
    if (errors_block6_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_q", errors_block6_q, errortime_block6_q);
    else $display("Hint: Output '%s' has no mismatches.", "block6_q");
    if (errors_block7_z) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_z", errors_block7_z, errortime_block7_z);
    else $display("Hint: Output '%s' has no mismatches.", "block7_z");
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
