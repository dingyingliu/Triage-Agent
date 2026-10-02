`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic [6:0] block3_in_hi;
  logic [2:0] block4_x_hi;
  logic [2:0] block5_in_hi;
  logic block6_a_hi;
  logic [1:0] block6_b_hi;
  logic block7_in_hi;
  logic [6:0] block9_d_hi;
  wire block6_out_or_logical_ref, block6_out_or_logical_dut;
  wire block7_out_and_ref, block7_out_and_dut;
  wire block8_out_assign_ref, block8_out_assign_dut;
  wire block8_out_always_comb_ref, block8_out_always_comb_dut;
  wire block8_out_always_ff_ref, block8_out_always_ff_dut;
  wire [7:0] block9_q_ref, block9_q_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block6_out_or_logical = 0, errortime_block6_out_or_logical = 0;
  int errors_block7_out_and = 0, errortime_block7_out_and = 0;
  int errors_block8_out_assign = 0, errortime_block8_out_assign = 0;
  int errors_block8_out_always_comb = 0, errortime_block8_out_always_comb = 0;
  int errors_block8_out_always_ff = 0, errortime_block8_out_always_ff = 0;
  int errors_block9_q = 0, errortime_block9_q = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block3_in_hi(block3_in_hi),
    .block4_x_hi(block4_x_hi),
    .block5_in_hi(block5_in_hi),
    .block6_a_hi(block6_a_hi),
    .block6_b_hi(block6_b_hi),
    .block7_in_hi(block7_in_hi),
    .block9_d_hi(block9_d_hi),
    .block6_out_or_logical(block6_out_or_logical_ref),
    .block7_out_and(block7_out_and_ref),
    .block8_out_assign(block8_out_assign_ref),
    .block8_out_always_comb(block8_out_always_comb_ref),
    .block8_out_always_ff(block8_out_always_ff_ref),
    .block9_q(block9_q_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block3_in_hi(block3_in_hi),
    .block4_x_hi(block4_x_hi),
    .block5_in_hi(block5_in_hi),
    .block6_a_hi(block6_a_hi),
    .block6_b_hi(block6_b_hi),
    .block7_in_hi(block7_in_hi),
    .block9_d_hi(~block9_d_hi),
    .block6_out_or_logical(block6_out_or_logical_dut),
    .block7_out_and(block7_out_and_dut),
    .block8_out_assign(block8_out_assign_dut),
    .block8_out_always_comb(block8_out_always_comb_dut),
    .block8_out_always_ff(block8_out_always_ff_dut),
    .block9_q(block9_q_dut)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block3_in_hi = 0;
    block4_x_hi = 0;
    block5_in_hi = 0;
    block6_a_hi = 0;
    block6_b_hi = 0;
    block7_in_hi = 0;
    block9_d_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block3_in_hi = $random;
      block4_x_hi = $random;
      block5_in_hi = $random;
      block6_a_hi = $random;
      block6_b_hi = $random;
      block7_in_hi = $random;
      block9_d_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block6_out_or_logical_ref, block7_out_and_ref, block8_out_assign_ref, block8_out_always_comb_ref, block8_out_always_ff_ref, block9_q_ref} === ({block6_out_or_logical_ref, block7_out_and_ref, block8_out_assign_ref, block8_out_always_comb_ref, block8_out_always_ff_ref, block9_q_ref} ^ {block6_out_or_logical_dut, block7_out_and_dut, block8_out_assign_dut, block8_out_always_comb_dut, block8_out_always_ff_dut, block9_q_dut} ^ {block6_out_or_logical_ref, block7_out_and_ref, block8_out_assign_ref, block8_out_always_comb_ref, block8_out_always_ff_ref, block9_q_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block6_out_or_logical_ref !== (block6_out_or_logical_ref ^ block6_out_or_logical_dut ^ block6_out_or_logical_ref)) begin
      if (errors_block6_out_or_logical == 0) errortime_block6_out_or_logical = $time;
      errors_block6_out_or_logical++;
    end
    if (block7_out_and_ref !== (block7_out_and_ref ^ block7_out_and_dut ^ block7_out_and_ref)) begin
      if (errors_block7_out_and == 0) errortime_block7_out_and = $time;
      errors_block7_out_and++;
    end
    if (block8_out_assign_ref !== (block8_out_assign_ref ^ block8_out_assign_dut ^ block8_out_assign_ref)) begin
      if (errors_block8_out_assign == 0) errortime_block8_out_assign = $time;
      errors_block8_out_assign++;
    end
    if (block8_out_always_comb_ref !== (block8_out_always_comb_ref ^ block8_out_always_comb_dut ^ block8_out_always_comb_ref)) begin
      if (errors_block8_out_always_comb == 0) errortime_block8_out_always_comb = $time;
      errors_block8_out_always_comb++;
    end
    if (block8_out_always_ff_ref !== (block8_out_always_ff_ref ^ block8_out_always_ff_dut ^ block8_out_always_ff_ref)) begin
      if (errors_block8_out_always_ff == 0) errortime_block8_out_always_ff = $time;
      errors_block8_out_always_ff++;
    end
    if (block9_q_ref !== (block9_q_ref ^ block9_q_dut ^ block9_q_ref)) begin
      if (errors_block9_q == 0) errortime_block9_q = $time;
      errors_block9_q++;
    end
  end

  final begin
    if (errors_block6_out_or_logical) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_or_logical", errors_block6_out_or_logical, errortime_block6_out_or_logical);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_or_logical");
    if (errors_block7_out_and) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out_and", errors_block7_out_and, errortime_block7_out_and);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out_and");
    if (errors_block8_out_assign) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_assign", errors_block8_out_assign, errortime_block8_out_assign);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_assign");
    if (errors_block8_out_always_comb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_always_comb", errors_block8_out_always_comb, errortime_block8_out_always_comb);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_always_comb");
    if (errors_block8_out_always_ff) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_always_ff", errors_block8_out_always_ff, errortime_block8_out_always_ff);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_always_ff");
    if (errors_block9_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_q", errors_block9_q, errortime_block9_q);
    else $display("Hint: Output '%s' has no mismatches.", "block9_q");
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
