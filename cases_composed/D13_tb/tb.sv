`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_load;
  logic [511:0] block1_data;
  logic block3_bump_right;
  logic block3_ground;
  logic [253:0] block4_in_hi;
  logic block9_x1;
  logic block10_bump_left;
  logic block11_load;
  logic block11_ena_hi;
  logic [98:0] block11_data_hi;
  wire block10_walk_left_ref, block10_walk_left_dut;
  wire block10_digging_ref, block10_digging_dut;
  wire [99:0] block11_q_ref, block11_q_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block10_walk_left = 0, errortime_block10_walk_left = 0;
  int errors_block10_digging = 0, errortime_block10_digging = 0;
  int errors_block11_q = 0, errortime_block11_q = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_load(block1_load),
    .block1_data(block1_data),
    .block3_bump_right(block3_bump_right),
    .block3_ground(block3_ground),
    .block4_in_hi(block4_in_hi),
    .block9_x1(block9_x1),
    .block10_bump_left(~block10_bump_left),
    .block11_load(block11_load),
    .block11_ena_hi(block11_ena_hi),
    .block11_data_hi(block11_data_hi),
    .block10_walk_left(block10_walk_left_ref),
    .block10_digging(block10_digging_ref),
    .block11_q(block11_q_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_load(block1_load),
    .block1_data(block1_data),
    .block3_bump_right(block3_bump_right),
    .block3_ground(block3_ground),
    .block4_in_hi(block4_in_hi),
    .block9_x1(block9_x1),
    .block10_bump_left(block10_bump_left),
    .block11_load(block11_load),
    .block11_ena_hi(block11_ena_hi),
    .block11_data_hi(block11_data_hi),
    .block10_walk_left(block10_walk_left_dut),
    .block10_digging(block10_digging_dut),
    .block11_q(block11_q_dut)
  );

  initial begin
    reset = 1;
    block1_load = 0;
    block1_data = 0;
    block3_bump_right = 0;
    block3_ground = 0;
    block4_in_hi = 0;
    block9_x1 = 0;
    block10_bump_left = 0;
    block11_load = 0;
    block11_ena_hi = 0;
    block11_data_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_load = $random;
      block1_data = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block3_bump_right = $random;
      block3_ground = $random;
      block4_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block9_x1 = $random;
      block10_bump_left = $random;
      block11_load = $random;
      block11_ena_hi = $random;
      block11_data_hi = {$random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block10_walk_left_ref, block10_digging_ref, block11_q_ref} === ({block10_walk_left_ref, block10_digging_ref, block11_q_ref} ^ {block10_walk_left_dut, block10_digging_dut, block11_q_dut} ^ {block10_walk_left_ref, block10_digging_ref, block11_q_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block10_walk_left_ref !== (block10_walk_left_ref ^ block10_walk_left_dut ^ block10_walk_left_ref)) begin
      if (errors_block10_walk_left == 0) errortime_block10_walk_left = $time;
      errors_block10_walk_left++;
    end
    if (block10_digging_ref !== (block10_digging_ref ^ block10_digging_dut ^ block10_digging_ref)) begin
      if (errors_block10_digging == 0) errortime_block10_digging = $time;
      errors_block10_digging++;
    end
    if (block11_q_ref !== (block11_q_ref ^ block11_q_dut ^ block11_q_ref)) begin
      if (errors_block11_q == 0) errortime_block11_q = $time;
      errors_block11_q++;
    end
  end

  final begin
    if (errors_block10_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_walk_left", errors_block10_walk_left, errortime_block10_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block10_walk_left");
    if (errors_block10_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_digging", errors_block10_digging, errortime_block10_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block10_digging");
    if (errors_block11_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_q", errors_block11_q, errortime_block11_q);
    else $display("Hint: Output '%s' has no mismatches.", "block11_q");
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
