module RefModule (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  wire h_req = mode && too_cold;
  wire c_req = !mode && too_hot;

  assign heater = h_req;
  assign aircon = c_req;
  assign fan = h_req || c_req || fan_on;

endmodule
