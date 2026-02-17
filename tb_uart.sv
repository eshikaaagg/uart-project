`timescale 1ns/1ps

module tb_uart();
    logic clk = 0;
    logic rst_n = 0;
    logic rx_pin = 1;
    logic tx_pin;

    // Clock generation (100MHz)
    always #5 clk = ~clk;

    // Instantiate TOP
    uart_top dut (.*);

    // Task to send a byte into RX pin
    task send_byte(input [7:0] data);
        integer i;
        rx_pin = 0; #8680; // Start bit (868 * 10ns)
        for (i=0; i<8; i++) begin
            rx_pin = data[i]; #8680; // Data bits
        end
        rx_pin = 1; #8680; // Stop bit
    endtask

    initial begin
        $dumpfile("uart_sim.vcd");
        $dumpvars(0, tb_uart);
        
        #20 rst_n = 1;
        #100;
        send_byte(8'hA5); // Send hex A5
        #200000;
        $display("Simulation Finished");
        $finish;
    end
endmodule