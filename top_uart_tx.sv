// -----------------------------------------------------------------------
// top_uart_tx..sv
// Sends an incrementing byte counter over uart_tx, twice per second.
// -----------------------------------------------------------------------
module top_uart_tx. (
  input  logic clk_25M,
  input  logic rst,     // NOTE: treated as active-low here, matching
                         // uart_tx's n_rst. Confirm this matches your
                         // board's actual reset button polarity before
                         // building this for hardware.
  output logic tx
);

  localparam int SYS_CLK = 25_000_000;

  logic [7:0] data;
  logic       en_tx;
  logic       ready;

  uart_tx dut (
    .clk   (clk_25M),
    .n_rst (rst),
    .en_tx (en_tx),
    .data  (data),
    .ready (ready),
    .tx    (tx)
  );

  //------------------------------------------------------------
  // Pulse generator: fires 'pulse' once every (SYS_CLK/2) cycles
  // -> 2 pulses per second at 25 MHz
  //------------------------------------------------------------
  localparam int CLK_DIVIDE = SYS_CLK / 2;

  logic [$clog2(CLK_DIVIDE)-1:0] counter;
  logic       pulse;
  logic [7:0] number;

  always_ff @(posedge clk_25M or negedge rst) begin
    if (!rst) begin
      counter <= '0;
      pulse   <= 1'b0;
      number  <= '0;
    end else if (counter == CLK_DIVIDE - 1) begin
      counter <= '0;
      pulse   <= 1'b1;
      number  <= number + 1'b1;
    end else begin
      counter <= counter + 1'b1;
      pulse   <= 1'b0;
    end
  end

  //------------------------------------------------------------
  // Drive the transmitter. data must be valid the same cycle
  // en_tx is asserted, so both are driven combinationally from
  // already-registered signals (number, pulse, ready) - no
  // second FSM needed, uart_tx already has its own.
  //------------------------------------------------------------
  assign data  = number;
  assign en_tx = pulse & ready;   // only trigger if not already busy

endmodule
