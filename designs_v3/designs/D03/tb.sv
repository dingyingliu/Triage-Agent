`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in1;
  logic block1_in2;
  logic block1_in3;
  logic [1:0] block2_in_hi;
  logic [5:0] block3_d_hi;
  logic block6_mode;
  logic block6_too_cold;
  logic block6_too_hot;
  logic block7_A_hi;
  logic block7_B_hi;
  logic block8_c;
  wire block5_out_always_comb_ref, block5_out_always_comb_dut;
  wire block8_q_ref, block8_q_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block5_out_always_comb = 0, errortime_block5_out_always_comb = 0;
  int errors_block8_q = 0, errortime_block8_q = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_in1(block1_in1),
    .block1_in2(block1_in2),
    .block1_in3(block1_in3),
    .block2_in_hi(block2_in_hi),
    .block3_d_hi(block3_d_hi),
    .block6_mode(block6_mode),
    .block6_too_cold(block6_too_cold),
    .block6_too_hot(block6_too_hot),
    .block7_A_hi(block7_A_hi),
    .block7_B_hi(block7_B_hi),
    .block8_c(block8_c),
    .block5_out_always_comb(block5_out_always_comb_ref),
    .block8_q(block8_q_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in1(block1_in1),
    .block1_in2(block1_in2),
    .block1_in3(block1_in3),
    .block2_in_hi(block2_in_hi),
    .block3_d_hi(block3_d_hi),
    .block6_mode(block6_mode),
    .block6_too_cold(block6_too_cold),
    .block6_too_hot(block6_too_hot),
    .block7_A_hi(block7_A_hi),
    .block7_B_hi(block7_B_hi),
    .block8_c(block8_c),
    .block5_out_always_comb(block5_out_always_comb_dut),
    .block8_q(block8_q_dut)
  );

  initial begin
    reset = 1;
    block1_in1 = 0;
    block1_in2 = 0;
    block1_in3 = 0;
    block2_in_hi = 0;
    block3_d_hi = 0;
    block6_mode = 0;
    block6_too_cold = 0;
    block6_too_hot = 0;
    block7_A_hi = 0;
    block7_B_hi = 0;
    block8_c = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in1 = $random;
      block1_in2 = $random;
      block1_in3 = $random;
      block2_in_hi = $random;
      block3_d_hi = $random;
      block6_mode = $random;
      block6_too_cold = $random;
      block6_too_hot = $random;
      block7_A_hi = $random;
      block7_B_hi = $random;
      block8_c = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block5_out_always_comb_ref, block8_q_ref} === ({block5_out_always_comb_ref, block8_q_ref} ^ {block5_out_always_comb_dut, block8_q_dut} ^ {block5_out_always_comb_ref, block8_q_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block5_out_always_comb_ref !== (block5_out_always_comb_ref ^ block5_out_always_comb_dut ^ block5_out_always_comb_ref)) begin
      if (errors_block5_out_always_comb == 0) errortime_block5_out_always_comb = $time;
      errors_block5_out_always_comb++;
    end
    if (block8_q_ref !== (block8_q_ref ^ block8_q_dut ^ block8_q_ref)) begin
      if (errors_block8_q == 0) errortime_block8_q = $time;
      errors_block8_q++;
    end
  end

  final begin
    if (errors_block5_out_always_comb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_always_comb", errors_block5_out_always_comb, errortime_block5_out_always_comb);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_always_comb");
    if (errors_block8_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_q", errors_block8_q, errortime_block8_q);
    else $display("Hint: Output '%s' has no mismatches.", "block8_q");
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
