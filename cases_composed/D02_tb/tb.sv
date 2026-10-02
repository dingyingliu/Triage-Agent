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
  logic block2_bump_right;
  logic block2_ground;
  logic [253:0] block3_in_hi;
  logic [2:0] block5_in_hi;
  logic [6:0] block7_code_hi;
  wire block6_out_n_ref, block6_out_n_dut;
  wire [3:0] block7_out_ref, block7_out_dut;
  wire block7_valid_ref, block7_valid_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block6_out_n = 0, errortime_block6_out_n = 0;
  int errors_block7_out = 0, errortime_block7_out = 0;
  int errors_block7_valid = 0, errortime_block7_valid = 0;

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
    .block2_bump_right(block2_bump_right),
    .block2_ground(block2_ground),
    .block3_in_hi(block3_in_hi),
    .block5_in_hi(block5_in_hi),
    .block7_code_hi(block7_code_hi),
    .block6_out_n(block6_out_n_ref),
    .block7_out(block7_out_ref),
    .block7_valid(block7_valid_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block1_e(block1_c),
    .block1_f(block1_f),
    .block1_g(block1_g),
    .block1_h(block1_h),
    .block1_i(block1_i),
    .block1_sel(block1_sel),
    .block2_bump_right(block2_bump_right),
    .block2_ground(block2_ground),
    .block3_in_hi(block3_in_hi),
    .block5_in_hi(block5_in_hi),
    .block7_code_hi(block7_code_hi),
    .block6_out_n(block6_out_n_dut),
    .block7_out(block7_out_dut),
    .block7_valid(block7_valid_dut)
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
    block2_bump_right = 0;
    block2_ground = 0;
    block3_in_hi = 0;
    block5_in_hi = 0;
    block7_code_hi = 0;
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
      block2_bump_right = $random;
      block2_ground = $random;
      block3_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block5_in_hi = $random;
      block7_code_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block6_out_n_ref, block7_out_ref, block7_valid_ref} === ({block6_out_n_ref, block7_out_ref, block7_valid_ref} ^ {block6_out_n_dut, block7_out_dut, block7_valid_dut} ^ {block6_out_n_ref, block7_out_ref, block7_valid_ref}));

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
    if (block7_out_ref !== (block7_out_ref ^ block7_out_dut ^ block7_out_ref)) begin
      if (errors_block7_out == 0) errortime_block7_out = $time;
      errors_block7_out++;
    end
    if (block7_valid_ref !== (block7_valid_ref ^ block7_valid_dut ^ block7_valid_ref)) begin
      if (errors_block7_valid == 0) errortime_block7_valid = $time;
      errors_block7_valid++;
    end
  end

  final begin
    if (errors_block6_out_n) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_n", errors_block6_out_n, errortime_block6_out_n);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_n");
    if (errors_block7_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out", errors_block7_out, errortime_block7_out);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out");
    if (errors_block7_valid) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_valid", errors_block7_valid, errortime_block7_valid);
    else $display("Hint: Output '%s' has no mismatches.", "block7_valid");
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
