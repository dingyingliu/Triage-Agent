`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [31:0] block1_in;
  logic block2_b;
  logic block2_d;
  logic [1:0] block3_a_hi;
  logic block4_d;
  logic block5_too_hot;
  logic [6:0] block6_in_hi;
  logic block8_ground;
  logic [253:0] block9_in_hi;
  wire block8_walk_left_ref, block8_walk_left_dut;
  wire block8_walk_right_ref, block8_walk_right_dut;
  wire block8_digging_ref, block8_digging_dut;
  wire [7:0] block9_out_ref, block9_out_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block8_walk_left = 0, errortime_block8_walk_left = 0;
  int errors_block8_walk_right = 0, errortime_block8_walk_right = 0;
  int errors_block8_digging = 0, errortime_block8_digging = 0;
  int errors_block9_out = 0, errortime_block9_out = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_b(block2_b),
    .block2_d(block2_d),
    .block3_a_hi(block3_a_hi),
    .block4_d(block4_d),
    .block5_too_hot(block5_too_hot),
    .block6_in_hi(block6_in_hi),
    .block8_ground(block8_ground),
    .block9_in_hi(block9_in_hi),
    .block8_walk_left(block8_walk_left_ref),
    .block8_walk_right(block8_walk_right_ref),
    .block8_digging(block8_digging_ref),
    .block9_out(block9_out_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_b(block2_b),
    .block2_d(block2_d),
    .block3_a_hi(block3_a_hi),
    .block4_d(block4_d),
    .block5_too_hot(block5_too_hot),
    .block6_in_hi(block6_in_hi),
    .block8_ground(block8_ground),
    .block9_in_hi(block9_in_hi),
    .block8_walk_left(block8_walk_left_dut),
    .block8_walk_right(block8_walk_right_dut),
    .block8_digging(block8_digging_dut),
    .block9_out(block9_out_dut)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_b = 0;
    block2_d = 0;
    block3_a_hi = 0;
    block4_d = 0;
    block5_too_hot = 0;
    block6_in_hi = 0;
    block8_ground = 0;
    block9_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_b = $random;
      block2_d = $random;
      block3_a_hi = $random;
      block4_d = $random;
      block5_too_hot = $random;
      block6_in_hi = $random;
      block8_ground = $random;
      block9_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block8_walk_left_ref, block8_walk_right_ref, block8_digging_ref, block9_out_ref} === ({block8_walk_left_ref, block8_walk_right_ref, block8_digging_ref, block9_out_ref} ^ {block8_walk_left_dut, block8_walk_right_dut, block8_digging_dut, block9_out_dut} ^ {block8_walk_left_ref, block8_walk_right_ref, block8_digging_ref, block9_out_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block8_walk_left_ref !== (block8_walk_left_ref ^ block8_walk_left_dut ^ block8_walk_left_ref)) begin
      if (errors_block8_walk_left == 0) errortime_block8_walk_left = $time;
      errors_block8_walk_left++;
    end
    if (block8_walk_right_ref !== (block8_walk_right_ref ^ block8_walk_right_dut ^ block8_walk_right_ref)) begin
      if (errors_block8_walk_right == 0) errortime_block8_walk_right = $time;
      errors_block8_walk_right++;
    end
    if (block8_digging_ref !== (block8_digging_ref ^ block8_digging_dut ^ block8_digging_ref)) begin
      if (errors_block8_digging == 0) errortime_block8_digging = $time;
      errors_block8_digging++;
    end
    if (block9_out_ref !== (block9_out_ref ^ block9_out_dut ^ block9_out_ref)) begin
      if (errors_block9_out == 0) errortime_block9_out = $time;
      errors_block9_out++;
    end
  end

  final begin
    if (errors_block8_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_walk_left", errors_block8_walk_left, errortime_block8_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block8_walk_left");
    if (errors_block8_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_walk_right", errors_block8_walk_right, errortime_block8_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block8_walk_right");
    if (errors_block8_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_digging", errors_block8_digging, errortime_block8_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block8_digging");
    if (errors_block9_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out", errors_block9_out, errortime_block9_out);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out");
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
