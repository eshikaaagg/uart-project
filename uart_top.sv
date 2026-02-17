module uart_top (
    input  logic clk,
    input  logic rst_n,
    input  logic rx_pin,
    output logic tx_pin
);
    logic [7:0] internal_bus;
    logic rx_ready;

    uart_rx #(.CLKS_PER_BIT(868)) rx_unit (
        .clk(clk), .rst_n(rst_n), .rx_line(rx_pin),
        .rx_data(internal_bus), .rx_done(rx_ready)
    );

    uart_tx #(.CLKS_PER_BIT(868)) tx_unit (
        .clk(clk), .rst_n(rst_n), .tx_start(rx_ready),
        .tx_data(internal_bus), .tx_line(tx_pin),
        .tx_active(), .tx_done()
    );
endmodule