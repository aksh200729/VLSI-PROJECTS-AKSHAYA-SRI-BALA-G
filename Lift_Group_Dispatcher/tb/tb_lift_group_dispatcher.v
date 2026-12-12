
`timescale 1ns/1ps

module tb_lift_group_dispatcher;

    // Clock and reset
    reg clk;
    reg reset;

    // Hall requests
    reg [5:0] hall_up;
    reg [5:0] hall_down;

    // Lift 1 signals
    wire [2:0] lift1_floor;
    wire [1:0] lift1_direction;
    wire lift1_available;

    wire lift1_motor_up;
    wire lift1_motor_down;
    wire lift1_door_open_cmd;
    wire lift1_door_close_cmd;

    wire lift1_alarm;
    wire lift1_safety_fault;

    wire [5:0] lift1_served_up;
    wire [5:0] lift1_served_down;

    wire [5:0] lift1_up_calls;
    wire [5:0] lift1_down_calls;

    // Lift 2 signals
    wire [2:0] lift2_floor;
    wire [1:0] lift2_direction;
    wire lift2_available;

    wire lift2_motor_up;
    wire lift2_motor_down;
    wire lift2_door_open_cmd;
    wire lift2_door_close_cmd;

    wire lift2_alarm;
    wire lift2_safety_fault;

    wire [5:0] lift2_served_up;
    wire [5:0] lift2_served_down;

    wire [5:0] lift2_up_calls;
    wire [5:0] lift2_down_calls;

    // Dispatcher status
    wire [5:0] pending_up;
    wire [5:0] pending_down;

    // Lift input controls
    reg floor_tick1;
    reg floor_tick2;

    reg [5:0] cabin_request1;
    reg [5:0] cabin_request2;

    reg emergency_stop1;
    reg emergency_stop2;

    reg overload1;
    reg overload2;

    reg upper_limit1;
    reg upper_limit2;

    reg lower_limit1;
    reg lower_limit2;

    reg floor_position_valid1;
    reg floor_position_valid2;

    reg position_sensor_fault1;
    reg position_sensor_fault2;

    reg door_obstruction1;
    reg door_obstruction2;

    reg door_open_sensor1;
    reg door_open_sensor2;

    reg door_closed_locked1;
    reg door_closed_locked2;

    reg door_fault_reset1;
    reg door_fault_reset2;

    // Clock generation
    always #5 clk = ~clk;

    // =====================================================
    // GROUP DISPATCHER
    // =====================================================

    group_dispatcher dispatcher (

        .clk(clk),
        .reset(reset),

        .hall_up(hall_up),
        .hall_down(hall_down),

        .lift1_floor(lift1_floor),
        .lift2_floor(lift2_floor),

        .lift1_direction(lift1_direction),
        .lift2_direction(lift2_direction),

        .lift1_available(lift1_available),
        .lift2_available(lift2_available),

        .lift1_served_up(lift1_served_up),
        .lift1_served_down(lift1_served_down),

        .lift2_served_up(lift2_served_up),
        .lift2_served_down(lift2_served_down),

        .lift1_up_calls(lift1_up_calls),
        .lift1_down_calls(lift1_down_calls),

        .lift2_up_calls(lift2_up_calls),
        .lift2_down_calls(lift2_down_calls),

        .pending_up(pending_up),
        .pending_down(pending_down)
    );

    // =====================================================
    // LIFT 1
    // =====================================================

    lift_car #(
        .NUM_FLOORS(6),
        .DOOR_OPEN_CYCLES(3),
        .DOOR_WAIT_CYCLES(4),
        .DOOR_CLOSE_TIMEOUT(5)
    ) lift1 (

        .clk(clk),
        .reset(reset),

        .assigned_up(lift1_up_calls),
        .assigned_down(lift1_down_calls),
        .cabin_request(cabin_request1),

        .floor_tick(floor_tick1),

        .emergency_stop(emergency_stop1),
        .overload(overload1),

        .upper_limit(upper_limit1),
        .lower_limit(lower_limit1),

        .floor_position_valid(floor_position_valid1),
        .position_sensor_fault(position_sensor_fault1),

        .door_obstruction(door_obstruction1),
        .door_open_sensor(door_open_sensor1),
        .door_closed_locked(door_closed_locked1),

        .door_fault_reset(door_fault_reset1),

        .current_floor(lift1_floor),

        .motor_up(lift1_motor_up),
        .motor_down(lift1_motor_down),

        .door_open_command(lift1_door_open_cmd),
        .door_close_command(lift1_door_close_cmd),

        .alarm(lift1_alarm),
        .safety_fault(lift1_safety_fault),

        .direction(lift1_direction),
        .available(lift1_available),

        .served_up(lift1_served_up),
        .served_down(lift1_served_down)
    );

    // =====================================================
    // LIFT 2
    // =====================================================

    lift_car #(
        .NUM_FLOORS(6),
        .DOOR_OPEN_CYCLES(3),
        .DOOR_WAIT_CYCLES(4),
        .DOOR_CLOSE_TIMEOUT(5)
    ) lift2 (

        .clk(clk),
        .reset(reset),

        .assigned_up(lift2_up_calls),
        .assigned_down(lift2_down_calls),
        .cabin_request(cabin_request2),

        .floor_tick(floor_tick2),

        .emergency_stop(emergency_stop2),
        .overload(overload2),

        .upper_limit(upper_limit2),
        .lower_limit(lower_limit2),

        .floor_position_valid(floor_position_valid2),
        .position_sensor_fault(position_sensor_fault2),

        .door_obstruction(door_obstruction2),
        .door_open_sensor(door_open_sensor2),
        .door_closed_locked(door_closed_locked2),

        .door_fault_reset(door_fault_reset2),

        .current_floor(lift2_floor),

        .motor_up(lift2_motor_up),
        .motor_down(lift2_motor_down),

        .door_open_command(lift2_door_open_cmd),
        .door_close_command(lift2_door_close_cmd),

        .alarm(lift2_alarm),
        .safety_fault(lift2_safety_fault),

        .direction(lift2_direction),
        .available(lift2_available),

        .served_up(lift2_served_up),
        .served_down(lift2_served_down)
    );

    // =====================================================
    // FLOOR TICK TASK
    // =====================================================

    task pulse_floor1;
        begin
            @(negedge clk);
            floor_tick1 = 1;

            @(negedge clk);
            floor_tick1 = 0;
        end
    endtask

    // =====================================================
    // MONITOR
    // =====================================================

    always @(posedge clk) begin
        $display(
            "Time=%0t | L1 Floor=%0d | L1 Direction=%b | Motor UP=%b | Door Open=%b | Served UP=%b | Pending UP=%b",
            $time,
            lift1_floor,
            lift1_direction,
            lift1_motor_up,
            lift1_door_open_cmd,
            lift1_served_up,
            pending_up
        );
    end

    // =====================================================
    // TEST SEQUENCE
    // =====================================================

    initial begin

        // Waveform generation
        $dumpfile("lift_dispatcher.vcd");
        $dumpvars(0, tb_lift_group_dispatcher);

        // Initialize clock
        clk = 0;

        // Initialize reset
        reset = 1;

        // No hall requests initially
        hall_up = 0;
        hall_down = 0;

        // No cabin requests
        cabin_request1 = 0;
        cabin_request2 = 0;

        // Floor movement controls
        floor_tick1 = 0;
        floor_tick2 = 0;

        // Safety inputs
        emergency_stop1 = 0;
        emergency_stop2 = 0;

        overload1 = 0;
        overload2 = 0;

        upper_limit1 = 0;
        upper_limit2 = 0;

        lower_limit1 = 0;
        lower_limit2 = 0;

        floor_position_valid1 = 1;
        floor_position_valid2 = 1;

        position_sensor_fault1 = 0;
        position_sensor_fault2 = 0;

        // Door inputs
        door_obstruction1 = 0;
        door_obstruction2 = 0;

        door_open_sensor1 = 0;
        door_open_sensor2 = 0;

        door_closed_locked1 = 1;
        door_closed_locked2 = 1;

        door_fault_reset1 = 0;
        door_fault_reset2 = 0;

        // Release reset
        repeat(3) @(negedge clk);
        reset = 0;

        repeat(2) @(negedge clk);

        // -------------------------------------------------
        // TEST 1: Give UP request at floor 3
        // -------------------------------------------------

        $display("\nTEST 1: UP request at floor 3");

        hall_up = 6'b001000;

        @(negedge clk);
        hall_up = 0;

        // Wait for dispatcher assignment
        wait(lift1_up_calls[3] == 1'b1);

        if (lift1_up_calls[3] && !lift2_up_calls[3])
            $display("PASS: Dispatcher assigned request to Lift 1");
        else
            $fatal(1, "FAIL: Incorrect lift assignment");

        // -------------------------------------------------
        // TEST 2: Lift 1 starts moving UP
        // -------------------------------------------------

        wait(lift1_direction == 2'b01);

        $display("PASS: Lift 1 started moving UP");

        // -------------------------------------------------
        // TEST 3: Move from floor 0 to floor 3
        // -------------------------------------------------

        $display("\nTEST 3: Lift 1 travelling to floor 3");

        pulse_floor1();
        pulse_floor1();
        pulse_floor1();

        wait(lift1_floor == 3);

        $display("PASS: Lift 1 reached floor 3");

        // Wait for served feedback
        wait(lift1_served_up[3] == 1'b1);

        $display("PASS: Lift 1 served the UP request");

        // -------------------------------------------------
        // TEST 4: Door opening
        // -------------------------------------------------

        wait(lift1_door_open_cmd == 1'b1);

        $display("Lift 1 door opening");

        // Model door opening sensor
        @(negedge clk);
        door_closed_locked1 = 0;
        door_open_sensor1 = 1;

        // Wait until door starts closing
        wait(lift1_door_close_cmd == 1'b1);

        $display("Lift 1 door closing");

        // Model door fully closed and locked
        @(negedge clk);
        door_open_sensor1 = 0;
        door_closed_locked1 = 1;

        // -------------------------------------------------
        // TEST 5: Lift returns to IDLE
        // -------------------------------------------------

        wait(lift1_direction == 2'b00);

        $display("PASS: Lift returned to IDLE");

        // Allow dispatcher to clear assignment masks
        repeat(3) @(negedge clk);

        // -------------------------------------------------
        // TEST 6: Pending request cleared
        // -------------------------------------------------

        if (pending_up[3] == 0)
            $display("PASS: Dispatcher cleared the served request");
        else
            $fatal(1, "FAIL: Pending request was not cleared");

        if (lift1_up_calls[3] == 0)
            $display("PASS: Lift 1 assignment cleared");
        else
            $fatal(1, "FAIL: Lift 1 assignment was not cleared");

        $display("\n====================================");
        $display("       ALL TESTS PASSED");
        $display("====================================\n");

        #20;
        $finish;

    end

    // Simulation timeout
    initial begin
        #5000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule

