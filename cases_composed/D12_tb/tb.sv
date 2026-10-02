`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [15:0] block1_a;
  logic [15:0] block1_b;
  logic [15:0] block1_c;
  logic [15:0] block1_d;
  logic [15:0] block1_e;
  logic [15:0] block1_f;
  logic [15:0] block1_g;
  logic [15:0] block1_h;
  logic [15:0] block1_i;
  logic [3:0] block1_sel;
  logic block2_load;
  logic [495:0] block2_data_hi;
  logic block4_j;
  logic [6:0] block8_code_hi;
  logic [6:0] block10_d_hi;
  wire block9_cout_ref, block9_cout_dut;
  wire [7:0] block10_q_ref, block10_q_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block9_cout = 0, errortime_block9_cout = 0;
  int errors_block10_q = 0, errortime_block10_q = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block1_e(block1_e),
    .block1_f(block1_f),
    .block1_g(block1_g),
    .block1_h(block1_h),
    .block1_i(block1_i),
    .block1_sel(block1_sel),
    .block2_load(block2_load),
    .block2_data_hi(block2_data_hi),
    .block4_j(block4_j),
    .block8_code_hi(block8_code_hi),
    .block10_d_hi(block8_code_hi),
    .block9_cout(block9_cout_ref),
    .block10_q(block10_q_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block1_e(block1_e),
    .block1_f(block1_f),
    .block1_g(block1_g),
    .block1_h(block1_h),
    .block1_i(block1_i),
    .block1_sel(block1_sel),
    .block2_load(block2_load),
    .block2_data_hi(block2_data_hi),
    .block4_j(block4_j),
    .block8_code_hi(block8_code_hi),
    .block10_d_hi(block10_d_hi),
    .block9_cout(block9_cout_dut),
    .block10_q(block10_q_dut)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block1_e = 0;
    block1_f = 0;
    block1_g = 0;
    block1_h = 0;
    block1_i = 0;
    block1_sel = 0;
    block2_load = 0;
    block2_data_hi = 0;
    block4_j = 0;
    block8_code_hi = 0;
    block10_d_hi = 0;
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
      block1_f = $random;
      block1_g = $random;
      block1_h = $random;
      block1_i = $random;
      block1_sel = $random;
      block2_load = $random;
      block2_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block4_j = $random;
      block8_code_hi = $random;
      block10_d_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block9_cout_ref, block10_q_ref} === ({block9_cout_ref, block10_q_ref} ^ {block9_cout_dut, block10_q_dut} ^ {block9_cout_ref, block10_q_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block9_cout_ref !== (block9_cout_ref ^ block9_cout_dut ^ block9_cout_ref)) begin
      if (errors_block9_cout == 0) errortime_block9_cout = $time;
      errors_block9_cout++;
    end
    if (block10_q_ref !== (block10_q_ref ^ block10_q_dut ^ block10_q_ref)) begin
      if (errors_block10_q == 0) errortime_block10_q = $time;
      errors_block10_q++;
    end
  end

  final begin
    if (errors_block9_cout) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_cout", errors_block9_cout, errortime_block9_cout);
    else $display("Hint: Output '%s' has no mismatches.", "block9_cout");
    if (errors_block10_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_q", errors_block10_q, errortime_block10_q);
    else $display("Hint: Output '%s' has no mismatches.", "block10_q");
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
