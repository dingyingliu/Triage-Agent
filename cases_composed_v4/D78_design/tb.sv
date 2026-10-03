`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block1_c;
  logic block1_d;
  logic block2_in2;
  logic [98:0] block3_in_hi;
  wire [99:0] block3_out_both;
  wire [7:0] block4_q;
  wire [1:0] block6_pos;

  // expected outputs {block3_out_both, block4_q, block6_pos}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [111:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [111:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block3_out_both = 0, errortime_block3_out_both = 0;
  int errors_block4_q = 0, errortime_block4_q = 0;
  int errors_block6_pos = 0, errortime_block6_pos = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block2_in2(block2_in2),
    .block3_in_hi(block3_in_hi),
    .block3_out_both(block3_out_both),
    .block4_q(block4_q),
    .block6_pos(block6_pos)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block2_in2 = 0;
    block3_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block1_d = $random;
      block2_in2 = $random;
      block3_in_hi = {$random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block3_out_both, block4_q, {2'b0, block6_pos}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block1_c=%h, block1_d=%h, block2_in2=%h, block3_in_hi=%h. Got block3_out_both=%h, block4_q=%h, block6_pos=%h. Expected block3_out_both=%h, block4_q=%h, block6_pos=%h.", $time, reset, block1_a, block1_b, block1_c, block1_d, block2_in2, block3_in_hi, block3_out_both, block4_q, block6_pos, exp_now[111:12], exp_now[11:4], exp_now[1:0]);
      end
    end
    if (exp_now[111:12] !== (exp_now[111:12] ^ block3_out_both ^ exp_now[111:12])) begin
      if (errors_block3_out_both == 0) errortime_block3_out_both = $time;
      errors_block3_out_both++;
    end
    if (exp_now[11:4] !== (exp_now[11:4] ^ block4_q ^ exp_now[11:4])) begin
      if (errors_block4_q == 0) errortime_block4_q = $time;
      errors_block4_q++;
    end
    if (exp_now[1:0] !== (exp_now[1:0] ^ block6_pos ^ exp_now[1:0])) begin
      if (errors_block6_pos == 0) errortime_block6_pos = $time;
      errors_block6_pos++;
    end
    clocks++;
  end

  final begin
    if (errors_block3_out_both) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block3_out_both", errors_block3_out_both, errortime_block3_out_both);
    else $display("Hint: Output '%s' has no mismatches.", "block3_out_both");
    if (errors_block4_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block4_q", errors_block4_q, errortime_block4_q);
    else $display("Hint: Output '%s' has no mismatches.", "block4_q");
    if (errors_block6_pos) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_pos", errors_block6_pos, errortime_block6_pos);
    else $display("Hint: Output '%s' has no mismatches.", "block6_pos");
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
