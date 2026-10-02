`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [2:0] block1_a;
  logic block3_bump_right;
  logic [510:0] block4_data_hi;
  logic [6:0] block5_in_hi;
  logic [2:0] block6_x_hi;
  logic [98:0] block7_in_hi;
  logic block10_b;
  logic block11_bump_left;
  wire [7:0] block8_q_ref, block8_q_dut;
  wire block10_state_ref, block10_state_dut;
  wire block11_walk_left_ref, block11_walk_left_dut;
  wire block11_walk_right_ref, block11_walk_right_dut;
  wire block11_aaah_ref, block11_aaah_dut;
  wire block11_digging_ref, block11_digging_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block8_q = 0, errortime_block8_q = 0;
  int errors_block10_state = 0, errortime_block10_state = 0;
  int errors_block11_walk_left = 0, errortime_block11_walk_left = 0;
  int errors_block11_walk_right = 0, errortime_block11_walk_right = 0;
  int errors_block11_aaah = 0, errortime_block11_aaah = 0;
  int errors_block11_digging = 0, errortime_block11_digging = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block3_bump_right(block3_bump_right),
    .block4_data_hi(block4_data_hi),
    .block5_in_hi(block5_in_hi),
    .block6_x_hi(block6_x_hi),
    .block7_in_hi(block7_in_hi),
    .block10_b(block10_b),
    .block11_bump_left(block11_bump_left),
    .block8_q(block8_q_ref),
    .block10_state(block10_state_ref),
    .block11_walk_left(block11_walk_left_ref),
    .block11_walk_right(block11_walk_right_ref),
    .block11_aaah(block11_aaah_ref),
    .block11_digging(block11_digging_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block3_bump_right(block3_bump_right),
    .block4_data_hi(block4_data_hi),
    .block5_in_hi(block5_in_hi),
    .block6_x_hi(block6_x_hi),
    .block7_in_hi(block7_in_hi),
    .block10_b(block10_b),
    .block11_bump_left(block11_bump_left),
    .block8_q(block8_q_dut),
    .block10_state(block10_state_dut),
    .block11_walk_left(block11_walk_left_dut),
    .block11_walk_right(block11_walk_right_dut),
    .block11_aaah(block11_aaah_dut),
    .block11_digging(block11_digging_dut)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block3_bump_right = 0;
    block4_data_hi = 0;
    block5_in_hi = 0;
    block6_x_hi = 0;
    block7_in_hi = 0;
    block10_b = 0;
    block11_bump_left = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block3_bump_right = $random;
      block4_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block5_in_hi = $random;
      block6_x_hi = $random;
      block7_in_hi = {$random, $random, $random, $random};
      block10_b = $random;
      block11_bump_left = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block8_q_ref, block10_state_ref, block11_walk_left_ref, block11_walk_right_ref, block11_aaah_ref, block11_digging_ref} === ({block8_q_ref, block10_state_ref, block11_walk_left_ref, block11_walk_right_ref, block11_aaah_ref, block11_digging_ref} ^ {block8_q_dut, block10_state_dut, block11_walk_left_dut, block11_walk_right_dut, block11_aaah_dut, block11_digging_dut} ^ {block8_q_ref, block10_state_ref, block11_walk_left_ref, block11_walk_right_ref, block11_aaah_ref, block11_digging_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block8_q_ref !== (block8_q_ref ^ block8_q_dut ^ block8_q_ref)) begin
      if (errors_block8_q == 0) errortime_block8_q = $time;
      errors_block8_q++;
    end
    if (block10_state_ref !== (block10_state_ref ^ block10_state_dut ^ block10_state_ref)) begin
      if (errors_block10_state == 0) errortime_block10_state = $time;
      errors_block10_state++;
    end
    if (block11_walk_left_ref !== (block11_walk_left_ref ^ block11_walk_left_dut ^ block11_walk_left_ref)) begin
      if (errors_block11_walk_left == 0) errortime_block11_walk_left = $time;
      errors_block11_walk_left++;
    end
    if (block11_walk_right_ref !== (block11_walk_right_ref ^ block11_walk_right_dut ^ block11_walk_right_ref)) begin
      if (errors_block11_walk_right == 0) errortime_block11_walk_right = $time;
      errors_block11_walk_right++;
    end
    if (block11_aaah_ref !== (block11_aaah_ref ^ block11_aaah_dut ^ block11_aaah_ref)) begin
      if (errors_block11_aaah == 0) errortime_block11_aaah = $time;
      errors_block11_aaah++;
    end
    if (block11_digging_ref !== (block11_digging_ref ^ block11_digging_dut ^ block11_digging_ref)) begin
      if (errors_block11_digging == 0) errortime_block11_digging = $time;
      errors_block11_digging++;
    end
  end

  final begin
    if (errors_block8_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_q", errors_block8_q, errortime_block8_q);
    else $display("Hint: Output '%s' has no mismatches.", "block8_q");
    if (errors_block10_state) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_state", errors_block10_state, errortime_block10_state);
    else $display("Hint: Output '%s' has no mismatches.", "block10_state");
    if (errors_block11_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_walk_left", errors_block11_walk_left, errortime_block11_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block11_walk_left");
    if (errors_block11_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_walk_right", errors_block11_walk_right, errortime_block11_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block11_walk_right");
    if (errors_block11_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_aaah", errors_block11_aaah, errortime_block11_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block11_aaah");
    if (errors_block11_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_digging", errors_block11_digging, errortime_block11_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block11_digging");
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
