`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_x3;
  logic block1_x2;
  logic block1_x1;
  logic [1022:0] block2_in_hi;
  logic [7:0] block2_sel;
  logic [3:0] block3_code_hi;
  logic [3:0] block4_in_hi;
  logic [1:0] block5_in_hi;
  logic [97:0] block6_in_hi;
  logic [4:0] block7_in_hi;
  wire block6_out_xor_ref, block6_out_xor_dut;
  wire block7_done_ref, block7_done_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block6_out_xor = 0, errortime_block6_out_xor = 0;
  int errors_block7_done = 0, errortime_block7_done = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_x3(block1_x3),
    .block1_x2(block1_x2),
    .block1_x1(block1_x1),
    .block2_in_hi(~block2_in_hi),
    .block2_sel(block2_sel),
    .block3_code_hi(block3_code_hi),
    .block4_in_hi(block4_in_hi),
    .block5_in_hi(block5_in_hi),
    .block6_in_hi(block6_in_hi),
    .block7_in_hi(block7_in_hi),
    .block6_out_xor(block6_out_xor_ref),
    .block7_done(block7_done_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_x3(block1_x3),
    .block1_x2(block1_x2),
    .block1_x1(block1_x1),
    .block2_in_hi(block2_in_hi),
    .block2_sel(block2_sel),
    .block3_code_hi(block3_code_hi),
    .block4_in_hi(block4_in_hi),
    .block5_in_hi(block5_in_hi),
    .block6_in_hi(block6_in_hi),
    .block7_in_hi(block7_in_hi),
    .block6_out_xor(block6_out_xor_dut),
    .block7_done(block7_done_dut)
  );

  initial begin
    reset = 1;
    block1_x3 = 0;
    block1_x2 = 0;
    block1_x1 = 0;
    block2_in_hi = 0;
    block2_sel = 0;
    block3_code_hi = 0;
    block4_in_hi = 0;
    block5_in_hi = 0;
    block6_in_hi = 0;
    block7_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_x3 = $random;
      block1_x2 = $random;
      block1_x1 = $random;
      block2_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block2_sel = $random;
      block3_code_hi = $random;
      block4_in_hi = $random;
      block5_in_hi = $random;
      block6_in_hi = {$random, $random, $random, $random};
      block7_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block6_out_xor_ref, block7_done_ref} === ({block6_out_xor_ref, block7_done_ref} ^ {block6_out_xor_dut, block7_done_dut} ^ {block6_out_xor_ref, block7_done_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block6_out_xor_ref !== (block6_out_xor_ref ^ block6_out_xor_dut ^ block6_out_xor_ref)) begin
      if (errors_block6_out_xor == 0) errortime_block6_out_xor = $time;
      errors_block6_out_xor++;
    end
    if (block7_done_ref !== (block7_done_ref ^ block7_done_dut ^ block7_done_ref)) begin
      if (errors_block7_done == 0) errortime_block7_done = $time;
      errors_block7_done++;
    end
  end

  final begin
    if (errors_block6_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_xor", errors_block6_out_xor, errortime_block6_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_xor");
    if (errors_block7_done) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_done", errors_block7_done, errortime_block7_done);
    else $display("Hint: Output '%s' has no mismatches.", "block7_done");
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
