`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block2_too_hot;
  logic [6:0] block3_in_hi;
  logic [6:0] block4_in_hi;
  logic [2:0] block5_in_hi;
  logic block6_c;
  logic block6_d;
  logic [6:0] block7_d_hi;
  logic block8_b;
  logic block10_a;
  logic block11_c;
  logic [1:0] block12_a_hi;
  wire [1:0] block5_pos;
  wire block8_out_always_ff;
  wire block10_sum;
  wire block11_out;
  wire [15:0] block12_q;

  // expected outputs {block5_pos, block8_out_always_ff, block10_sum, block11_out, block12_q}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [31:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [31:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_pos = 0, errortime_block5_pos = 0;
  int errors_block8_out_always_ff = 0, errortime_block8_out_always_ff = 0;
  int errors_block10_sum = 0, errortime_block10_sum = 0;
  int errors_block11_out = 0, errortime_block11_out = 0;
  int errors_block12_q = 0, errortime_block12_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block2_too_hot(block2_too_hot),
    .block3_in_hi(block3_in_hi),
    .block4_in_hi(block4_in_hi),
    .block5_in_hi(block5_in_hi),
    .block6_c(block6_c),
    .block6_d(block6_d),
    .block7_d_hi(block7_d_hi),
    .block8_b(block8_b),
    .block10_a(block10_a),
    .block11_c(block11_c),
    .block12_a_hi(block12_a_hi),
    .block5_pos(block5_pos),
    .block8_out_always_ff(block8_out_always_ff),
    .block10_sum(block10_sum),
    .block11_out(block11_out),
    .block12_q(block12_q)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block2_too_hot = 0;
    block3_in_hi = 0;
    block4_in_hi = 0;
    block5_in_hi = 0;
    block6_c = 0;
    block6_d = 0;
    block7_d_hi = 0;
    block8_b = 0;
    block10_a = 0;
    block11_c = 0;
    block12_a_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block2_too_hot = $random;
      block3_in_hi = $random;
      block4_in_hi = $random;
      block5_in_hi = $random;
      block6_c = $random;
      block6_d = $random;
      block7_d_hi = $random;
      block8_b = $random;
      block10_a = $random;
      block11_c = $random;
      block12_a_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{2'b0, block5_pos}, {3'b0, block8_out_always_ff}, {3'b0, block10_sum}, {3'b0, block11_out}, block12_q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block2_too_hot=%h, block3_in_hi=%h, block4_in_hi=%h, block5_in_hi=%h, block6_c=%h, block6_d=%h, block7_d_hi=%h, block8_b=%h, block10_a=%h, block11_c=%h, block12_a_hi=%h. Got block5_pos=%h, block8_out_always_ff=%h, block10_sum=%h, block11_out=%h, block12_q=%h. Expected block5_pos=%h, block8_out_always_ff=%h, block10_sum=%h, block11_out=%h, block12_q=%h.", $time, reset, block1_a, block1_b, block2_too_hot, block3_in_hi, block4_in_hi, block5_in_hi, block6_c, block6_d, block7_d_hi, block8_b, block10_a, block11_c, block12_a_hi, block5_pos, block8_out_always_ff, block10_sum, block11_out, block12_q, exp_now[29:28], exp_now[24], exp_now[20], exp_now[16], exp_now[15:0]);
      end
    end
    if (exp_now[29:28] !== (exp_now[29:28] ^ block5_pos ^ exp_now[29:28])) begin
      if (errors_block5_pos == 0) errortime_block5_pos = $time;
      errors_block5_pos++;
    end
    if (exp_now[24] !== (exp_now[24] ^ block8_out_always_ff ^ exp_now[24])) begin
      if (errors_block8_out_always_ff == 0) errortime_block8_out_always_ff = $time;
      errors_block8_out_always_ff++;
    end
    if (exp_now[20] !== (exp_now[20] ^ block10_sum ^ exp_now[20])) begin
      if (errors_block10_sum == 0) errortime_block10_sum = $time;
      errors_block10_sum++;
    end
    if (exp_now[16] !== (exp_now[16] ^ block11_out ^ exp_now[16])) begin
      if (errors_block11_out == 0) errortime_block11_out = $time;
      errors_block11_out++;
    end
    if (exp_now[15:0] !== (exp_now[15:0] ^ block12_q ^ exp_now[15:0])) begin
      if (errors_block12_q == 0) errortime_block12_q = $time;
      errors_block12_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_pos) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_pos", errors_block5_pos, errortime_block5_pos);
    else $display("Hint: Output '%s' has no mismatches.", "block5_pos");
    if (errors_block8_out_always_ff) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_always_ff", errors_block8_out_always_ff, errortime_block8_out_always_ff);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_always_ff");
    if (errors_block10_sum) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_sum", errors_block10_sum, errortime_block10_sum);
    else $display("Hint: Output '%s' has no mismatches.", "block10_sum");
    if (errors_block11_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_out", errors_block11_out, errortime_block11_out);
    else $display("Hint: Output '%s' has no mismatches.", "block11_out");
    if (errors_block12_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_q", errors_block12_q, errortime_block12_q);
    else $display("Hint: Output '%s' has no mismatches.", "block12_q");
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
