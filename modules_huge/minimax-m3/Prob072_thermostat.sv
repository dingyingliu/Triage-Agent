module RefModule (
  input  logic mode,
  input  logic too_cold,
  input  logic too_hot,
  input  logic fan_on,
  output logic heater,
  output logic aircon,
  output logic fan
);

  logic heat_demand;
  logic cool_demand;

  always_comb begin
    case (mode)
      1'b1: begin
        heat_demand = too_cold;
        cool_demand = 1'b0;
      end
      1'b0: begin
        heat_demand = 1'b0;
        cool_demand = too_hot;
      end
      default: begin
        heat_demand = 1'b0;
        cool_demand = 1'b0;
      end
    endcase
  end

  assign heater = heat_demand;
  assign aircon = cool_demand;
  assign fan    = heat_demand | cool_demand | fan_on;

endmodule
