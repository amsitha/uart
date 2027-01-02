module tb_loopback;
localparam CPB=4;
reg clk, rst, start;
reg [7:0]tx_data;
wire line, busy, valid;
wire [7:0]rx_data;
integer errors;
uart_tx #(.CLKS_PER_BIT(CPB))
u_tx(.clk(clk), .rst(rst), .start(start), .data(tx_data), .tx(line), .busy(busy));
uart_rx #(.CLKS_PER_BIT(CPB))
u_rx(.clk(clk), .rst(rst), .rx(line), .data(rx_data), .valid(valid));
initial clk=0;
always #5 clk=~clk;
task send_and_check;
input [7:0]b;
begin
    @(posedge clk); #1;
    tx_data = b;
    start = 1;
    @(posedge clk); 
    #1 
    start = 0;
    @(posedge valid);
    #1;
    if (rx_data !== b) begin
    errors = errors + 1;
    $display("FAIL sent=%h got=%h", b, rx_data);
    end else begin
    $display("OK   sent=%h got=%h", b, rx_data);
    end
    wait(!busy);
end
endtask
    initial begin
        errors = 0; rst = 1; start = 0; tx_data = 8'd0;
        @(posedge clk); @(posedge clk); #1 rst = 0;
        send_and_check(8'h41);
        send_and_check(8'h00);
        send_and_check(8'hFF);
        send_and_check(8'hA5);
        send_and_check(8'h01);
        send_and_check(8'h80);
        send_and_check(8'h3C);

        if (errors == 0) $display("PASS: loopback OK");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
    initial $monitor("t=%0t line=%b rx_s2=%b rx_state=%0d valid=%b", $time, line, u_rx.rx_s2, u_rx.state, valid);
    initial begin
        #50000;
        $display("TIMEOUT: receiver never raised valid");
        $finish;
    end
endmodule




