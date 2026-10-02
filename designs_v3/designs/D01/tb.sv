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
  logic [98:0] block3_in_hi;
  logic block5_d;
  logic block6_state_hi;
  wire [1:0] block6_next_state_ref, block6_next_state_dut;
  wire block6_out_ref, block6_out_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block6_next_state = 0, errortime_block6_next_state = 0;
  int errors_block6_out = 0, errortime_block6_out = 0;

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
    .block3_in_hi(block3_in_hi),
    .block5_d(block5_d),
    .block6_state_hi(block6_state_hi),
    .block6_next_state(block6_next_state_ref),
    .block6_out(block6_out_ref)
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
    .block3_in_hi(block3_in_hi),
    .block5_d(block5_d),
    .block6_state_hi(block6_state_hi),
    .block6_next_state(block6_next_state_dut),
    .block6_out(block6_out_dut)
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
    block3_in_hi = 0;
    block5_d = 0;
    block6_state_hi = 0;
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
      block3_in_hi = {$random, $random, $random, $random};
      block5_d = $random;
      block6_state_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block6_next_state_ref, block6_out_ref} === ({block6_next_state_ref, block6_out_ref} ^ {block6_next_state_dut, block6_out_dut} ^ {block6_next_state_ref, block6_out_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block6_next_state_ref !== (block6_next_state_ref ^ block6_next_state_dut ^ block6_next_state_ref)) begin
      if (errors_block6_next_state == 0) errortime_block6_next_state = $time;
      errors_block6_next_state++;
    end
    if (block6_out_ref !== (block6_out_ref ^ block6_out_dut ^ block6_out_ref)) begin
      if (errors_block6_out == 0) errortime_block6_out = $time;
      errors_block6_out++;
    end
  end

  final begin
    if (errors_block6_next_state) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_next_state", errors_block6_next_state, errortime_block6_next_state);
    else $display("Hint: Output '%s' has no mismatches.", "block6_next_state");
    if (errors_block6_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out", errors_block6_out, errortime_block6_out);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out");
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
