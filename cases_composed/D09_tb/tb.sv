`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [2:0] block1_sel;
  logic [3:0] block1_data0;
  logic [3:0] block1_data1;
  logic [3:0] block1_data2;
  logic [3:0] block1_data3;
  logic [3:0] block1_data4;
  logic [3:0] block1_data5;
  logic [3:0] block2_in_hi;
  logic [1:0] block3_A;
  logic [98:0] block4_in_hi;
  logic [30:0] block7_in_hi;
  wire [99:0] block4_out_both_ref, block4_out_both_dut;
  wire [31:0] block5_out_ref, block5_out_dut;
  wire [31:0] block7_out_ref, block7_out_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block4_out_both = 0, errortime_block4_out_both = 0;
  int errors_block5_out = 0, errortime_block5_out = 0;
  int errors_block7_out = 0, errortime_block7_out = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_sel(block1_sel),
    .block1_data0(block1_data0),
    .block1_data1(block1_data1),
    .block1_data2(block1_data2),
    .block1_data3(block1_data3),
    .block1_data4(block1_data4),
    .block1_data5(block1_data5),
    .block2_in_hi(block2_in_hi),
    .block3_A(block3_A),
    .block4_in_hi(block4_in_hi),
    .block7_in_hi(block7_in_hi),
    .block4_out_both(block4_out_both_ref),
    .block5_out(block5_out_ref),
    .block7_out(block7_out_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_sel(block1_sel),
    .block1_data0(block1_data0),
    .block1_data1(block1_data1),
    .block1_data2(block1_data2),
    .block1_data3(block1_data3),
    .block1_data4(block1_data4),
    .block1_data5(block1_data5),
    .block2_in_hi(block2_in_hi),
    .block3_A(block3_A),
    .block4_in_hi(block4_in_hi),
    .block7_in_hi(~block7_in_hi),
    .block4_out_both(block4_out_both_dut),
    .block5_out(block5_out_dut),
    .block7_out(block7_out_dut)
  );

  initial begin
    reset = 1;
    block1_sel = 0;
    block1_data0 = 0;
    block1_data1 = 0;
    block1_data2 = 0;
    block1_data3 = 0;
    block1_data4 = 0;
    block1_data5 = 0;
    block2_in_hi = 0;
    block3_A = 0;
    block4_in_hi = 0;
    block7_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_sel = $random;
      block1_data0 = $random;
      block1_data1 = $random;
      block1_data2 = $random;
      block1_data3 = $random;
      block1_data4 = $random;
      block1_data5 = $random;
      block2_in_hi = $random;
      block3_A = $random;
      block4_in_hi = {$random, $random, $random, $random};
      block7_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block4_out_both_ref, block5_out_ref, block7_out_ref} === ({block4_out_both_ref, block5_out_ref, block7_out_ref} ^ {block4_out_both_dut, block5_out_dut, block7_out_dut} ^ {block4_out_both_ref, block5_out_ref, block7_out_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block4_out_both_ref !== (block4_out_both_ref ^ block4_out_both_dut ^ block4_out_both_ref)) begin
      if (errors_block4_out_both == 0) errortime_block4_out_both = $time;
      errors_block4_out_both++;
    end
    if (block5_out_ref !== (block5_out_ref ^ block5_out_dut ^ block5_out_ref)) begin
      if (errors_block5_out == 0) errortime_block5_out = $time;
      errors_block5_out++;
    end
    if (block7_out_ref !== (block7_out_ref ^ block7_out_dut ^ block7_out_ref)) begin
      if (errors_block7_out == 0) errortime_block7_out = $time;
      errors_block7_out++;
    end
  end

  final begin
    if (errors_block4_out_both) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block4_out_both", errors_block4_out_both, errortime_block4_out_both);
    else $display("Hint: Output '%s' has no mismatches.", "block4_out_both");
    if (errors_block5_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out", errors_block5_out, errortime_block5_out);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out");
    if (errors_block7_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out", errors_block7_out, errortime_block7_out);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out");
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
