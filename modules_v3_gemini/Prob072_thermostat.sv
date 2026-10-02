module RefModule (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output logic heater,
  output logic aircon,
  output logic fan
);

  always_comb begin
    case (mode)
      1'b1: begin
        heater = too_cold;
        aircon = 1'b0;
      end
      default: begin
        heater = 1'b0;
        aircon = too_hot;
      end
    endcase
    fan = heater | aircon | fan_on;
  end

endmodule
