module RefModule (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  wire heat_request;
  wire cool_request;
  wire any_hvac_on;

  assign heat_request = mode & too_cold;
  assign cool_request = ~mode & too_hot;
  assign any_hvac_on = heat_request | cool_request;
  assign heater = heat_request;
  assign aircon = cool_request;
  assign fan = any_hvac_on | fan_on;

endmodule
