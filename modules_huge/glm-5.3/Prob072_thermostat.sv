module RefModule (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  wire heat_req = mode & too_cold;
  wire cool_req = ~mode & too_hot;

  assign heater = heat_req;
  assign aircon = cool_req;
  assign fan = heat_req | cool_req | fan_on;

endmodule
