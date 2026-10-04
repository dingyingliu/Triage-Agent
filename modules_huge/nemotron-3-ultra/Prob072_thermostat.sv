module RefModule (
  input  logic mode,
  input  logic too_cold,
  input  logic too_hot,
  input  logic fan_on,
  output logic heater,
  output logic aircon,
  output logic fan
);

  logic active;

  always_comb begin
    active = mode ? too_cold : too_hot;
    fan    = active | fan_on;
    heater = mode & too_cold;
    aircon = ~mode & too_hot;
  end

endmodule
