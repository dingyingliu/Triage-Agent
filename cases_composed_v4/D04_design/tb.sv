`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [7:0] block1_in;
  logic block3_load;
  logic [510:0] block3_data_hi;
  logic [1:0] block4_b_hi;
  logic block5_p1b;
  logic block5_p1c;
  logic block5_p2a;
  logic block5_p2b;
  logic block7_bump_left;
  logic block8_b;
  logic [30:0] block9_in_hi;
  wire block6_out;
  wire block7_walk_left;
  wire block8_out_and;
  wire block8_out_or;
  wire block8_out_nand;
  wire block8_out_nor;
  wire block8_out_xnor;
  wire block8_out_anotb;
  wire [31:0] block9_out;

  // expected outputs {block6_out, block7_walk_left, block8_out_and, block8_out_or, block8_out_nand, block8_out_nor, block8_out_xnor, block8_out_anotb, block9_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [63:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [63:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_out = 0, errortime_block6_out = 0;
  int errors_block7_walk_left = 0, errortime_block7_walk_left = 0;
  int errors_block8_out_and = 0, errortime_block8_out_and = 0;
  int errors_block8_out_or = 0, errortime_block8_out_or = 0;
  int errors_block8_out_nand = 0, errortime_block8_out_nand = 0;
  int errors_block8_out_nor = 0, errortime_block8_out_nor = 0;
  int errors_block8_out_xnor = 0, errortime_block8_out_xnor = 0;
  int errors_block8_out_anotb = 0, errortime_block8_out_anotb = 0;
  int errors_block9_out = 0, errortime_block9_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block3_load(block3_load),
    .block3_data_hi(block3_data_hi),
    .block4_b_hi(block4_b_hi),
    .block5_p1b(block5_p1b),
    .block5_p1c(block5_p1c),
    .block5_p2a(block5_p2a),
    .block5_p2b(block5_p2b),
    .block7_bump_left(block7_bump_left),
    .block8_b(block8_b),
    .block9_in_hi(block9_in_hi),
    .block6_out(block6_out),
    .block7_walk_left(block7_walk_left),
    .block8_out_and(block8_out_and),
    .block8_out_or(block8_out_or),
    .block8_out_nand(block8_out_nand),
    .block8_out_nor(block8_out_nor),
    .block8_out_xnor(block8_out_xnor),
    .block8_out_anotb(block8_out_anotb),
    .block9_out(block9_out)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block3_load = 0;
    block3_data_hi = 0;
    block4_b_hi = 0;
    block5_p1b = 0;
    block5_p1c = 0;
    block5_p2a = 0;
    block5_p2b = 0;
    block7_bump_left = 0;
    block8_b = 0;
    block9_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block3_load = $random;
      block3_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block4_b_hi = $random;
      block5_p1b = $random;
      block5_p1c = $random;
      block5_p2a = $random;
      block5_p2b = $random;
      block7_bump_left = $random;
      block8_b = $random;
      block9_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block6_out}, {3'b0, block7_walk_left}, {3'b0, block8_out_and}, {3'b0, block8_out_or}, {3'b0, block8_out_nand}, {3'b0, block8_out_nor}, {3'b0, block8_out_xnor}, {3'b0, block8_out_anotb}, block9_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block3_load=%h, block3_data_hi=%h, block4_b_hi=%h, block5_p1b=%h, block5_p1c=%h, block5_p2a=%h, block5_p2b=%h, block7_bump_left=%h, block8_b=%h, block9_in_hi=%h. Got block6_out=%h, block7_walk_left=%h, block8_out_and=%h, block8_out_or=%h, block8_out_nand=%h, block8_out_nor=%h, block8_out_xnor=%h, block8_out_anotb=%h, block9_out=%h. Expected block6_out=%h, block7_walk_left=%h, block8_out_and=%h, block8_out_or=%h, block8_out_nand=%h, block8_out_nor=%h, block8_out_xnor=%h, block8_out_anotb=%h, block9_out=%h.", $time, reset, block1_in, block3_load, block3_data_hi, block4_b_hi, block5_p1b, block5_p1c, block5_p2a, block5_p2b, block7_bump_left, block8_b, block9_in_hi, block6_out, block7_walk_left, block8_out_and, block8_out_or, block8_out_nand, block8_out_nor, block8_out_xnor, block8_out_anotb, block9_out, exp_now[60], exp_now[56], exp_now[52], exp_now[48], exp_now[44], exp_now[40], exp_now[36], exp_now[32], exp_now[31:0]);
      end
    end
    if (exp_now[60] !== (exp_now[60] ^ block6_out ^ exp_now[60])) begin
      if (errors_block6_out == 0) errortime_block6_out = $time;
      errors_block6_out++;
    end
    if (exp_now[56] !== (exp_now[56] ^ block7_walk_left ^ exp_now[56])) begin
      if (errors_block7_walk_left == 0) errortime_block7_walk_left = $time;
      errors_block7_walk_left++;
    end
    if (exp_now[52] !== (exp_now[52] ^ block8_out_and ^ exp_now[52])) begin
      if (errors_block8_out_and == 0) errortime_block8_out_and = $time;
      errors_block8_out_and++;
    end
    if (exp_now[48] !== (exp_now[48] ^ block8_out_or ^ exp_now[48])) begin
      if (errors_block8_out_or == 0) errortime_block8_out_or = $time;
      errors_block8_out_or++;
    end
    if (exp_now[44] !== (exp_now[44] ^ block8_out_nand ^ exp_now[44])) begin
      if (errors_block8_out_nand == 0) errortime_block8_out_nand = $time;
      errors_block8_out_nand++;
    end
    if (exp_now[40] !== (exp_now[40] ^ block8_out_nor ^ exp_now[40])) begin
      if (errors_block8_out_nor == 0) errortime_block8_out_nor = $time;
      errors_block8_out_nor++;
    end
    if (exp_now[36] !== (exp_now[36] ^ block8_out_xnor ^ exp_now[36])) begin
      if (errors_block8_out_xnor == 0) errortime_block8_out_xnor = $time;
      errors_block8_out_xnor++;
    end
    if (exp_now[32] !== (exp_now[32] ^ block8_out_anotb ^ exp_now[32])) begin
      if (errors_block8_out_anotb == 0) errortime_block8_out_anotb = $time;
      errors_block8_out_anotb++;
    end
    if (exp_now[31:0] !== (exp_now[31:0] ^ block9_out ^ exp_now[31:0])) begin
      if (errors_block9_out == 0) errortime_block9_out = $time;
      errors_block9_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out", errors_block6_out, errortime_block6_out);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out");
    if (errors_block7_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_walk_left", errors_block7_walk_left, errortime_block7_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block7_walk_left");
    if (errors_block8_out_and) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_and", errors_block8_out_and, errortime_block8_out_and);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_and");
    if (errors_block8_out_or) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_or", errors_block8_out_or, errortime_block8_out_or);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_or");
    if (errors_block8_out_nand) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_nand", errors_block8_out_nand, errortime_block8_out_nand);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_nand");
    if (errors_block8_out_nor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_nor", errors_block8_out_nor, errortime_block8_out_nor);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_nor");
    if (errors_block8_out_xnor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_xnor", errors_block8_out_xnor, errortime_block8_out_xnor);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_xnor");
    if (errors_block8_out_anotb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_anotb", errors_block8_out_anotb, errortime_block8_out_anotb);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_anotb");
    if (errors_block9_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out", errors_block9_out, errortime_block9_out);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out");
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
