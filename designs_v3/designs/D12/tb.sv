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
  wire [2:0] block9_out_or_bitwise_ref, block9_out_or_bitwise_dut;
  wire block9_out_or_logical_ref, block9_out_or_logical_dut;
  wire [5:0] block9_out_not_ref, block9_out_not_dut;
  wire block10_walk_left_ref, block10_walk_left_dut;
  wire block10_walk_right_ref, block10_walk_right_dut;
  wire block10_aaah_ref, block10_aaah_dut;
  wire block10_digging_ref, block10_digging_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block9_out_or_bitwise = 0, errortime_block9_out_or_bitwise = 0;
  int errors_block9_out_or_logical = 0, errortime_block9_out_or_logical = 0;
  int errors_block9_out_not = 0, errortime_block9_out_not = 0;
  int errors_block10_walk_left = 0, errortime_block10_walk_left = 0;
  int errors_block10_walk_right = 0, errortime_block10_walk_right = 0;
  int errors_block10_aaah = 0, errortime_block10_aaah = 0;
  int errors_block10_digging = 0, errortime_block10_digging = 0;

  RefModule good1 (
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
    .block9_out_or_bitwise(block9_out_or_bitwise_ref),
    .block9_out_or_logical(block9_out_or_logical_ref),
    .block9_out_not(block9_out_not_ref),
    .block10_walk_left(block10_walk_left_ref),
    .block10_walk_right(block10_walk_right_ref),
    .block10_aaah(block10_aaah_ref),
    .block10_digging(block10_digging_ref)
  );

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
    .block9_out_or_bitwise(block9_out_or_bitwise_dut),
    .block9_out_or_logical(block9_out_or_logical_dut),
    .block9_out_not(block9_out_not_dut),
    .block10_walk_left(block10_walk_left_dut),
    .block10_walk_right(block10_walk_right_dut),
    .block10_aaah(block10_aaah_dut),
    .block10_digging(block10_digging_dut)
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
    $finish;
  end

  wire tb_match = ({block9_out_or_bitwise_ref, block9_out_or_logical_ref, block9_out_not_ref, block10_walk_left_ref, block10_walk_right_ref, block10_aaah_ref, block10_digging_ref} === ({block9_out_or_bitwise_ref, block9_out_or_logical_ref, block9_out_not_ref, block10_walk_left_ref, block10_walk_right_ref, block10_aaah_ref, block10_digging_ref} ^ {block9_out_or_bitwise_dut, block9_out_or_logical_dut, block9_out_not_dut, block10_walk_left_dut, block10_walk_right_dut, block10_aaah_dut, block10_digging_dut} ^ {block9_out_or_bitwise_ref, block9_out_or_logical_ref, block9_out_not_ref, block10_walk_left_ref, block10_walk_right_ref, block10_aaah_ref, block10_digging_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block9_out_or_bitwise_ref !== (block9_out_or_bitwise_ref ^ block9_out_or_bitwise_dut ^ block9_out_or_bitwise_ref)) begin
      if (errors_block9_out_or_bitwise == 0) errortime_block9_out_or_bitwise = $time;
      errors_block9_out_or_bitwise++;
    end
    if (block9_out_or_logical_ref !== (block9_out_or_logical_ref ^ block9_out_or_logical_dut ^ block9_out_or_logical_ref)) begin
      if (errors_block9_out_or_logical == 0) errortime_block9_out_or_logical = $time;
      errors_block9_out_or_logical++;
    end
    if (block9_out_not_ref !== (block9_out_not_ref ^ block9_out_not_dut ^ block9_out_not_ref)) begin
      if (errors_block9_out_not == 0) errortime_block9_out_not = $time;
      errors_block9_out_not++;
    end
    if (block10_walk_left_ref !== (block10_walk_left_ref ^ block10_walk_left_dut ^ block10_walk_left_ref)) begin
      if (errors_block10_walk_left == 0) errortime_block10_walk_left = $time;
      errors_block10_walk_left++;
    end
    if (block10_walk_right_ref !== (block10_walk_right_ref ^ block10_walk_right_dut ^ block10_walk_right_ref)) begin
      if (errors_block10_walk_right == 0) errortime_block10_walk_right = $time;
      errors_block10_walk_right++;
    end
    if (block10_aaah_ref !== (block10_aaah_ref ^ block10_aaah_dut ^ block10_aaah_ref)) begin
      if (errors_block10_aaah == 0) errortime_block10_aaah = $time;
      errors_block10_aaah++;
    end
    if (block10_digging_ref !== (block10_digging_ref ^ block10_digging_dut ^ block10_digging_ref)) begin
      if (errors_block10_digging == 0) errortime_block10_digging = $time;
      errors_block10_digging++;
    end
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
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", errors, clocks);
  end

  initial begin
    #1000000
    $display("TIMEOUT");
    $finish();
  end

endmodule
