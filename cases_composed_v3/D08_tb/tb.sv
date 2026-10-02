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
  wire block5_out;
  wire [3:0] block6_q;

  // expected outputs {block5_out, block6_q}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [7:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [7:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_out = 0, errortime_block5_out = 0;
  int errors_block6_q = 0, errortime_block6_q = 0;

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
    .block5_out(block5_out),
    .block6_q(block6_q)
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
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block5_out}, block6_q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block1_c=%h, block1_d=%h, block1_e=%h, block2_data1=%h, block2_data2=%h, block3_d_hi=%h, block4_in_hi=%h. Got block5_out=%h, block6_q=%h. Expected block5_out=%h, block6_q=%h.", $time, reset, block1_a, block1_b, block1_c, block1_d, block1_e, block2_data1, block2_data2, block3_d_hi, block4_in_hi, block5_out, block6_q, exp_now[4], exp_now[3:0]);
      end
    end
    if (exp_now[4] !== (exp_now[4] ^ block5_out ^ exp_now[4])) begin
      if (errors_block5_out == 0) errortime_block5_out = $time;
      errors_block5_out++;
    end
    if (exp_now[3:0] !== (exp_now[3:0] ^ block6_q ^ exp_now[3:0])) begin
      if (errors_block6_q == 0) errortime_block6_q = $time;
      errors_block6_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out", errors_block5_out, errortime_block5_out);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out");
    if (errors_block6_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_q", errors_block6_q, errortime_block6_q);
    else $display("Hint: Output '%s' has no mismatches.", "block6_q");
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
