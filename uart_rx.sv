module uart_rx #(
    parameter CLKS_PER_BIT = 868
)(
    input  logic       clk,
    input  logic       rst_n,
    input  logic       rx_line,
    output logic [7:0] rx_data,
    output logic       rx_done
);

    typedef enum logic [2:0] {IDLE, START, DATA, STOP, CLEANUP} state_t;
    state_t state;

    logic [15:0] clk_count;
    logic [2:0]  bit_index;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state    <= IDLE;
            rx_done  <= 1'b0;
            rx_data  <= 8'b0;
        end else begin
            case (state)
                IDLE: begin
                    rx_done   <= 1'b0;
                    clk_count <= 0;
                    bit_index <= 0;
                    if (rx_line == 1'b0) state <= START; // Detect Start bit
                end
                START: begin
                    // Sample at the middle (CLKS_PER_BIT / 2)
                    if (clk_count == (CLKS_PER_BIT-1)/2) begin
                        if (rx_line == 1'b0) begin
                            clk_count <= 0;
                            state     <= DATA;
                        end else state <= IDLE;
                    end else begin
                        clk_count <= clk_count + 1;
                    end
                end
                DATA: begin
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count          <= 0;
                        rx_data[bit_index] <= rx_line;
                        if (bit_index < 7) bit_index <= bit_index + 1;
                        else begin
                            bit_index <= 0;
                            state     <= STOP;
                        end
                    end
                end
                STOP: begin
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        rx_done <= 1'b1;
                        state   <= CLEANUP;
                    end
                end
                CLEANUP: begin
                    rx_done <= 1'b0;
                    state   <= IDLE;
                end
            endcase
        end
    end
endmodule
