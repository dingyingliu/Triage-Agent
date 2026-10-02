`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [7:0] block1_d;
  logic [7:0] block2_b;
  logic [246:0] block3_in_hi;
  logic block5_a;
  logic [6:0] block7_in_hi;
  wire block5_out_assign_ref, block5_out_assign_dut;
  wire block6_out_ref, block6_out_dut;
  wire [31:0] block7_out_ref, block7_out_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block5_out_assign = 0, errortime_block5_out_assign = 0;
  int errors_block6_out = 0, errortime_block6_out = 0;
  int errors_block7_out = 0, errortime_block7_out = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_d(block1_d),
    .block2_b(block2_b),
    .block3_in_hi(block3_in_hi),
    .block5_a(block5_a),
    .block7_in_hi(block7_in_hi),
    .block5_out_assign(block5_out_assign_ref),
    .block6_out(block6_out_ref),
    .block7_out(block7_out_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_d(block1_d),
    .block2_b(block2_b),
    .block3_in_hi(block3_in_hi),
    .block5_a(block5_a),
    .block7_in_hi(block7_in_hi),
    .block5_out_assign(block5_out_assign_dut),
    .block6_out(block6_out_dut),
    .block7_out(block7_out_dut)
  );

  initial begin
    reset = 1;
    block1_d = 0;
    block2_b = 0;
    block3_in_hi = 0;
    block5_a = 0;
    block7_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_d = $random;
      block2_b = $random;
      block3_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block5_a = $random;
      block7_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block5_out_assign_ref, block6_out_ref, block7_out_ref} === ({block5_out_assign_ref, block6_out_ref, block7_out_ref} ^ {block5_out_assign_dut, block6_out_dut, block7_out_dut} ^ {block5_out_assign_ref, block6_out_ref, block7_out_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block5_out_assign_ref !== (block5_out_assign_ref ^ block5_out_assign_dut ^ block5_out_assign_ref)) begin
      if (errors_block5_out_assign == 0) errortime_block5_out_assign = $time;
      errors_block5_out_assign++;
    end
    if (block6_out_ref !== (block6_out_ref ^ block6_out_dut ^ block6_out_ref)) begin
      if (errors_block6_out == 0) errortime_block6_out = $time;
      errors_block6_out++;
    end
    if (block7_out_ref !== (block7_out_ref ^ block7_out_dut ^ block7_out_ref)) begin
      if (errors_block7_out == 0) errortime_block7_out = $time;
      errors_block7_out++;
    end
  end

  final begin
    if (errors_block5_out_assign) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_assign", errors_block5_out_assign, errortime_block5_out_assign);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_assign");
    if (errors_block6_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out", errors_block6_out, errortime_block6_out);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out");
    if (errors_block7_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out", errors_block7_out, errortime_block7_out);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out");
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
