# 🚀 Two-Lift Group Dispatcher | My First RTL-to-GDSII Project

### From Verilog RTL Design to Physical Design using Synopsys Tools

This project marks my first hands-on experience taking a digital design from **RTL coding all the way to GDSII generation**.

As an Electronics and Communication Engineering student interested in VLSI design, I wanted to go beyond writing Verilog code and understand what actually happens after RTL is written. This project gave me an opportunity to explore the complete ASIC design flow, work with industry-standard Synopsys tools, and understand how a digital design gradually transforms into a physical layout.

---

## 1. What is this project about?

Imagine a building with two elevators serving multiple floors.

When someone presses an UP or DOWN button on a particular floor, the system must decide which elevator should respond to that request.

Instead of assigning every request randomly, the system considers factors such as:

- Current floor of each elevator.
- Current direction of movement.
- Distance between the elevator and the requested floor.
- Availability of each elevator.
- Pending UP and DOWN requests.

The objective is to distribute requests intelligently between the two elevators and avoid unnecessary movement.

I implemented this concept using Verilog, dividing the design into two major modules.

## 2. Design Architecture

The RTL consists of two main modules:

### A. Group Dispatcher (`group_dispatcher`)

This module acts as the decision-making unit of the system.

Its responsibilities include:

- Receiving UP and DOWN hall-call requests.
- Monitoring the current floor of both elevators.
- Checking each elevator's direction and availability.
- Calculating the distance to a requested floor.
- Applying a penalty when an elevator is moving away from the requested floor.
- Assigning requests to the more suitable elevator.
- Tracking pending requests and clearing them when the corresponding elevator reports that they have been served.

The dispatcher uses a distance-based allocation approach with a direction penalty to make its decision.

### B. Lift Controller (`lift_car`)

This module represents the controller of an individual elevator.

It manages:

- Elevator movement between floors.
- UP and DOWN motor control.
- Cabin floor requests.
- Door opening and closing operations.
- Door obstruction handling.
- Emergency-stop and fault conditions.
- Floor-position and limit-switch monitoring.

The lift controller is implemented using a Finite State Machine (FSM).

The major states are:

| State | Function |
|---|---|
| IDLE | Waits for a request |
| MOVE_UP | Moves the elevator upward |
| MOVE_DOWN | Moves the elevator downward |
| OPENING | Opens the elevator door |
| WAITING | Keeps the door open |
| CLOSING | Closes the elevator door |
| FAULT | Handles fault conditions |

## 3. Tools and Technologies Used

This project helped me get hands-on experience with the following tools:

| Tool | Purpose |
|---|---|
| Verilog HDL | RTL design |
| Synopsys VCS | RTL simulation |
| Synopsys Verdi | Waveform analysis and debugging |
| Synopsys Design Compiler | Logic synthesis |
| Synopsys IC Compiler II | Physical design and routing |
| Nangate45 | Standard-cell technology library |
| Linux | EDA tool environment |
| Tcl | Automation of synthesis and physical-design flows |
| Git and GitHub | Version control and project documentation |

## 4. My RTL-to-GDSII Journey

One of the most valuable parts of this project was understanding the stages involved in converting RTL into a physical layout.

### Stage 1: RTL Design

I started by writing the Verilog modules for the group dispatcher and individual lift controller.

At this stage, I focused on understanding the design requirements, defining the inputs and outputs, implementing the allocation logic, and developing the FSM.

### Stage 2: Functional Simulation

I used Synopsys VCS to compile and simulate the RTL.

I also explored Verdi to inspect signal transitions and understand how the design behaves over time.

Waveform analysis helped me observe request assignment, floor movement, direction changes, served-request feedback, and door-control signals.

### Stage 3: Logic Synthesis

Next, I moved to Synopsys Design Compiler.

The RTL was synthesized using the Nangate45 standard-cell library.

This stage helped me understand how behavioural RTL is converted into a gate-level netlist.

I also generated reports for:

- Area
- Timing
- Power

### Stage 4: Physical Design

After synthesis, I explored the physical-design flow using Synopsys IC Compiler II.

The flow involved:

- Technology and reference-library setup.
- Design initialization.
- Floorplanning.
- Power and ground planning.
- Standard-cell placement.
- Placement optimization.
- Routing.
- Timing and physical verification reports.

### Stage 5: GDSII Generation

The final stage involved generating the GDSII layout output.

This was an important milestone for me because it helped connect the RTL code I initially wrote with the physical representation of the design.

## 5. Repository Structure

```text
Lift_Group_Dispatcher/
│
├── rtl/
│   └── lift_group_dispatcher.v
│
├── tb/
│   └── tb_lift_group_dispatcher.v
│
├── synthesis/
│   ├── group_dispatcher_report/
│   └── lift_group_dispatcher_report/
│
├── physical_design/
│   └── lift_group_dispatcher_report/
│
├── scripts/
│   ├── run_synth.tcl
│   ├── run_icc2.tcl
│   └── build_ndm.tcl
│
└── README.md
```

## 6. What I Learned

This project was not just about writing Verilog code. It was about understanding how different stages of the VLSI design flow connect with each other.

Some of my major learnings were:

- Designing combinational and sequential logic using Verilog.
- Understanding FSM-based controller design.
- Writing and debugging testbenches.
- Compiling and simulating RTL using Synopsys VCS.
- Analysing waveforms using Verdi.
- Understanding RTL-to-gate-level synthesis.
- Exploring area, timing and power reports.
- Learning the basics of floorplanning, placement and routing.
- Working with Tcl scripts to automate EDA tools.
- Understanding the importance of physical verification.

I also encountered errors and tool-configuration issues during implementation. Debugging them helped me become more comfortable working in a Linux-based EDA environment.

## 7. Project Outputs

The repository contains the following implementation artifacts:

- Original RTL source code.
- Functional testbench.
- Synthesized gate-level netlists.
- Timing, area and power reports.
- Physical-design routed Verilog.
- SDF output.
- GDSII layout.
- QoR, DRC and LVS reports.
- Tcl scripts used for synthesis and physical design.

Please refer to the individual reports for the actual results and verification status of each implementation.

## 8. Future Improvements

I would like to continue improving this project by:

- Expanding the testbench to cover more request combinations.
- Testing simultaneous UP and DOWN requests.
- Testing elevator unavailability and reassignment scenarios.
- Improving the safety and fault-handling logic.
- Refining timing constraints and synthesis results.
- Further exploring timing closure and physical verification.

## 9. A Note About This Project

This is my first hands-on RTL-to-GDSII project, and it has been an important step in my VLSI learning journey.

I started with an idea of how two elevators could share requests efficiently. I then translated that idea into RTL, simulated the design, synthesized it, explored physical design, and generated a GDSII output.

There is still a lot more to learn, but this project gave me a practical understanding of the ASIC implementation flow and motivated me to explore RTL design and physical design in greater depth.

**This is just the beginning of my VLSI journey!**

---

*Designed and implemented as part of my hands-on VLSI learning journey.*
