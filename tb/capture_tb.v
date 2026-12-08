`timescale 1ns / 1ps
module capture_tb;
    reg [0:0] reset;
    reg [0:0] other_sda_low;
    reg [0:0] other_scl_low;
    reg [0:0] device_sda_low;
    reg [0:0] device_scl_low;
    reg [0:0] host_valid;
    reg [1:0] kind;
    reg [7:0] ticket;
    reg [7:0] mode;
    reg [0:0] host_take;
    reg [0:0] cancel;
    reg [0:0] row_reset;
    reg [0:0] row_other_sda_low;
    reg [0:0] row_other_scl_low;
    reg [0:0] row_device_sda_low;
    reg [0:0] row_device_scl_low;
    reg [0:0] row_host_valid;
    reg [1:0] row_kind;
    reg [7:0] row_ticket;
    reg [7:0] row_mode;
    reg [0:0] row_host_take;
    reg [0:0] row_cancel;

    reg clk = 0;
    always #25 clk = ~clk;
    reg [1023:0] input_path;
    reg [1023:0] wave_path;
    integer trace;
    integer read_fields;
    integer timestamp_ns;
    integer previous_ns;
    integer rows;

    always @(other_sda_low or other_scl_low or device_sda_low or device_scl_low) begin
        #0.001;
        $display("raw group=0 ns=%0d other_sda_low=%0d other_scl_low=%0d device_sda_low=%0d device_scl_low=%0d", $time, other_sda_low, other_scl_low, device_sda_low, device_scl_low);
    end
    always @(host_valid) begin
        #0.001;
        $display("raw group=1 ns=%0d host_valid=%0d kind=%0d ticket=%0d", $time, host_valid, kind, ticket);
    end
    always @(cancel) begin
        #0.001;
        $display("raw group=2 ns=%0d cancel=%0d host_take=%0d", $time, cancel, host_take);
    end
    tri1 scl, sda;
    assign scl = other_scl_low ? 1'b0 : 1'bz;
    assign scl = device_scl_low ? 1'b0 : 1'bz;
    assign sda = other_sda_low ? 1'b0 : 1'bz;
    assign sda = device_sda_low ? 1'b0 : 1'bz;
    always @(sda or scl) $strobe("bus ns=%0d scl=%b sda=%b", $time, scl, sda);

    initial begin
        reset = 0;
        other_sda_low = 0;
        other_scl_low = 0;
        device_sda_low = 0;
        device_scl_low = 0;
        host_valid = 0;
        kind = 0;
        ticket = 0;
        mode = 0;
        host_take = 0;
        cancel = 0;
        rows = 0;
        previous_ns = 0;
        if (!$value$plusargs("input=%s", input_path) || !$value$plusargs("wave=%s", wave_path))
            $finish_and_return(2);
        trace = $fopen(input_path, "r");
        if (trace == 0)
            $finish_and_return(3);
        $dumpfile(wave_path);
        $dumpvars(0, capture_tb);
        while (!$feof(trace)) begin
            read_fields = $fscanf(trace, "%d %h %h %h %h %h %h %h %h %h %h %h", timestamp_ns,
                       row_reset,
                       row_other_sda_low,
                       row_other_scl_low,
                       row_device_sda_low,
                       row_device_scl_low,
                       row_host_valid,
                       row_kind,
                       row_ticket,
                       row_mode,
                       row_host_take,
                       row_cancel);
            if (read_fields == 12) begin
                if (timestamp_ns < previous_ns)
                    $finish_and_return(4);
                #(timestamp_ns - previous_ns);
                previous_ns = timestamp_ns;
            reset = row_reset;
            other_sda_low = row_other_sda_low;
            other_scl_low = row_other_scl_low;
            device_sda_low = row_device_sda_low;
            device_scl_low = row_device_scl_low;
            host_valid = row_host_valid;
            kind = row_kind;
            ticket = row_ticket;
            mode = row_mode;
            host_take = row_host_take;
            cancel = row_cancel;
                rows = rows + 1;
            end else if (!$feof(trace))
                $finish_and_return(5);
        end
        $fclose(trace);
        if (rows == 0)
            $finish_and_return(6);
        #40;
        $display("capture_rows=%0d last_input_ns=%0d", rows, previous_ns);
        $finish;
    end
endmodule
