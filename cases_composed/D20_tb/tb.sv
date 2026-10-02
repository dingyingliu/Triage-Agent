`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block1_c;
  logic block1_d;
  logic [2:0] block2_a;
  logic [1:0] block2_b_hi;
  logic [1:0] block3_in_hi;
  logic block4_B_hi;
  logic block5_x;
  logic [98:0] block7_in_hi;
  logic [98:0] block8_in_hi;
  logic block9_a;
  logic block9_e;
  logic [6:0] block11_d_hi;
  wire [24:0] block9_out_ref, block9_out_dut;
  wire [7:0] block11_q_ref, block11_q_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block9_out = 0, errortime_block9_out = 0;
  int errors_block11_q = 0, errortime_block11_q = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block2_a(block2_a),
    .block2_b_hi(block2_b_hi),
    .block3_in_hi(block3_in_hi),
    .block4_B_hi(block4_B_hi),
    .block5_x(block5_x),
    .block7_in_hi(block7_in_hi),
    .block8_in_hi(block8_in_hi),
    .block9_a(block9_a),
    .block9_e(block9_e),
    .block11_d_hi(block11_d_hi),
    .block9_out(block9_out_ref),
    .block11_q(block11_q_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block2_a(block2_a),
    .block2_b_hi(block2_b_hi),
    .block3_in_hi(block3_in_hi),
    .block4_B_hi(block4_B_hi),
    .block5_x(block5_x),
    .block7_in_hi(block7_in_hi),
    .block8_in_hi(block8_in_hi),
    .block9_a(block9_a),
    .block9_e(~block9_e),
    .block11_d_hi(block11_d_hi),
    .block9_out(block9_out_dut),
    .block11_q(block11_q_dut)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block2_a = 0;
    block2_b_hi = 0;
    block3_in_hi = 0;
    block4_B_hi = 0;
    block5_x = 0;
    block7_in_hi = 0;
    block8_in_hi = 0;
    block9_a = 0;
    block9_e = 0;
    block11_d_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block1_d = $random;
      block2_a = $random;
      block2_b_hi = $random;
      block3_in_hi = $random;
      block4_B_hi = $random;
      block5_x = $random;
      block7_in_hi = {$random, $random, $random, $random};
      block8_in_hi = {$random, $random, $random, $random};
      block9_a = $random;
      block9_e = $random;
      block11_d_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block9_out_ref, block11_q_ref} === ({block9_out_ref, block11_q_ref} ^ {block9_out_dut, block11_q_dut} ^ {block9_out_ref, block11_q_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block9_out_ref !== (block9_out_ref ^ block9_out_dut ^ block9_out_ref)) begin
      if (errors_block9_out == 0) errortime_block9_out = $time;
      errors_block9_out++;
    end
    if (block11_q_ref !== (block11_q_ref ^ block11_q_dut ^ block11_q_ref)) begin
      if (errors_block11_q == 0) errortime_block11_q = $time;
      errors_block11_q++;
    end
  end

  final begin
    if (errors_block9_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out", errors_block9_out, errortime_block9_out);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out");
    if (errors_block11_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_q", errors_block11_q, errortime_block11_q);
    else $display("Hint: Output '%s' has no mismatches.", "block11_q");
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
