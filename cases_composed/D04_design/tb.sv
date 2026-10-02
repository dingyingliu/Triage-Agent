`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block1_c;
  logic block1_d;
  logic block1_e;
  logic [99:0] block2_data;
  logic block4_fan_on;
  logic [1:0] block5_in_hi;
  logic [2:0] block6_in_hi;
  logic [5:0] block7_d_hi;
  logic block8_p1c;
  logic block8_p2a;
  logic block9_A_hi;
  logic [1:0] block9_B;
  wire block8_p2y_ref, block8_p2y_dut;
  wire block9_z_ref, block9_z_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block8_p2y = 0, errortime_block8_p2y = 0;
  int errors_block9_z = 0, errortime_block9_z = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block1_e(block1_e),
    .block2_data(block2_data),
    .block4_fan_on(block4_fan_on),
    .block5_in_hi(block5_in_hi),
    .block6_in_hi(block6_in_hi),
    .block7_d_hi(block7_d_hi),
    .block8_p1c(block8_p1c),
    .block8_p2a(block8_p2a),
    .block9_A_hi(block9_A_hi),
    .block9_B(block9_B),
    .block8_p2y(block8_p2y_ref),
    .block9_z(block9_z_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block1_e(block1_e),
    .block2_data(block2_data),
    .block4_fan_on(block4_fan_on),
    .block5_in_hi(block5_in_hi),
    .block6_in_hi(block6_in_hi),
    .block7_d_hi(block7_d_hi),
    .block8_p1c(block8_p1c),
    .block8_p2a(block8_p2a),
    .block9_A_hi(block9_A_hi),
    .block9_B(block9_B),
    .block8_p2y(block8_p2y_dut),
    .block9_z(block9_z_dut)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block1_e = 0;
    block2_data = 0;
    block4_fan_on = 0;
    block5_in_hi = 0;
    block6_in_hi = 0;
    block7_d_hi = 0;
    block8_p1c = 0;
    block8_p2a = 0;
    block9_A_hi = 0;
    block9_B = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block1_d = $random;
      block1_e = $random;
      block2_data = {$random, $random, $random, $random};
      block4_fan_on = $random;
      block5_in_hi = $random;
      block6_in_hi = $random;
      block7_d_hi = $random;
      block8_p1c = $random;
      block8_p2a = $random;
      block9_A_hi = $random;
      block9_B = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block8_p2y_ref, block9_z_ref} === ({block8_p2y_ref, block9_z_ref} ^ {block8_p2y_dut, block9_z_dut} ^ {block8_p2y_ref, block9_z_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block8_p2y_ref !== (block8_p2y_ref ^ block8_p2y_dut ^ block8_p2y_ref)) begin
      if (errors_block8_p2y == 0) errortime_block8_p2y = $time;
      errors_block8_p2y++;
    end
    if (block9_z_ref !== (block9_z_ref ^ block9_z_dut ^ block9_z_ref)) begin
      if (errors_block9_z == 0) errortime_block9_z = $time;
      errors_block9_z++;
    end
  end

  final begin
    if (errors_block8_p2y) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_p2y", errors_block8_p2y, errortime_block8_p2y);
    else $display("Hint: Output '%s' has no mismatches.", "block8_p2y");
    if (errors_block9_z) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_z", errors_block9_z, errortime_block9_z);
    else $display("Hint: Output '%s' has no mismatches.", "block9_z");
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
