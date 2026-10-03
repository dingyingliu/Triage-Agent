`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block1_c;
  logic block1_d;
  logic [98:0] block2_in_hi;
  logic [1:0] block4_a_hi;
  logic [6:0] block6_in_hi;
  wire [1:0] block5_next_state;
  wire [7:0] block6_out;

  // expected outputs {block5_next_state, block6_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [11:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [11:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_next_state = 0, errortime_block5_next_state = 0;
  int errors_block6_out = 0, errortime_block6_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block2_in_hi(block2_in_hi),
    .block4_a_hi(block4_a_hi),
    .block6_in_hi(block6_in_hi),
    .block5_next_state(block5_next_state),
    .block6_out(block6_out)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block2_in_hi = 0;
    block4_a_hi = 0;
    block6_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block1_d = $random;
      block2_in_hi = {$random, $random, $random, $random};
      block4_a_hi = $random;
      block6_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{2'b0, block5_next_state}, block6_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block1_c=%h, block1_d=%h, block2_in_hi=%h, block4_a_hi=%h, block6_in_hi=%h. Got block5_next_state=%h, block6_out=%h. Expected block5_next_state=%h, block6_out=%h.", $time, reset, block1_a, block1_b, block1_c, block1_d, block2_in_hi, block4_a_hi, block6_in_hi, block5_next_state, block6_out, exp_now[9:8], exp_now[7:0]);
      end
    end
    if (exp_now[9:8] !== (exp_now[9:8] ^ block5_next_state ^ exp_now[9:8])) begin
      if (errors_block5_next_state == 0) errortime_block5_next_state = $time;
      errors_block5_next_state++;
    end
    if (exp_now[7:0] !== (exp_now[7:0] ^ block6_out ^ exp_now[7:0])) begin
      if (errors_block6_out == 0) errortime_block6_out = $time;
      errors_block6_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_next_state) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_next_state", errors_block5_next_state, errortime_block5_next_state);
    else $display("Hint: Output '%s' has no mismatches.", "block5_next_state");
    if (errors_block6_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out", errors_block6_out, errortime_block6_out);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out");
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
