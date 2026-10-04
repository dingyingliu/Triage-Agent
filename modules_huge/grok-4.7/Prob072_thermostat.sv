module RefModule (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  logic heat_req;
  logic cool_req;

  always_comb begin
    case (mode)
      1'b1: begin
        heat_req = too_cold;
        cool_req = 1'b0;
      end
      default: begin
        heat_req = 1'b0;
        cool_req = too_hot;
      end
    endcase
  end

  assign heater = heat_req;
  assign aircon = cool_req;
  assign fan = heat_req | cool_req | fan_on;

endmodule
