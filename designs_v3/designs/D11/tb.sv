`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block1_c;
  logic block1_d;
  logic [98:0] block2_in_hi;
  logic [14:0] block3_a_hi;
  logic [14:0] block3_b_hi;
  logic [14:0] block3_c_hi;
  logic [15:0] block3_d;
  logic [14:0] block3_e_hi;
  logic [15:0] block3_f;
  logic [14:0] block3_g_hi;
  logic [14:0] block3_h_hi;
  logic [14:0] block3_i_hi;
  logic [2:0] block3_sel_hi;
  logic [1007:0] block4_in_hi;
  logic [7:0] block4_sel;
  logic block6_c;
  logic block6_d;
  logic [6:0] block7_code_hi;
  logic [3:0] block8_a_hi;
  logic [7:0] block8_b;
  logic [2:0] block9_in_hi;
  wire block6_out_n_ref, block6_out_n_dut;
  wire [7:0] block8_s_ref, block8_s_dut;
  wire block8_overflow_ref, block8_overflow_dut;
  wire block9_out_and_ref, block9_out_and_dut;
  wire block9_out_or_ref, block9_out_or_dut;
  wire block9_out_xor_ref, block9_out_xor_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block6_out_n = 0, errortime_block6_out_n = 0;
  int errors_block8_s = 0, errortime_block8_s = 0;
  int errors_block8_overflow = 0, errortime_block8_overflow = 0;
  int errors_block9_out_and = 0, errortime_block9_out_and = 0;
  int errors_block9_out_or = 0, errortime_block9_out_or = 0;
  int errors_block9_out_xor = 0, errortime_block9_out_xor = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block2_in_hi(block2_in_hi),
    .block3_a_hi(block3_a_hi),
    .block3_b_hi(block3_b_hi),
    .block3_c_hi(block3_c_hi),
    .block3_d(block3_d),
    .block3_e_hi(block3_e_hi),
    .block3_f(block3_f),
    .block3_g_hi(block3_g_hi),
    .block3_h_hi(block3_h_hi),
    .block3_i_hi(block3_i_hi),
    .block3_sel_hi(block3_sel_hi),
    .block4_in_hi(block4_in_hi),
    .block4_sel(block4_sel),
    .block6_c(block6_c),
    .block6_d(block6_d),
    .block7_code_hi(block7_code_hi),
    .block8_a_hi(block8_a_hi),
    .block8_b(block8_b),
    .block9_in_hi(block9_in_hi),
    .block6_out_n(block6_out_n_ref),
    .block8_s(block8_s_ref),
    .block8_overflow(block8_overflow_ref),
    .block9_out_and(block9_out_and_ref),
    .block9_out_or(block9_out_or_ref),
    .block9_out_xor(block9_out_xor_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block2_in_hi(block2_in_hi),
    .block3_a_hi(block3_a_hi),
    .block3_b_hi(block3_b_hi),
    .block3_c_hi(block3_c_hi),
    .block3_d(block3_d),
    .block3_e_hi(block3_e_hi),
    .block3_f(block3_f),
    .block3_g_hi(block3_g_hi),
    .block3_h_hi(block3_h_hi),
    .block3_i_hi(block3_i_hi),
    .block3_sel_hi(block3_sel_hi),
    .block4_in_hi(block4_in_hi),
    .block4_sel(block4_sel),
    .block6_c(block6_c),
    .block6_d(block6_d),
    .block7_code_hi(block7_code_hi),
    .block8_a_hi(block8_a_hi),
    .block8_b(block8_b),
    .block9_in_hi(block9_in_hi),
    .block6_out_n(block6_out_n_dut),
    .block8_s(block8_s_dut),
    .block8_overflow(block8_overflow_dut),
    .block9_out_and(block9_out_and_dut),
    .block9_out_or(block9_out_or_dut),
    .block9_out_xor(block9_out_xor_dut)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block2_in_hi = 0;
    block3_a_hi = 0;
    block3_b_hi = 0;
    block3_c_hi = 0;
    block3_d = 0;
    block3_e_hi = 0;
    block3_f = 0;
    block3_g_hi = 0;
    block3_h_hi = 0;
    block3_i_hi = 0;
    block3_sel_hi = 0;
    block4_in_hi = 0;
    block4_sel = 0;
    block6_c = 0;
    block6_d = 0;
    block7_code_hi = 0;
    block8_a_hi = 0;
    block8_b = 0;
    block9_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block1_d = $random;
      block2_in_hi = {$random, $random, $random, $random};
      block3_a_hi = $random;
      block3_b_hi = $random;
      block3_c_hi = $random;
      block3_d = $random;
      block3_e_hi = $random;
      block3_f = $random;
      block3_g_hi = $random;
      block3_h_hi = $random;
      block3_i_hi = $random;
      block3_sel_hi = $random;
      block4_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block4_sel = $random;
      block6_c = $random;
      block6_d = $random;
      block7_code_hi = $random;
      block8_a_hi = $random;
      block8_b = $random;
      block9_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block6_out_n_ref, block8_s_ref, block8_overflow_ref, block9_out_and_ref, block9_out_or_ref, block9_out_xor_ref} === ({block6_out_n_ref, block8_s_ref, block8_overflow_ref, block9_out_and_ref, block9_out_or_ref, block9_out_xor_ref} ^ {block6_out_n_dut, block8_s_dut, block8_overflow_dut, block9_out_and_dut, block9_out_or_dut, block9_out_xor_dut} ^ {block6_out_n_ref, block8_s_ref, block8_overflow_ref, block9_out_and_ref, block9_out_or_ref, block9_out_xor_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block6_out_n_ref !== (block6_out_n_ref ^ block6_out_n_dut ^ block6_out_n_ref)) begin
      if (errors_block6_out_n == 0) errortime_block6_out_n = $time;
      errors_block6_out_n++;
    end
    if (block8_s_ref !== (block8_s_ref ^ block8_s_dut ^ block8_s_ref)) begin
      if (errors_block8_s == 0) errortime_block8_s = $time;
      errors_block8_s++;
    end
    if (block8_overflow_ref !== (block8_overflow_ref ^ block8_overflow_dut ^ block8_overflow_ref)) begin
      if (errors_block8_overflow == 0) errortime_block8_overflow = $time;
      errors_block8_overflow++;
    end
    if (block9_out_and_ref !== (block9_out_and_ref ^ block9_out_and_dut ^ block9_out_and_ref)) begin
      if (errors_block9_out_and == 0) errortime_block9_out_and = $time;
      errors_block9_out_and++;
    end
    if (block9_out_or_ref !== (block9_out_or_ref ^ block9_out_or_dut ^ block9_out_or_ref)) begin
      if (errors_block9_out_or == 0) errortime_block9_out_or = $time;
      errors_block9_out_or++;
    end
    if (block9_out_xor_ref !== (block9_out_xor_ref ^ block9_out_xor_dut ^ block9_out_xor_ref)) begin
      if (errors_block9_out_xor == 0) errortime_block9_out_xor = $time;
      errors_block9_out_xor++;
    end
  end

  final begin
    if (errors_block6_out_n) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_n", errors_block6_out_n, errortime_block6_out_n);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_n");
    if (errors_block8_s) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_s", errors_block8_s, errortime_block8_s);
    else $display("Hint: Output '%s' has no mismatches.", "block8_s");
    if (errors_block8_overflow) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_overflow", errors_block8_overflow, errortime_block8_overflow);
    else $display("Hint: Output '%s' has no mismatches.", "block8_overflow");
    if (errors_block9_out_and) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out_and", errors_block9_out_and, errortime_block9_out_and);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out_and");
    if (errors_block9_out_or) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out_or", errors_block9_out_or, errortime_block9_out_or);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out_or");
    if (errors_block9_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out_xor", errors_block9_out_xor, errortime_block9_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out_xor");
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
