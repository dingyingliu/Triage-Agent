module RefModule (
  input  logic a,
  input  logic b,
  input  logic cin,
  output logic cout,
  output logic sum
);

  logic [1:0] add_result;

  always_comb begin
    add_result = a + b + cin;
  end

  assign {cout, sum} = add_result;

endmodule
