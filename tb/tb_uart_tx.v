module tb_uart_tx;
    localparam CPB   = 4;
    localparam BIT_T = CPB * 10;

    reg        clk, rst, start;
    reg  [7:0] data;
    wire       tx, busy;
    integer    errors;

    uart_tx #(.CLKS_PER_BIT(CPB)) dut (
        .clk(clk), .rst(rst), .start(start),
        .data(data), .tx(tx), .busy(busy)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task check;
        input        exp;
        input integer idx;
        begin
            if (tx !== exp) begin
                errors = errors + 1;
                $display("FAIL byte=%h bit %0d: tx=%b expected=%b", data, idx, tx, exp);
            end
        end
    endtask

    task send_byte;
        input [7:0] b;
        integer i;
        begin
            @(posedge clk); #1;
            data = b; start = 1;
            @(posedge clk); #1 start = 0;
            @(negedge tx);
            #(BIT_T/2 + 5);
            check(1'b0, -1);
            for (i = 0; i < 8; i = i + 1) begin
                #(BIT_T);
                check(b[i], i);
            end
            #(BIT_T);
            check(1'b1, 8);
            wait (!busy);
            $display("sent %h", b);
        end
    endtask

    initial begin
        errors = 0; rst = 1; start = 0; data = 8'd0;
        @(posedge clk); @(posedge clk); #1 rst = 0;
        send_byte(8'h41);
        send_byte(8'h00);
        send_byte(8'hFF);
        send_byte(8'hA5);
        send_byte(8'h01);
        send_byte(8'h80);
        if (errors == 0) $display("PASS: all bytes OK");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end

    initial begin
        #20000;
        $display("TIMEOUT: simulation hung");
        $finish;
    end
endmodule
