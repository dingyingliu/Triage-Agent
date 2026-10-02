`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [99:0] block1_in;
  logic [6:0] block5_in_hi;
  logic block7_A_hi;
  logic [1:0] block7_B;
  wire block6_walk_left_ref, block6_walk_left_dut;
  wire block7_z_ref, block7_z_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block6_walk_left = 0, errortime_block6_walk_left = 0;
  int errors_block7_z = 0, errortime_block7_z = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block5_in_hi(block5_in_hi),
    .block7_A_hi(block7_A_hi),
    .block7_B(block7_B),
    .block6_walk_left(block6_walk_left_ref),
    .block7_z(block7_z_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block5_in_hi(block5_in_hi),
    .block7_A_hi(block7_A_hi),
    .block7_B(block7_B),
    .block6_walk_left(block6_walk_left_dut),
    .block7_z(block7_z_dut)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block5_in_hi = 0;
    block7_A_hi = 0;
    block7_B = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = {$random, $random, $random, $random};
      block5_in_hi = $random;
      block7_A_hi = $random;
      block7_B = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block6_walk_left_ref, block7_z_ref} === ({block6_walk_left_ref, block7_z_ref} ^ {block6_walk_left_dut, block7_z_dut} ^ {block6_walk_left_ref, block7_z_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block6_walk_left_ref !== (block6_walk_left_ref ^ block6_walk_left_dut ^ block6_walk_left_ref)) begin
      if (errors_block6_walk_left == 0) errortime_block6_walk_left = $time;
      errors_block6_walk_left++;
    end
    if (block7_z_ref !== (block7_z_ref ^ block7_z_dut ^ block7_z_ref)) begin
      if (errors_block7_z == 0) errortime_block7_z = $time;
      errors_block7_z++;
    end
  end

  final begin
    if (errors_block6_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_walk_left", errors_block6_walk_left, errortime_block6_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block6_walk_left");
    if (errors_block7_z) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_z", errors_block7_z, errortime_block7_z);
    else $display("Hint: Output '%s' has no mismatches.", "block7_z");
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
