`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic [6:0] block3_in_hi;
  logic [2:0] block4_x_hi;
  logic [2:0] block5_in_hi;
  logic block6_a_hi;
  logic [1:0] block6_b_hi;
  logic block7_in_hi;
  logic [6:0] block9_d_hi;
  wire block6_out_or_logical;
  wire block7_out_and;
  wire block8_out_assign;
  wire block8_out_always_comb;
  wire block8_out_always_ff;
  wire [7:0] block9_q;

  // expected outputs {block6_out_or_logical, block7_out_and, block8_out_assign, block8_out_always_comb, block8_out_always_ff, block9_q}, one word per sample (both clock edges)
  logic [12:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [12:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_out_or_logical = 0, errortime_block6_out_or_logical = 0;
  int errors_block7_out_and = 0, errortime_block7_out_and = 0;
  int errors_block8_out_assign = 0, errortime_block8_out_assign = 0;
  int errors_block8_out_always_comb = 0, errortime_block8_out_always_comb = 0;
  int errors_block8_out_always_ff = 0, errortime_block8_out_always_ff = 0;
  int errors_block9_q = 0, errortime_block9_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block3_in_hi(block3_in_hi),
    .block4_x_hi(block4_x_hi),
    .block5_in_hi(block5_in_hi),
    .block6_a_hi(block6_a_hi),
    .block6_b_hi(block6_b_hi),
    .block7_in_hi(block7_in_hi),
    .block9_d_hi(block9_d_hi),
    .block6_out_or_logical(block6_out_or_logical),
    .block7_out_and(block7_out_and),
    .block8_out_assign(block8_out_assign),
    .block8_out_always_comb(block8_out_always_comb),
    .block8_out_always_ff(block8_out_always_ff),
    .block9_q(block9_q)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block3_in_hi = 0;
    block4_x_hi = 0;
    block5_in_hi = 0;
    block6_a_hi = 0;
    block6_b_hi = 0;
    block7_in_hi = 0;
    block9_d_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block3_in_hi = $random;
      block4_x_hi = $random;
      block5_in_hi = $random;
      block6_a_hi = $random;
      block6_b_hi = $random;
      block7_in_hi = $random;
      block9_d_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block6_out_or_logical, block7_out_and, block8_out_assign, block8_out_always_comb, block8_out_always_ff, block9_q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block3_in_hi=%h, block4_x_hi=%h, block5_in_hi=%h, block6_a_hi=%h, block6_b_hi=%h, block7_in_hi=%h, block9_d_hi=%h. Got block6_out_or_logical=%h, block7_out_and=%h, block8_out_assign=%h, block8_out_always_comb=%h, block8_out_always_ff=%h, block9_q=%h. Expected block6_out_or_logical=%h, block7_out_and=%h, block8_out_assign=%h, block8_out_always_comb=%h, block8_out_always_ff=%h, block9_q=%h.", $time, reset, block1_a, block1_b, block3_in_hi, block4_x_hi, block5_in_hi, block6_a_hi, block6_b_hi, block7_in_hi, block9_d_hi, block6_out_or_logical, block7_out_and, block8_out_assign, block8_out_always_comb, block8_out_always_ff, block9_q, exp_now[12], exp_now[11], exp_now[10], exp_now[9], exp_now[8], exp_now[7:0]);
      end
    end
    if (exp_now[12] !== (exp_now[12] ^ block6_out_or_logical ^ exp_now[12])) begin
      if (errors_block6_out_or_logical == 0) errortime_block6_out_or_logical = $time;
      errors_block6_out_or_logical++;
    end
    if (exp_now[11] !== (exp_now[11] ^ block7_out_and ^ exp_now[11])) begin
      if (errors_block7_out_and == 0) errortime_block7_out_and = $time;
      errors_block7_out_and++;
    end
    if (exp_now[10] !== (exp_now[10] ^ block8_out_assign ^ exp_now[10])) begin
      if (errors_block8_out_assign == 0) errortime_block8_out_assign = $time;
      errors_block8_out_assign++;
    end
    if (exp_now[9] !== (exp_now[9] ^ block8_out_always_comb ^ exp_now[9])) begin
      if (errors_block8_out_always_comb == 0) errortime_block8_out_always_comb = $time;
      errors_block8_out_always_comb++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block8_out_always_ff ^ exp_now[8])) begin
      if (errors_block8_out_always_ff == 0) errortime_block8_out_always_ff = $time;
      errors_block8_out_always_ff++;
    end
    if (exp_now[7:0] !== (exp_now[7:0] ^ block9_q ^ exp_now[7:0])) begin
      if (errors_block9_q == 0) errortime_block9_q = $time;
      errors_block9_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_out_or_logical) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_or_logical", errors_block6_out_or_logical, errortime_block6_out_or_logical);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_or_logical");
    if (errors_block7_out_and) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out_and", errors_block7_out_and, errortime_block7_out_and);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out_and");
    if (errors_block8_out_assign) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_assign", errors_block8_out_assign, errortime_block8_out_assign);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_assign");
    if (errors_block8_out_always_comb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_always_comb", errors_block8_out_always_comb, errortime_block8_out_always_comb);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_always_comb");
    if (errors_block8_out_always_ff) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_always_ff", errors_block8_out_always_ff, errortime_block8_out_always_ff);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_always_ff");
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
