\`timescale 1ns / 1ps

module tb_timing_analysis;

    reg reset;
    reg enable;
    reg input_a;
    reg input_b;
    wire output_y;

    reg [4:0] test_vectors [0:15];
    integer i;
    integer pass_count;
    integer fail_count;
    integer fd;
    reg expected_output;

    // The DUT is combinational. Inputs are applied at each 10 ns boundary
    // and output is sampled 1 ns later to allow delta-cycle settling.
    digital_controller dut (
        .reset(reset),
        .enable(enable),
        .input_a(input_a),
        .input_b(input_b),
        .output_y(output_y)
    );

    initial begin
        test_vectors[0]  = 5'b00000; // T01
        test_vectors[1]  = 5'b00010; // T02
        test_vectors[2]  = 5'b00100; // T03
        test_vectors[3]  = 5'b00110; // T04
        test_vectors[4]  = 5'b01000; // T05
        test_vectors[5]  = 5'b01010; // T06
        test_vectors[6]  = 5'b01100; // T07
        test_vectors[7]  = 5'b01111; // T08
        test_vectors[8]  = 5'b10000; // T09
        test_vectors[9]  = 5'b10010; // T10
        test_vectors[10] = 5'b10100; // T11
        test_vectors[11] = 5'b10110; // T12
        test_vectors[12] = 5'b11000; // T13
        test_vectors[13] = 5'b11010; // T14
        test_vectors[14] = 5'b11100; // T15
        test_vectors[15] = 5'b11110; // T16

        pass_count = 0;
        fail_count = 0;

        fd = $fopen("timing_results_simulated.csv", "w");
        if (fd != 0)
            $fdisplay(fd, "test_id,applied_time_ns,sample_time_ns,reset,enable,input_a,input_b,expected,observed,status");

        $display("SWYNEX TASK 04 - TIMING AND RESULTS");
        $display("Inputs applied every 10 ns; outputs sampled 1 ns after each change.");
        $display("ID   Applied(ns) Sample(ns) Expected Observed Status");

        for (i = 0; i < 16; i = i + 1) begin
            {reset, enable, input_a, input_b} = test_vectors[i][4:1];
            expected_output = test_vectors[i][0];
            #1;

            if (output_y === expected_output) begin
                $display("T%02d  %0t          %0t         %b        %b        PASS",
                         i+1, $time-1, $time, expected_output, output_y);
                pass_count = pass_count + 1;
                if (fd != 0)
                    $fdisplay(fd, "T%02d,%0t,%0t,%b,%b,%b,%b,%b,%b,PASS",
                              i+1, $time-1, $time, reset, enable, input_a, input_b, expected_output, output_y);
            end else begin
                $display("T%02d  %0t          %0t         %b        %b        FAIL",
                         i+1, $time-1, $time, expected_output, output_y);
                fail_count = fail_count + 1;
                if (fd != 0)
                    $fdisplay(fd, "T%02d,%0t,%0t,%b,%b,%b,%b,%b,%b,FAIL",
                              i+1, $time-1, $time, reset, enable, input_a, input_b, expected_output, output_y);
            end
            #9;
        end

        // T17: synthetic missing/unknown input. Expected output is X.
        reset = 0; enable = 1; input_a = 1; input_b = 1'bx;
        #1;
        if (output_y === 1'bx) begin
            $display("T17  %0t          %0t         X        X        PASS (synthetic missing input)", $time-1, $time);
            pass_count = pass_count + 1;
            if (fd != 0) $fdisplay(fd, "T17,%0t,%0t,0,1,1,X,X,X,PASS_SYNTHETIC", $time-1, $time);
        end else begin
            $display("T17  %0t          %0t         X        %b        FAIL", $time-1, $time, output_y);
            fail_count = fail_count + 1;
            if (fd != 0) $fdisplay(fd, "T17,%0t,%0t,0,1,1,X,X,%b,FAIL", $time-1, $time, output_y);
        end
        #9;

        // T18: synthetic constraint scenario: reset asserted while all
        // other inputs are HIGH. Reset must force the output LOW.
        reset = 1; enable = 1; input_a = 1; input_b = 1;
        expected_output = 0;
        #1;
        if (output_y === expected_output) begin
            $display("T18  %0t          %0t         0        %b        PASS (reset-priority case)", $time-1, $time, output_y);
            pass_count = pass_count + 1;
            if (fd != 0) $fdisplay(fd, "T18,%0t,%0t,1,1,1,1,0,%b,PASS_SYNTHETIC", $time-1, $time, output_y);
        end else begin
            $display("T18  %0t          %0t         0        %b        FAIL", $time-1, $time, output_y);
            fail_count = fail_count + 1;
            if (fd != 0) $fdisplay(fd, "T18,%0t,%0t,1,1,1,1,0,%b,FAIL", $time-1, $time, output_y);
        end

        $display("-----------------------------------------------");
        $display("Total tests = 18");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        if (fail_count == 0)
            $display("OVERALL RESULT: PASS");
        else
            $display("OVERALL RESULT: FAIL");

        if (fd != 0) $fclose(fd);
        $finish;
    end
endmodule
