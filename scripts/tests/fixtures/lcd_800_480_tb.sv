module lcd_800_480_tb;
    bit clk, reset_n;
    wire de;
    wire [9:0] x;
    wire [8:0] y;

    lcd_800_480 dut (
        .PixelClk (clk), .nRST (reset_n),
        .LCD_DE (de), .x (x), .y (y)
    );

    always #1 clk = ~clk;

    // Release reset after the DUT samples it on the first rising edge.
    always @(posedge clk)
        reset_n <= 1;

    initial begin
        // Sample the current pixel before the DUT advances its counters.
        wait (reset_n);
        @(posedge clk);

        repeat (2) begin
            for (int line = 0; line < 525; line ++)
                for (int pixel = 0; pixel < 1192; pixel ++) begin
                    if (dut.PixelCount !== pixel || dut.LineCount !== line)
                        $fatal (1, "Expected counters (%0d,%0d), got (%0d,%0d)",
                                pixel, line, dut.PixelCount, dut.LineCount);

                    if (de !== (pixel >= 182 && pixel < 982 && line < 480))
                        $fatal (1, "Unexpected DE=%b at pixel %0d, line %0d", de, pixel, line);

                    if (de && (x !== pixel - 182 || y !== line))
                        $fatal (1, "Expected (%0d,%0d), got (%0d,%0d)", pixel - 182, line, x, y);

                    @(posedge clk);
                end

            if (dut.PixelCount !== 0 || dut.LineCount !== 0)
                $fatal (1, "Frame did not wrap to (0,0)");
        end
        $finish;
    end
endmodule
