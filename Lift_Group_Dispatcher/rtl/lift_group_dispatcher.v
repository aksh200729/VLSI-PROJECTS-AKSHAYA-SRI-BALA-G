
`timescale 1ns/1ps

// ============================================================
// TWO-LIFT GROUP DISPATCHER
// ============================================================

module group_dispatcher #(
    parameter integer NUM_FLOORS = 6,
    parameter integer FLOOR_WIDTH = $clog2(NUM_FLOORS)
)(
    input  wire clk,
    input  wire reset,

    input  wire [NUM_FLOORS-1:0] hall_up,
    input  wire [NUM_FLOORS-1:0] hall_down,

    input  wire [FLOOR_WIDTH-1:0] lift1_floor,
    input  wire [FLOOR_WIDTH-1:0] lift2_floor,

    input  wire [1:0] lift1_direction,
    input  wire [1:0] lift2_direction,

    input  wire lift1_available,
    input  wire lift2_available,

    input  wire [NUM_FLOORS-1:0] lift1_served_up,
    input  wire [NUM_FLOORS-1:0] lift1_served_down,
    input  wire [NUM_FLOORS-1:0] lift2_served_up,
    input  wire [NUM_FLOORS-1:0] lift2_served_down,

    output reg [NUM_FLOORS-1:0] lift1_up_calls,
    output reg [NUM_FLOORS-1:0] lift1_down_calls,
    output reg [NUM_FLOORS-1:0] lift2_up_calls,
    output reg [NUM_FLOORS-1:0] lift2_down_calls,

    output reg [NUM_FLOORS-1:0] pending_up,
    output reg [NUM_FLOORS-1:0] pending_down
);

    // Direction encoding
    localparam IDLE = 2'b00;
    localparam UP   = 2'b01;
    localparam DOWN = 2'b10;

    // Owner encoding
    localparam NONE  = 2'b00;
    localparam LIFT1 = 2'b01;
    localparam LIFT2 = 2'b10;

    reg [1:0] owner_up   [0:NUM_FLOORS-1];
    reg [1:0] owner_down [0:NUM_FLOORS-1];

    integer i;
    integer distance1;
    integer distance2;
    integer score1;
    integer score2;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pending_up   <= 0;
            pending_down <= 0;

            lift1_up_calls   <= 0;
            lift1_down_calls <= 0;
            lift2_up_calls   <= 0;
            lift2_down_calls <= 0;

            for (i = 0; i < NUM_FLOORS; i = i + 1) begin
                owner_up[i]   <= NONE;
                owner_down[i] <= NONE;
            end
        end
        else begin

            // Remove completed calls
            for (i = 0; i < NUM_FLOORS; i = i + 1) begin

                if (lift1_served_up[i] || lift2_served_up[i]) begin
                    pending_up[i] <= 0;
                    owner_up[i] <= NONE;
                end

                if (lift1_served_down[i] || lift2_served_down[i]) begin
                    pending_down[i] <= 0;
                    owner_down[i] <= NONE;
                end

            end

            // Assign new UP calls
            for (i = 0; i < NUM_FLOORS; i = i + 1) begin

                if (hall_up[i] && !pending_up[i] &&
                    !lift1_served_up[i] && !lift2_served_up[i]) begin

                    pending_up[i] <= 1;

                    distance1 = (lift1_floor > i) ?
                                lift1_floor - i : i - lift1_floor;

                    distance2 = (lift2_floor > i) ?
                                lift2_floor - i : i - lift2_floor;

                    score1 = distance1;
                    score2 = distance2;

                    // Direction penalties
                    if (lift1_direction == DOWN && lift1_floor <= i)
                        score1 = score1 + 4;

                    if (lift1_direction == UP && lift1_floor > i)
                        score1 = score1 + 4;

                    if (lift2_direction == DOWN && lift2_floor <= i)
                        score2 = score2 + 4;

                    if (lift2_direction == UP && lift2_floor > i)
                        score2 = score2 + 4;

                    // Availability penalties
                    if (!lift1_available)
                        score1 = 10000;

                    if (!lift2_available)
                        score2 = 10000;

                    if (score1 <= score2)
                        owner_up[i] <= LIFT1;
                    else
                        owner_up[i] <= LIFT2;
                end
            end

            // Assign new DOWN calls
            for (i = 0; i < NUM_FLOORS; i = i + 1) begin

                if (hall_down[i] && !pending_down[i] &&
                    !lift1_served_down[i] && !lift2_served_down[i]) begin

                    pending_down[i] <= 1;

                    distance1 = (lift1_floor > i) ?
                                lift1_floor - i : i - lift1_floor;

                    distance2 = (lift2_floor > i) ?
                                lift2_floor - i : i - lift2_floor;

                    score1 = distance1;
                    score2 = distance2;

                    if (lift1_direction == UP && lift1_floor >= i)
                        score1 = score1 + 4;

                    if (lift1_direction == DOWN && lift1_floor < i)
                        score1 = score1 + 4;

                    if (lift2_direction == UP && lift2_floor >= i)
                        score2 = score2 + 4;

                    if (lift2_direction == DOWN && lift2_floor < i)
                        score2 = score2 + 4;

                    if (!lift1_available)
                        score1 = 10000;

                    if (!lift2_available)
                        score2 = 10000;

                    if (score1 <= score2)
                        owner_down[i] <= LIFT1;
                    else
                        owner_down[i] <= LIFT2;
                end
            end

            // Update lift assignment masks
            for (i = 0; i < NUM_FLOORS; i = i + 1) begin

                if (owner_up[i] == LIFT1)
                    lift1_up_calls[i] <= 1;
                else if (owner_up[i] == NONE)
                    lift1_up_calls[i] <= 0;

                if (owner_up[i] == LIFT2)
                    lift2_up_calls[i] <= 1;
                else if (owner_up[i] == NONE)
                    lift2_up_calls[i] <= 0;

                if (owner_down[i] == LIFT1)
                    lift1_down_calls[i] <= 1;
                else if (owner_down[i] == NONE)
                    lift1_down_calls[i] <= 0;

                if (owner_down[i] == LIFT2)
                    lift2_down_calls[i] <= 1;
                else if (owner_down[i] == NONE)
                    lift2_down_calls[i] <= 0;

            end
        end
    end

endmodule


// ============================================================
// INDIVIDUAL LIFT CONTROLLER
// Instantiate this module twice.
// ============================================================

module lift_car #(
    parameter integer NUM_FLOORS = 6,
    parameter integer FLOOR_WIDTH = $clog2(NUM_FLOORS),

    parameter integer FLOOR_TRAVEL_CYCLES = 100,
    parameter integer DOOR_OPEN_CYCLES = 50,
    parameter integer DOOR_WAIT_CYCLES = 100,
    parameter integer DOOR_CLOSE_TIMEOUT = 100
)(
    input  wire clk,
    input  wire reset,

    input  wire [NUM_FLOORS-1:0] assigned_up,
    input  wire [NUM_FLOORS-1:0] assigned_down,
    input  wire [NUM_FLOORS-1:0] cabin_request,

    input  wire floor_tick,

    input  wire emergency_stop,
    input  wire overload,

    input  wire upper_limit,
    input  wire lower_limit,

    input  wire floor_position_valid,
    input  wire position_sensor_fault,

    input  wire door_obstruction,
    input  wire door_open_sensor,
    input  wire door_closed_locked,

    input  wire door_fault_reset,

    output reg [FLOOR_WIDTH-1:0] current_floor,

    output reg motor_up,
    output reg motor_down,

    output reg door_open_command,
    output reg door_close_command,

    output reg alarm,
    output reg safety_fault,

    output reg [1:0] direction,

    output wire available,

    output reg [NUM_FLOORS-1:0] served_up,
    output reg [NUM_FLOORS-1:0] served_down
);

    localparam IDLE      = 4'd0;
    localparam MOVE_UP   = 4'd1;
    localparam MOVE_DOWN = 4'd2;
    localparam OPENING   = 4'd3;
    localparam WAITING   = 4'd4;
    localparam CLOSING   = 4'd5;
    localparam FAULT     = 4'd6;

    localparam DIR_IDLE = 2'b00;
    localparam DIR_UP   = 2'b01;
    localparam DIR_DOWN = 2'b10;

    reg [3:0] state;

    reg [NUM_FLOORS-1:0] cabin_pending;

    reg [31:0] timer_count;
    reg [31:0] travel_count;

    wire [NUM_FLOORS-1:0] all_requests;
    wire request_here;
    wire request_above;
    wire request_below;

    assign all_requests =
        assigned_up | assigned_down | cabin_pending;

    assign request_here = all_requests[current_floor];

    integer k;
    reg above_found;
    reg below_found;

    always @(*) begin
        above_found = 0;
        below_found = 0;

        for ( k = 0; k < NUM_FLOORS; k = k + 1) begin
            if (k > current_floor && all_requests[k])
                above_found = 1;

            if (k < current_floor && all_requests[k])
                below_found = 1;
        end
    end

    assign request_above = above_found;
    assign request_below = below_found;

    // Safety supervisor and output interlocks
    assign available =
        !safety_fault &&
        !emergency_stop &&
        !overload &&
        !position_sensor_fault &&
        floor_position_valid;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            safety_fault <= 0;
            alarm <= 0;
        end
        else begin

            if (emergency_stop ||
                position_sensor_fault ||
                !floor_position_valid ||
                (upper_limit && lower_limit))
                safety_fault <= 1;

            if (door_fault_reset &&
                !emergency_stop &&
                !position_sensor_fault &&
                floor_position_valid &&
                !(upper_limit && lower_limit))
                safety_fault <= 0;

            alarm <= emergency_stop ||
                     overload ||
                     safety_fault ||
                     position_sensor_fault;
        end
    end

    // Main lift FSM
    always @(posedge clk or posedge reset) begin

        if (reset) begin
            state <= IDLE;
            current_floor <= 0;
            direction <= DIR_IDLE;

            motor_up <= 0;
            motor_down <= 0;

            door_open_command <= 0;
            door_close_command <= 0;

            timer_count <= 0;
            travel_count <= 0;

            cabin_pending <= 0;
            served_up <= 0;
            served_down <= 0;
        end
        else begin

            served_up <= 0;
            served_down <= 0;

            motor_up <= 0;
            motor_down <= 0;

            door_open_command <= 0;
            door_close_command <= 0;

            // Capture cabin requests
            cabin_pending <= cabin_pending | cabin_request;

            if (emergency_stop || safety_fault ||
                position_sensor_fault || !floor_position_valid) begin

                state <= FAULT;
                timer_count <= 0;
                travel_count <= 0;
            end

            else begin

                case (state)

                    IDLE: begin
                        timer_count <= 0;
                        travel_count <= 0;
                        direction <= DIR_IDLE;

                        if (request_here) begin
                            state <= OPENING;

                            served_up[current_floor] <=
                                assigned_up[current_floor];

                            served_down[current_floor] <=
                                assigned_down[current_floor];

                            cabin_pending[current_floor] <= 0;
                        end

                        else if (request_above) begin
                            state <= MOVE_UP;
                            direction <= DIR_UP;
                        end

                        else if (request_below) begin
                            state <= MOVE_DOWN;
                            direction <= DIR_DOWN;
                        end
                    end

                    MOVE_UP: begin

                        direction <= DIR_UP;

                        if (overload) begin
                            state <= FAULT;
                        end

                        else if (upper_limit) begin
                            state <= FAULT;
                        end

                        else if (!door_closed_locked) begin
                            state <= FAULT;
                        end

                        else if (request_here) begin
                            state <= OPENING;

                            served_up[current_floor] <=
                                assigned_up[current_floor];

                            served_down[current_floor] <=
                                assigned_down[current_floor];

                            cabin_pending[current_floor] <= 0;
                        end

                        else if (!request_above) begin
                            if (request_below) begin
                                state <= MOVE_DOWN;
                                direction <= DIR_DOWN;
                            end
                            else begin
                                state <= IDLE;
                                direction <= DIR_IDLE;
                            end
                        end

                        else if (floor_tick) begin
                            if (current_floor < NUM_FLOORS-1)
                                current_floor <= current_floor + 1'b1;
                        end
                    end

                    MOVE_DOWN: begin

                        direction <= DIR_DOWN;

                        if (overload) begin
                            state <= FAULT;
                        end

                        else if (lower_limit) begin
                            state <= FAULT;
                        end

                        else if (!door_closed_locked) begin
                            state <= FAULT;
                        end

                        else if (request_here) begin
                            state <= OPENING;

                            served_up[current_floor] <=
                                assigned_up[current_floor];

                            served_down[current_floor] <=
                                assigned_down[current_floor];

                            cabin_pending[current_floor] <= 0;
                        end

                        else if (!request_below) begin
                            if (request_above) begin
                                state <= MOVE_UP;
                                direction <= DIR_UP;
                            end
                            else begin
                                state <= IDLE;
                                direction <= DIR_IDLE;
                            end
                        end

                        else if (floor_tick) begin
                            if (current_floor > 0)
                                current_floor <= current_floor - 1'b1;
                        end
                    end

                    OPENING: begin

                        door_open_command <= 1;

                        // Sensor confirms fully open
                        if (door_open_sensor) begin
                            timer_count <= 0;
                            state <= WAITING;
                        end

                        else if (timer_count >= DOOR_OPEN_CYCLES) begin
                            state <= FAULT;
                            timer_count <= 0;
                        end

                        else begin
                            timer_count <= timer_count + 1'b1;
                        end
                    end

                    WAITING: begin

                        door_open_command <= 1;

                        if (door_obstruction) begin
                            timer_count <= 0;
                        end

                        else if (timer_count >= DOOR_WAIT_CYCLES) begin
                            timer_count <= 0;
                            state <= CLOSING;
                        end

                        else begin
                            timer_count <= timer_count + 1'b1;
                        end
                    end

                    CLOSING: begin

                        door_close_command <= !door_obstruction;

                        // Obstruction: reopen
                        if (door_obstruction) begin
                            timer_count <= 0;
                            state <= OPENING;
                        end

                        // Closed and locked confirmation
                        else if (door_closed_locked) begin
                            timer_count <= 0;

                            if (request_above) begin
                                state <= MOVE_UP;
                                direction <= DIR_UP;
                            end
                            else if (request_below) begin
                                state <= MOVE_DOWN;
                                direction <= DIR_DOWN;
                            end
                            else begin
                                state <= IDLE;
                                direction <= DIR_IDLE;
                            end
                        end

                        else if (timer_count >= DOOR_CLOSE_TIMEOUT) begin
                            state <= FAULT;
                            timer_count <= 0;
                        end

                        else begin
                            timer_count <= timer_count + 1'b1;
                        end
                    end

                    FAULT: begin
                        motor_up <= 0;
                        motor_down <= 0;
                        door_open_command <= 0;
                        door_close_command <= 0;
                        direction <= DIR_IDLE;
                        timer_count <= 0;

                        if (door_fault_reset &&
                            !emergency_stop &&
                            !overload &&
                            !position_sensor_fault &&
                            floor_position_valid &&
                            door_closed_locked) begin
                            state <= IDLE;
                        end
                    end

                    default: begin
                        state <= FAULT;
                    end

                endcase

                // Motor outputs are allowed only when safe
                if (available && !overload &&
                    door_closed_locked) begin

                    if (state == MOVE_UP && !upper_limit)
                        motor_up <= 1;

                    if (state == MOVE_DOWN && !lower_limit)
                        motor_down <= 1;
                end
            end
        end
    end

endmodule
