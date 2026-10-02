module RefModule (
  input [254:0] in,
  output reg [7:0] out
);

  function automatic [7:0] popcount(input [254:0] data);
    popcount = 8'd0;
    while (data != 255'd0) begin
      popcount = popcount + 8'(data[0]);
      data = data >> 1;
    end
  endfunction

  always_comb begin
    out = popcount(in);
  end

endmodule
