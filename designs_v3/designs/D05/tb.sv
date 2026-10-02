`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in;
  logic [3:0] block3_code_hi;
  logic [98:0] block4_in_hi;
  logic [2:0] block5_x_hi;
  logic [3:0] block6_in_hi;
  logic [7:0] block7_a;
  logic [6:0] block7_b_hi;
  logic block8_a;
  logic block8_c;
  logic block8_d;
  logic block9_j;
  logic block10_bump_right;
  wire block9_Q_ref, block9_Q_dut;
  wire block10_walk_left_ref, block10_walk_left_dut;
  wire block10_walk_right_ref, block10_walk_right_dut;
  wire block10_aaah_ref, block10_aaah_dut;
  wire block10_digging_ref, block10_digging_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block9_Q = 0, errortime_block9_Q = 0;
  int errors_block10_walk_left = 0, errortime_block10_walk_left = 0;
  int errors_block10_walk_right = 0, errortime_block10_walk_right = 0;
  int errors_block10_aaah = 0, errortime_block10_aaah = 0;
  int errors_block10_digging = 0, errortime_block10_digging = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block3_code_hi(block3_code_hi),
    .block4_in_hi(block4_in_hi),
    .block5_x_hi(block5_x_hi),
    .block6_in_hi(block6_in_hi),
    .block7_a(block7_a),
    .block7_b_hi(block7_b_hi),
    .block8_a(block8_a),
    .block8_c(block8_c),
    .block8_d(block8_d),
    .block9_j(block9_j),
    .block10_bump_right(block10_bump_right),
    .block9_Q(block9_Q_ref),
    .block10_walk_left(block10_walk_left_ref),
    .block10_walk_right(block10_walk_right_ref),
    .block10_aaah(block10_aaah_ref),
    .block10_digging(block10_digging_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block3_code_hi(block3_code_hi),
    .block4_in_hi(block4_in_hi),
    .block5_x_hi(block5_x_hi),
    .block6_in_hi(block6_in_hi),
    .block7_a(block7_a),
    .block7_b_hi(block7_b_hi),
    .block8_a(block8_a),
    .block8_c(block8_c),
    .block8_d(block8_d),
    .block9_j(block9_j),
    .block10_bump_right(block10_bump_right),
    .block9_Q(block9_Q_dut),
    .block10_walk_left(block10_walk_left_dut),
    .block10_walk_right(block10_walk_right_dut),
    .block10_aaah(block10_aaah_dut),
    .block10_digging(block10_digging_dut)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block3_code_hi = 0;
    block4_in_hi = 0;
    block5_x_hi = 0;
    block6_in_hi = 0;
    block7_a = 0;
    block7_b_hi = 0;
    block8_a = 0;
    block8_c = 0;
    block8_d = 0;
    block9_j = 0;
    block10_bump_right = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block3_code_hi = $random;
      block4_in_hi = {$random, $random, $random, $random};
      block5_x_hi = $random;
      block6_in_hi = $random;
      block7_a = $random;
      block7_b_hi = $random;
      block8_a = $random;
      block8_c = $random;
      block8_d = $random;
      block9_j = $random;
      block10_bump_right = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block9_Q_ref, block10_walk_left_ref, block10_walk_right_ref, block10_aaah_ref, block10_digging_ref} === ({block9_Q_ref, block10_walk_left_ref, block10_walk_right_ref, block10_aaah_ref, block10_digging_ref} ^ {block9_Q_dut, block10_walk_left_dut, block10_walk_right_dut, block10_aaah_dut, block10_digging_dut} ^ {block9_Q_ref, block10_walk_left_ref, block10_walk_right_ref, block10_aaah_ref, block10_digging_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block9_Q_ref !== (block9_Q_ref ^ block9_Q_dut ^ block9_Q_ref)) begin
      if (errors_block9_Q == 0) errortime_block9_Q = $time;
      errors_block9_Q++;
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
    if (errors_block9_Q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_Q", errors_block9_Q, errortime_block9_Q);
    else $display("Hint: Output '%s' has no mismatches.", "block9_Q");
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
