`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in;
  logic [1:0] block2_sel_hi;
  logic [3:0] block2_data0;
  logic [2:0] block2_data1_hi;
  logic [3:0] block2_data2;
  logic [2:0] block2_data3_hi;
  logic [2:0] block2_data4_hi;
  logic [2:0] block2_data5_hi;
  logic block3_a;
  logic block3_b;
  logic block3_c;
  logic [511:0] block4_data;
  logic [6:0] block7_a_hi;
  logic [6:0] block7_b_hi;
  logic block8_state_hi;
  logic [5:0] block9_in_hi;
  logic block10_a;
  wire block6_out_anotb_ref, block6_out_anotb_dut;
  wire [7:0] block7_s_ref, block7_s_dut;
  wire block11_out_ref, block11_out_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block6_out_anotb = 0, errortime_block6_out_anotb = 0;
  int errors_block7_s = 0, errortime_block7_s = 0;
  int errors_block11_out = 0, errortime_block11_out = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_sel_hi(block2_sel_hi),
    .block2_data0(block2_data0),
    .block2_data1_hi(block2_data1_hi),
    .block2_data2(block2_data2),
    .block2_data3_hi(block2_data3_hi),
    .block2_data4_hi(block2_data4_hi),
    .block2_data5_hi(block2_data5_hi),
    .block3_a(block3_a),
    .block3_b(block3_b),
    .block3_c(block3_c),
    .block4_data(block4_data),
    .block7_a_hi(block7_a_hi),
    .block7_b_hi(block7_b_hi),
    .block8_state_hi(block8_state_hi),
    .block9_in_hi(block9_in_hi),
    .block10_a(block10_a),
    .block6_out_anotb(block6_out_anotb_ref),
    .block7_s(block7_s_ref),
    .block11_out(block11_out_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_sel_hi(block2_sel_hi),
    .block2_data0(block2_data0),
    .block2_data1_hi(block2_data1_hi),
    .block2_data2(block2_data2),
    .block2_data3_hi(block2_data3_hi),
    .block2_data4_hi(block2_data4_hi),
    .block2_data5_hi(block2_data5_hi),
    .block3_a(block3_a),
    .block3_b(~block3_b),
    .block3_c(block3_c),
    .block4_data(block4_data),
    .block7_a_hi(block7_a_hi),
    .block7_b_hi(block7_b_hi),
    .block8_state_hi(block8_state_hi),
    .block9_in_hi(block9_in_hi),
    .block10_a(block10_a),
    .block6_out_anotb(block6_out_anotb_dut),
    .block7_s(block7_s_dut),
    .block11_out(block11_out_dut)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_sel_hi = 0;
    block2_data0 = 0;
    block2_data1_hi = 0;
    block2_data2 = 0;
    block2_data3_hi = 0;
    block2_data4_hi = 0;
    block2_data5_hi = 0;
    block3_a = 0;
    block3_b = 0;
    block3_c = 0;
    block4_data = 0;
    block7_a_hi = 0;
    block7_b_hi = 0;
    block8_state_hi = 0;
    block9_in_hi = 0;
    block10_a = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_sel_hi = $random;
      block2_data0 = $random;
      block2_data1_hi = $random;
      block2_data2 = $random;
      block2_data3_hi = $random;
      block2_data4_hi = $random;
      block2_data5_hi = $random;
      block3_a = $random;
      block3_b = $random;
      block3_c = $random;
      block4_data = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block7_a_hi = $random;
      block7_b_hi = $random;
      block8_state_hi = $random;
      block9_in_hi = $random;
      block10_a = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block6_out_anotb_ref, block7_s_ref, block11_out_ref} === ({block6_out_anotb_ref, block7_s_ref, block11_out_ref} ^ {block6_out_anotb_dut, block7_s_dut, block11_out_dut} ^ {block6_out_anotb_ref, block7_s_ref, block11_out_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block6_out_anotb_ref !== (block6_out_anotb_ref ^ block6_out_anotb_dut ^ block6_out_anotb_ref)) begin
      if (errors_block6_out_anotb == 0) errortime_block6_out_anotb = $time;
      errors_block6_out_anotb++;
    end
    if (block7_s_ref !== (block7_s_ref ^ block7_s_dut ^ block7_s_ref)) begin
      if (errors_block7_s == 0) errortime_block7_s = $time;
      errors_block7_s++;
    end
    if (block11_out_ref !== (block11_out_ref ^ block11_out_dut ^ block11_out_ref)) begin
      if (errors_block11_out == 0) errortime_block11_out = $time;
      errors_block11_out++;
    end
  end

  final begin
    if (errors_block6_out_anotb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_anotb", errors_block6_out_anotb, errortime_block6_out_anotb);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_anotb");
    if (errors_block7_s) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_s", errors_block7_s, errortime_block7_s);
    else $display("Hint: Output '%s' has no mismatches.", "block7_s");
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
