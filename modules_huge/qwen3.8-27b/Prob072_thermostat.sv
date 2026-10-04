module RefModule (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  wire h_active;
  wire c_active;

  assign h_active = mode & too_cold;
  assign c_active = ~mode & too_hot;

  assign heater = h_active;
  assign aircon = c_active;
  assign fan = h_active | c_active | fan_on;

endmodule
