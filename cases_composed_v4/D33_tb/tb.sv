`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic [1022:0] block2_in_hi;
  logic [6:0] block2_sel_hi;
  logic block4_a;
  logic block4_d;
  logic block5_a;
  logic block5_b;
  logic [2:0] block6_in_hi;
  logic [6:0] block7_in_hi;
  logic [6:0] block8_a_hi;
  logic [5:0] block8_b_hi;
  logic [7:0] block8_c;
  logic [7:0] block8_d;
  logic block9_train_taken;
  logic [31:0] block9_train_history;
  logic block10_x2;
  wire block1_out_or;
  wire block10_f;

  // expected outputs {block1_out_or, block10_f}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [7:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [7:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block1_out_or = 0, errortime_block1_out_or = 0;
  int errors_block10_f = 0, errortime_block10_f = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block2_in_hi(block2_in_hi),
    .block2_sel_hi(block2_sel_hi),
    .block4_a(block4_a),
    .block4_d(block4_d),
    .block5_a(block5_a),
    .block5_b(block5_b),
    .block6_in_hi(block6_in_hi),
    .block7_in_hi(block7_in_hi),
    .block8_a_hi(block8_a_hi),
    .block8_b_hi(block8_b_hi),
    .block8_c(block8_c),
    .block8_d(block8_d),
    .block9_train_taken(block9_train_taken),
    .block9_train_history(block9_train_history),
    .block10_x2(block10_x2),
    .block1_out_or(block1_out_or),
    .block10_f(block10_f)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block2_in_hi = 0;
    block2_sel_hi = 0;
    block4_a = 0;
    block4_d = 0;
    block5_a = 0;
    block5_b = 0;
    block6_in_hi = 0;
    block7_in_hi = 0;
    block8_a_hi = 0;
    block8_b_hi = 0;
    block8_c = 0;
    block8_d = 0;
    block9_train_taken = 0;
    block9_train_history = 0;
    block10_x2 = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block2_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block2_sel_hi = $random;
      block4_a = $random;
      block4_d = $random;
      block5_a = $random;
      block5_b = $random;
      block6_in_hi = $random;
      block7_in_hi = $random;
      block8_a_hi = $random;
      block8_b_hi = $random;
      block8_c = $random;
      block8_d = $random;
      block9_train_taken = $random;
      block9_train_history = $random;
      block10_x2 = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block1_out_or}, {3'b0, block10_f}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block2_in_hi=%h, block2_sel_hi=%h, block4_a=%h, block4_d=%h, block5_a=%h, block5_b=%h, block6_in_hi=%h, block7_in_hi=%h, block8_a_hi=%h, block8_b_hi=%h, block8_c=%h, block8_d=%h, block9_train_taken=%h, block9_train_history=%h, block10_x2=%h. Got block1_out_or=%h, block10_f=%h. Expected block1_out_or=%h, block10_f=%h.", $time, reset, block1_a, block1_b, block2_in_hi, block2_sel_hi, block4_a, block4_d, block5_a, block5_b, block6_in_hi, block7_in_hi, block8_a_hi, block8_b_hi, block8_c, block8_d, block9_train_taken, block9_train_history, block10_x2, block1_out_or, block10_f, exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[4] !== (exp_now[4] ^ block1_out_or ^ exp_now[4])) begin
      if (errors_block1_out_or == 0) errortime_block1_out_or = $time;
      errors_block1_out_or++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block10_f ^ exp_now[0])) begin
      if (errors_block10_f == 0) errortime_block10_f = $time;
      errors_block10_f++;
    end
    clocks++;
  end

  final begin
    if (errors_block1_out_or) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block1_out_or", errors_block1_out_or, errortime_block1_out_or);
    else $display("Hint: Output '%s' has no mismatches.", "block1_out_or");
    if (errors_block10_f) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_f", errors_block10_f, errortime_block10_f);
    else $display("Hint: Output '%s' has no mismatches.", "block10_f");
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
