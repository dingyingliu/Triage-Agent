`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_x;
  logic block2_p1c;
  logic block2_p1e;
  logic block2_p1f;
  logic [2:0] block3_x_hi;
  logic [510:0] block4_data_hi;
  logic [2:0] block6_a;
  logic block7_a;
  logic [4:0] block8_code_hi;
  logic [510:0] block10_data_hi;
  logic [1023:0] block11_in;
  wire block7_out_alwaysblock_ref, block7_out_alwaysblock_dut;
  wire [3:0] block11_out_ref, block11_out_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block7_out_alwaysblock = 0, errortime_block7_out_alwaysblock = 0;
  int errors_block11_out = 0, errortime_block11_out = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_x(block1_x),
    .block2_p1c(block2_p1c),
    .block2_p1e(block2_p1e),
    .block2_p1f(block2_p1f),
    .block3_x_hi(block3_x_hi),
    .block4_data_hi(block4_data_hi),
    .block6_a(block6_a),
    .block7_a(block7_a),
    .block8_code_hi(block8_code_hi),
    .block10_data_hi(block10_data_hi),
    .block11_in(block11_in),
    .block7_out_alwaysblock(block7_out_alwaysblock_ref),
    .block11_out(block11_out_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_x(block1_x),
    .block2_p1c(block2_p1c),
    .block2_p1e(block2_p1e),
    .block2_p1f(block2_p1f),
    .block3_x_hi(block3_x_hi),
    .block4_data_hi(block4_data_hi),
    .block6_a(block6_a),
    .block7_a(block7_a),
    .block8_code_hi(block8_code_hi),
    .block10_data_hi(block10_data_hi),
    .block11_in(block11_in),
    .block7_out_alwaysblock(block7_out_alwaysblock_dut),
    .block11_out(block11_out_dut)
  );

  initial begin
    reset = 1;
    block1_x = 0;
    block2_p1c = 0;
    block2_p1e = 0;
    block2_p1f = 0;
    block3_x_hi = 0;
    block4_data_hi = 0;
    block6_a = 0;
    block7_a = 0;
    block8_code_hi = 0;
    block10_data_hi = 0;
    block11_in = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_x = $random;
      block2_p1c = $random;
      block2_p1e = $random;
      block2_p1f = $random;
      block3_x_hi = $random;
      block4_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block6_a = $random;
      block7_a = $random;
      block8_code_hi = $random;
      block10_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block11_in = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block7_out_alwaysblock_ref, block11_out_ref} === ({block7_out_alwaysblock_ref, block11_out_ref} ^ {block7_out_alwaysblock_dut, block11_out_dut} ^ {block7_out_alwaysblock_ref, block11_out_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block7_out_alwaysblock_ref !== (block7_out_alwaysblock_ref ^ block7_out_alwaysblock_dut ^ block7_out_alwaysblock_ref)) begin
      if (errors_block7_out_alwaysblock == 0) errortime_block7_out_alwaysblock = $time;
      errors_block7_out_alwaysblock++;
    end
    if (block11_out_ref !== (block11_out_ref ^ block11_out_dut ^ block11_out_ref)) begin
      if (errors_block11_out == 0) errortime_block11_out = $time;
      errors_block11_out++;
    end
  end

  final begin
    if (errors_block7_out_alwaysblock) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out_alwaysblock", errors_block7_out_alwaysblock, errortime_block7_out_alwaysblock);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out_alwaysblock");
    if (errors_block11_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_out", errors_block11_out, errortime_block11_out);
    else $display("Hint: Output '%s' has no mismatches.", "block11_out");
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
