`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [7:0] block1_in;
  logic [2:0] block2_a;
  logic block3_a;
  logic [2:0] block4_sel;
  logic [3:0] block4_data0;
  logic [2:0] block4_data1_hi;
  logic [2:0] block4_data2_hi;
  logic [2:0] block4_data3_hi;
  logic block4_data4_hi;
  logic block4_data5_hi;
  logic [3:0] block5_code_hi;
  logic block6_c;
  logic block7_in1;
  logic block7_in2;
  logic block8_a;
  wire block8_out_assign;
  wire block8_out_alwaysblock;

  // expected outputs {block8_out_assign, block8_out_alwaysblock}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [7:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [7:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block8_out_assign = 0, errortime_block8_out_assign = 0;
  int errors_block8_out_alwaysblock = 0, errortime_block8_out_alwaysblock = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_a(block2_a),
    .block3_a(block3_a),
    .block4_sel(block4_sel),
    .block4_data0(block4_data0),
    .block4_data1_hi(block4_data1_hi),
    .block4_data2_hi(block4_data2_hi),
    .block4_data3_hi(block4_data3_hi),
    .block4_data4_hi(block4_data4_hi),
    .block4_data5_hi(block4_data5_hi),
    .block5_code_hi(block5_code_hi),
    .block6_c(block6_c),
    .block7_in1(block7_in1),
    .block7_in2(block7_in2),
    .block8_a(block8_a),
    .block8_out_assign(block8_out_assign),
    .block8_out_alwaysblock(block8_out_alwaysblock)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_a = 0;
    block3_a = 0;
    block4_sel = 0;
    block4_data0 = 0;
    block4_data1_hi = 0;
    block4_data2_hi = 0;
    block4_data3_hi = 0;
    block4_data4_hi = 0;
    block4_data5_hi = 0;
    block5_code_hi = 0;
    block6_c = 0;
    block7_in1 = 0;
    block7_in2 = 0;
    block8_a = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_a = $random;
      block3_a = $random;
      block4_sel = $random;
      block4_data0 = $random;
      block4_data1_hi = $random;
      block4_data2_hi = $random;
      block4_data3_hi = $random;
      block4_data4_hi = $random;
      block4_data5_hi = $random;
      block5_code_hi = $random;
      block6_c = $random;
      block7_in1 = $random;
      block7_in2 = $random;
      block8_a = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block8_out_assign}, {3'b0, block8_out_alwaysblock}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block2_a=%h, block3_a=%h, block4_sel=%h, block4_data0=%h, block4_data1_hi=%h, block4_data2_hi=%h, block4_data3_hi=%h, block4_data4_hi=%h, block4_data5_hi=%h, block5_code_hi=%h, block6_c=%h, block7_in1=%h, block7_in2=%h, block8_a=%h. Got block8_out_assign=%h, block8_out_alwaysblock=%h. Expected block8_out_assign=%h, block8_out_alwaysblock=%h.", $time, reset, block1_in, block2_a, block3_a, block4_sel, block4_data0, block4_data1_hi, block4_data2_hi, block4_data3_hi, block4_data4_hi, block4_data5_hi, block5_code_hi, block6_c, block7_in1, block7_in2, block8_a, block8_out_assign, block8_out_alwaysblock, exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[4] !== (exp_now[4] ^ block8_out_assign ^ exp_now[4])) begin
      if (errors_block8_out_assign == 0) errortime_block8_out_assign = $time;
      errors_block8_out_assign++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block8_out_alwaysblock ^ exp_now[0])) begin
      if (errors_block8_out_alwaysblock == 0) errortime_block8_out_alwaysblock = $time;
      errors_block8_out_alwaysblock++;
    end
    clocks++;
  end

  final begin
    if (errors_block8_out_assign) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_assign", errors_block8_out_assign, errortime_block8_out_assign);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_assign");
    if (errors_block8_out_alwaysblock) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_alwaysblock", errors_block8_out_alwaysblock, errortime_block8_out_alwaysblock);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_alwaysblock");
    $display("Hint: Total mismatched samples is %1d out of %1d samples\n", errors, clocks);
    if (errors) $display("SIMULATION FAILED - %0d MISMATCHES DETECTED, FIRST AT TIME %0d", errors, errortime);
    else $display("SIMULATION PASSED");
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", errors, clocks);
  end

  initial begin
    #1000000
    $display("TIMEOUT");
    $finish();
  end

endmodule
