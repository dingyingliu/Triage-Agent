`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [2:0] block1_in;
  logic [97:0] block2_in_hi;
  logic [6:0] block5_a_hi;
  logic [6:0] block5_b_hi;
  logic [5:0] block5_c_hi;
  logic [6:0] block5_d_hi;
  logic block6_bump_left;
  logic block6_bump_right;
  logic [6:0] block8_d_hi;
  wire block6_walk_right;
  wire block6_aaah;
  wire block6_digging;
  wire [7:0] block8_q;

  // expected outputs {block6_walk_right, block6_aaah, block6_digging, block8_q}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [19:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [19:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_walk_right = 0, errortime_block6_walk_right = 0;
  int errors_block6_aaah = 0, errortime_block6_aaah = 0;
  int errors_block6_digging = 0, errortime_block6_digging = 0;
  int errors_block8_q = 0, errortime_block8_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_in_hi(block2_in_hi),
    .block5_a_hi(block5_a_hi),
    .block5_b_hi(block5_b_hi),
    .block5_c_hi(block5_c_hi),
    .block5_d_hi(block5_d_hi),
    .block6_bump_left(block6_bump_left),
    .block6_bump_right(block6_bump_right),
    .block8_d_hi(block8_d_hi),
    .block6_walk_right(block6_walk_right),
    .block6_aaah(block6_aaah),
    .block6_digging(block6_digging),
    .block8_q(block8_q)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_in_hi = 0;
    block5_a_hi = 0;
    block5_b_hi = 0;
    block5_c_hi = 0;
    block5_d_hi = 0;
    block6_bump_left = 0;
    block6_bump_right = 0;
    block8_d_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_in_hi = {$random, $random, $random, $random};
      block5_a_hi = $random;
      block5_b_hi = $random;
      block5_c_hi = $random;
      block5_d_hi = $random;
      block6_bump_left = $random;
      block6_bump_right = $random;
      block8_d_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block6_walk_right}, {3'b0, block6_aaah}, {3'b0, block6_digging}, block8_q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block2_in_hi=%h, block5_a_hi=%h, block5_b_hi=%h, block5_c_hi=%h, block5_d_hi=%h, block6_bump_left=%h, block6_bump_right=%h, block8_d_hi=%h. Got block6_walk_right=%h, block6_aaah=%h, block6_digging=%h, block8_q=%h. Expected block6_walk_right=%h, block6_aaah=%h, block6_digging=%h, block8_q=%h.", $time, reset, block1_in, block2_in_hi, block5_a_hi, block5_b_hi, block5_c_hi, block5_d_hi, block6_bump_left, block6_bump_right, block8_d_hi, block6_walk_right, block6_aaah, block6_digging, block8_q, exp_now[16], exp_now[12], exp_now[8], exp_now[7:0]);
      end
    end
    if (exp_now[16] !== (exp_now[16] ^ block6_walk_right ^ exp_now[16])) begin
      if (errors_block6_walk_right == 0) errortime_block6_walk_right = $time;
      errors_block6_walk_right++;
    end
    if (exp_now[12] !== (exp_now[12] ^ block6_aaah ^ exp_now[12])) begin
      if (errors_block6_aaah == 0) errortime_block6_aaah = $time;
      errors_block6_aaah++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block6_digging ^ exp_now[8])) begin
      if (errors_block6_digging == 0) errortime_block6_digging = $time;
      errors_block6_digging++;
    end
    if (exp_now[7:0] !== (exp_now[7:0] ^ block8_q ^ exp_now[7:0])) begin
      if (errors_block8_q == 0) errortime_block8_q = $time;
      errors_block8_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_walk_right", errors_block6_walk_right, errortime_block6_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block6_walk_right");
    if (errors_block6_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_aaah", errors_block6_aaah, errortime_block6_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block6_aaah");
    if (errors_block6_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_digging", errors_block6_digging, errortime_block6_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block6_digging");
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
