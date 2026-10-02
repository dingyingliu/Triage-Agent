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
  logic [3:0] block2_data1;
  logic [3:0] block2_data2;
  logic [3:0] block3_d_hi;
  logic [23:0] block4_in_hi;
  wire block5_out_ref, block5_out_dut;
  wire [3:0] block6_q_ref, block6_q_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block5_out = 0, errortime_block5_out = 0;
  int errors_block6_q = 0, errortime_block6_q = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block1_e(block1_e),
    .block2_data1(block2_data1),
    .block2_data2(block2_data2),
    .block3_d_hi(block3_d_hi),
    .block4_in_hi(block4_in_hi),
    .block5_out(block5_out_ref),
    .block6_q(block6_q_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block1_e(block1_e),
    .block2_data1(block2_data1),
    .block2_data2(block2_data2),
    .block3_d_hi(block3_d_hi),
    .block4_in_hi(block4_in_hi),
    .block5_out(block5_out_dut),
    .block6_q(block6_q_dut)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block1_e = 0;
    block2_data1 = 0;
    block2_data2 = 0;
    block3_d_hi = 0;
    block4_in_hi = 0;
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
      block2_data1 = $random;
      block2_data2 = $random;
      block3_d_hi = $random;
      block4_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block5_out_ref, block6_q_ref} === ({block5_out_ref, block6_q_ref} ^ {block5_out_dut, block6_q_dut} ^ {block5_out_ref, block6_q_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block5_out_ref !== (block5_out_ref ^ block5_out_dut ^ block5_out_ref)) begin
      if (errors_block5_out == 0) errortime_block5_out = $time;
      errors_block5_out++;
    end
    if (block6_q_ref !== (block6_q_ref ^ block6_q_dut ^ block6_q_ref)) begin
      if (errors_block6_q == 0) errortime_block6_q = $time;
      errors_block6_q++;
    end
  end

  final begin
    if (errors_block5_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out", errors_block5_out, errortime_block5_out);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out");
    if (errors_block6_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_q", errors_block6_q, errortime_block6_q);
    else $display("Hint: Output '%s' has no mismatches.", "block6_q");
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
