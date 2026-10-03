`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [3:0] block1_x;
  logic block2_b;
  logic [15:0] block3_a;
  logic [15:0] block3_b;
  logic [14:0] block3_c_hi;
  logic [14:0] block3_d_hi;
  logic [14:0] block3_e_hi;
  logic [14:0] block3_f_hi;
  logic [15:0] block3_g;
  logic [14:0] block3_h_hi;
  logic [14:0] block3_i_hi;
  logic [3:0] block3_sel;
  logic block4_x;
  logic [1:0] block5_in_hi;
  logic [1:0] block6_state;
  logic block7_d;
  logic block8_a;
  logic [98:0] block9_in_hi;
  wire block8_out_assign;
  wire block8_out_always_comb;
  wire block9_out_xor;

  // expected outputs {block8_out_assign, block8_out_always_comb, block9_out_xor}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [11:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [11:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block8_out_assign = 0, errortime_block8_out_assign = 0;
  int errors_block8_out_always_comb = 0, errortime_block8_out_always_comb = 0;
  int errors_block9_out_xor = 0, errortime_block9_out_xor = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_x(block1_x),
    .block2_b(block2_b),
    .block3_a(block3_a),
    .block3_b(block3_b),
    .block3_c_hi(block3_c_hi),
    .block3_d_hi(block3_d_hi),
    .block3_e_hi(block3_e_hi),
    .block3_f_hi(block3_f_hi),
    .block3_g(block3_g),
    .block3_h_hi(block3_h_hi),
    .block3_i_hi(block3_i_hi),
    .block3_sel(block3_sel),
    .block4_x(block4_x),
    .block5_in_hi(block5_in_hi),
    .block6_state(block6_state),
    .block7_d(block7_d),
    .block8_a(block8_a),
    .block9_in_hi(block9_in_hi),
    .block8_out_assign(block8_out_assign),
    .block8_out_always_comb(block8_out_always_comb),
    .block9_out_xor(block9_out_xor)
  );

  initial begin
    reset = 1;
    block1_x = 0;
    block2_b = 0;
    block3_a = 0;
    block3_b = 0;
    block3_c_hi = 0;
    block3_d_hi = 0;
    block3_e_hi = 0;
    block3_f_hi = 0;
    block3_g = 0;
    block3_h_hi = 0;
    block3_i_hi = 0;
    block3_sel = 0;
    block4_x = 0;
    block5_in_hi = 0;
    block6_state = 0;
    block7_d = 0;
    block8_a = 0;
    block9_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_x = $random;
      block2_b = $random;
      block3_a = $random;
      block3_b = $random;
      block3_c_hi = $random;
      block3_d_hi = $random;
      block3_e_hi = $random;
      block3_f_hi = $random;
      block3_g = $random;
      block3_h_hi = $random;
      block3_i_hi = $random;
      block3_sel = $random;
      block4_x = $random;
      block5_in_hi = $random;
      block6_state = $random;
      block7_d = $random;
      block8_a = $random;
      block9_in_hi = {$random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block8_out_assign}, {3'b0, block8_out_always_comb}, {3'b0, block9_out_xor}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_x=%h, block2_b=%h, block3_a=%h, block3_b=%h, block3_c_hi=%h, block3_d_hi=%h, block3_e_hi=%h, block3_f_hi=%h, block3_g=%h, block3_h_hi=%h, block3_i_hi=%h, block3_sel=%h, block4_x=%h, block5_in_hi=%h, block6_state=%h, block7_d=%h, block8_a=%h, block9_in_hi=%h. Got block8_out_assign=%h, block8_out_always_comb=%h, block9_out_xor=%h. Expected block8_out_assign=%h, block8_out_always_comb=%h, block9_out_xor=%h.", $time, reset, block1_x, block2_b, block3_a, block3_b, block3_c_hi, block3_d_hi, block3_e_hi, block3_f_hi, block3_g, block3_h_hi, block3_i_hi, block3_sel, block4_x, block5_in_hi, block6_state, block7_d, block8_a, block9_in_hi, block8_out_assign, block8_out_always_comb, block9_out_xor, exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[8] !== (exp_now[8] ^ block8_out_assign ^ exp_now[8])) begin
      if (errors_block8_out_assign == 0) errortime_block8_out_assign = $time;
      errors_block8_out_assign++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block8_out_always_comb ^ exp_now[4])) begin
      if (errors_block8_out_always_comb == 0) errortime_block8_out_always_comb = $time;
      errors_block8_out_always_comb++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block9_out_xor ^ exp_now[0])) begin
      if (errors_block9_out_xor == 0) errortime_block9_out_xor = $time;
      errors_block9_out_xor++;
    end
    clocks++;
  end

  final begin
    if (errors_block8_out_assign) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_assign", errors_block8_out_assign, errortime_block8_out_assign);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_assign");
    if (errors_block8_out_always_comb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_always_comb", errors_block8_out_always_comb, errortime_block8_out_always_comb);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_always_comb");
    if (errors_block9_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out_xor", errors_block9_out_xor, errortime_block9_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out_xor");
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
