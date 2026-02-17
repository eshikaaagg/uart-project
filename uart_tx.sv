module uart_tx #(
    parameter CLKS_PER_BIT = 868 // 100MHz / 115200 Baud
)(
    input  logic       clk,
    input  logic       rst_n,
    input  logic       tx_start,
    input  logic [7:0] tx_data,
    output logic       tx_line,
    output logic       tx_active,
    output logic       tx_done
);

    typedef enum logic [2:0] {IDLE, START, DATA, STOP, CLEANUP} state_t;
    state_t state;

    logic [15:0] clk_count;
    logic [2:0]  bit_index;
    logic [7:0]  tx_data_reg;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state    <= IDLE;
            tx_line  <= 1'b1;
            tx_done  <= 1'b0;
            tx_active <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    tx_line   <= 1'b1;
                    tx_done   <= 1'b0;
                    clk_count <= 0;
                    bit_index <= 0;
                    if (tx_start) begin
                        tx_active   <= 1'b1;
                        tx_data_reg <= tx_data;
                        state       <= START;
                    end
                end
                START: begin
                    tx_line <= 1'b0; // Start bit
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count <= 0;
                        state     <= DATA;
                    end
                end
                DATA: begin
                    tx_line <= tx_data_reg[bit_index];
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count <= 0;
                        if (bit_index < 7) begin
                            bit_index <= bit_index + 1;
                        end else begin
                            bit_index <= 0;
                            state     <= STOP;
                        end
                    end
                end
                STOP: begin
                    tx_line <= 1'b1; // Stop bit
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        tx_done   <= 1'b1;
                        state     <= CLEANUP;
                    end
                end
                CLEANUP: begin
                    tx_done   <= 1'b1;
                    tx_active <= 1'b0;
                    state     <= IDLE;
                end
            endcase
        end
    end
endmodule