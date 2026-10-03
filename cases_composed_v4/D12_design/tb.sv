`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [7:0] block1_a;
  logic [7:0] block1_b;
  logic [7:0] block1_c;
  logic [7:0] block1_d;
  logic [246:0] block2_in_hi;
  logic [91:0] block3_in_hi;
  logic block4_predict_valid;
  logic block4_predict_taken;
  logic block6_bump_left;
  logic block7_b;
  logic block8_x;
  logic [1:0] block9_a_hi;
  logic [1:0] block9_b_hi;
  logic block10_bump_right;
  wire [2:0] block9_out_or_bitwise;
  wire block9_out_or_logical;
  wire [5:0] block9_out_not;
  wire block10_walk_left;
  wire block10_walk_right;
  wire block10_aaah;
  wire block10_digging;

  // expected outputs {block9_out_or_bitwise, block9_out_or_logical, block9_out_not, block10_walk_left, block10_walk_right, block10_aaah, block10_digging}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [31:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [31:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block9_out_or_bitwise = 0, errortime_block9_out_or_bitwise = 0;
  int errors_block9_out_or_logical = 0, errortime_block9_out_or_logical = 0;
  int errors_block9_out_not = 0, errortime_block9_out_not = 0;
  int errors_block10_walk_left = 0, errortime_block10_walk_left = 0;
  int errors_block10_walk_right = 0, errortime_block10_walk_right = 0;
  int errors_block10_aaah = 0, errortime_block10_aaah = 0;
  int errors_block10_digging = 0, errortime_block10_digging = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block2_in_hi(block2_in_hi),
    .block3_in_hi(block3_in_hi),
    .block4_predict_valid(block4_predict_valid),
    .block4_predict_taken(block4_predict_taken),
    .block6_bump_left(block6_bump_left),
    .block7_b(block7_b),
    .block8_x(block8_x),
    .block9_a_hi(block9_a_hi),
    .block9_b_hi(block9_b_hi),
    .block10_bump_right(block10_bump_right),
    .block9_out_or_bitwise(block9_out_or_bitwise),
    .block9_out_or_logical(block9_out_or_logical),
    .block9_out_not(block9_out_not),
    .block10_walk_left(block10_walk_left),
    .block10_walk_right(block10_walk_right),
    .block10_aaah(block10_aaah),
    .block10_digging(block10_digging)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block2_in_hi = 0;
    block3_in_hi = 0;
    block4_predict_valid = 0;
    block4_predict_taken = 0;
    block6_bump_left = 0;
    block7_b = 0;
    block8_x = 0;
    block9_a_hi = 0;
    block9_b_hi = 0;
    block10_bump_right = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block1_d = $random;
      block2_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block3_in_hi = {$random, $random, $random};
      block4_predict_valid = $random;
      block4_predict_taken = $random;
      block6_bump_left = $random;
      block7_b = $random;
      block8_x = $random;
      block9_a_hi = $random;
      block9_b_hi = $random;
      block10_bump_right = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{1'b0, block9_out_or_bitwise}, {3'b0, block9_out_or_logical}, {2'b0, block9_out_not}, {3'b0, block10_walk_left}, {3'b0, block10_walk_right}, {3'b0, block10_aaah}, {3'b0, block10_digging}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block1_c=%h, block1_d=%h, block2_in_hi=%h, block3_in_hi=%h, block4_predict_valid=%h, block4_predict_taken=%h, block6_bump_left=%h, block7_b=%h, block8_x=%h, block9_a_hi=%h, block9_b_hi=%h, block10_bump_right=%h. Got block9_out_or_bitwise=%h, block9_out_or_logical=%h, block9_out_not=%h, block10_walk_left=%h, block10_walk_right=%h, block10_aaah=%h, block10_digging=%h. Expected block9_out_or_bitwise=%h, block9_out_or_logical=%h, block9_out_not=%h, block10_walk_left=%h, block10_walk_right=%h, block10_aaah=%h, block10_digging=%h.", $time, reset, block1_a, block1_b, block1_c, block1_d, block2_in_hi, block3_in_hi, block4_predict_valid, block4_predict_taken, block6_bump_left, block7_b, block8_x, block9_a_hi, block9_b_hi, block10_bump_right, block9_out_or_bitwise, block9_out_or_logical, block9_out_not, block10_walk_left, block10_walk_right, block10_aaah, block10_digging, exp_now[30:28], exp_now[24], exp_now[21:16], exp_now[12], exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[30:28] !== (exp_now[30:28] ^ block9_out_or_bitwise ^ exp_now[30:28])) begin
      if (errors_block9_out_or_bitwise == 0) errortime_block9_out_or_bitwise = $time;
      errors_block9_out_or_bitwise++;
    end
    if (exp_now[24] !== (exp_now[24] ^ block9_out_or_logical ^ exp_now[24])) begin
      if (errors_block9_out_or_logical == 0) errortime_block9_out_or_logical = $time;
      errors_block9_out_or_logical++;
    end
    if (exp_now[21:16] !== (exp_now[21:16] ^ block9_out_not ^ exp_now[21:16])) begin
      if (errors_block9_out_not == 0) errortime_block9_out_not = $time;
      errors_block9_out_not++;
    end
    if (exp_now[12] !== (exp_now[12] ^ block10_walk_left ^ exp_now[12])) begin
      if (errors_block10_walk_left == 0) errortime_block10_walk_left = $time;
      errors_block10_walk_left++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block10_walk_right ^ exp_now[8])) begin
      if (errors_block10_walk_right == 0) errortime_block10_walk_right = $time;
      errors_block10_walk_right++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block10_aaah ^ exp_now[4])) begin
      if (errors_block10_aaah == 0) errortime_block10_aaah = $time;
      errors_block10_aaah++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block10_digging ^ exp_now[0])) begin
      if (errors_block10_digging == 0) errortime_block10_digging = $time;
      errors_block10_digging++;
    end
    clocks++;
  end

  final begin
    if (errors_block9_out_or_bitwise) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out_or_bitwise", errors_block9_out_or_bitwise, errortime_block9_out_or_bitwise);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out_or_bitwise");
    if (errors_block9_out_or_logical) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out_or_logical", errors_block9_out_or_logical, errortime_block9_out_or_logical);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out_or_logical");
    if (errors_block9_out_not) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out_not", errors_block9_out_not, errortime_block9_out_not);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out_not");
    if (errors_block10_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_walk_left", errors_block10_walk_left, errortime_block10_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block10_walk_left");
    if (errors_block10_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_walk_right", errors_block10_walk_right, errortime_block10_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block10_walk_right");
    if (errors_block10_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_aaah", errors_block10_aaah, errortime_block10_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block10_aaah");
    if (errors_block10_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_digging", errors_block10_digging, errortime_block10_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block10_digging");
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
