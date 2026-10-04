module RefModule (
  input  [254:0] in,
  output [7:0]   out
);

  wire [7:0] sum_stage0 [0:84];
  wire [7:0] sum_stage1 [0:42];
  wire [7:0] sum_stage2 [0:21];
  wire [7:0] sum_stage3 [0:10];
  wire [7:0] sum_stage4 [0:5];
  wire [7:0] sum_stage5 [0:2];
  wire [7:0] sum_stage6 [0:1];
  wire [7:0] sum_stage7;

  genvar g;
  generate
    for (g = 0; g < 85; g = g + 1) begin : gen0
      assign sum_stage0[g] = {7'b0, in[3*g]} + {7'b0, in[3*g+1]} + {7'b0, in[3*g+2]};
    end
  endgenerate

  generate
    for (g = 0; g < 42; g = g + 1) begin : gen1
      assign sum_stage1[g] = sum_stage0[2*g] + sum_stage0[2*g+1];
    end
    assign sum_stage1[42] = sum_stage0[84];
  endgenerate

  generate
    for (g = 0; g < 21; g = g + 1) begin : gen2
      assign sum_stage2[g] = sum_stage1[2*g] + sum_stage1[2*g+1];
    end
    assign sum_stage2[21] = sum_stage1[42];
  endgenerate

  generate
    for (g = 0; g < 10; g = g + 1) begin : gen3
      assign sum_stage3[g] = sum_stage2[2*g] + sum_stage2[2*g+1];
    end
    assign sum_stage3[10] = sum_stage2[20] + sum_stage2[21];
  endgenerate

  generate
    for (g = 0; g < 5; g = g + 1) begin : gen4
      assign sum_stage4[g] = sum_stage3[2*g] + sum_stage3[2*g+1];
    end
    assign sum_stage4[5] = sum_stage3[10];
  endgenerate

  generate
    for (g = 0; g < 2; g = g + 1) begin : gen5
      assign sum_stage5[g] = sum_stage4[2*g] + sum_stage4[2*g+1];
    end
    assign sum_stage5[2] = sum_stage4[4] + sum_stage4[5];
  endgenerate

  generate
    for (g = 0; g < 1; g = g + 1) begin : gen6
      assign sum_stage6[g] = sum_stage5[2*g] + sum_stage5[2*g+1];
    end
    assign sum_stage6[1] = sum_stage5[2];
  endgenerate

  assign sum_stage7 = sum_stage6[0] + sum_stage6[1];
  assign out = sum_stage7;

endmodule
