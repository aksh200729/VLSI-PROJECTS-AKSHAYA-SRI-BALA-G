module tb_full_adder;

    reg a;
    reg b;
    reg cin;

    wire sum;
    wire carry;

    full_adder uut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .carry(carry)
    );

    initial begin
        $fsdbDumpfile("inter.fsdb");
        $fsdbDumpvars(0, tb_full_adder);

        $monitor("Time=%0t | a=%b b=%b cin=%b | sum=%b carry=%b",
                 $time, a, b, cin, sum, carry);

        // Test case 1: 0 + 0 + 0
        a = 0; b = 0; cin = 0;
        #10;

        // Test case 2: 0 + 0 + 1
        a = 0; b = 0; cin = 1;
        #10;

        // Test case 3: 0 + 1 + 0
        a = 0; b = 1; cin = 0;
        #10;

        // Test case 4: 0 + 1 + 1
        a = 0; b = 1; cin = 1;
        #10;

        // Test case 5: 1 + 0 + 0
        a = 1; b = 0; cin = 0;
        #10;

        // Test case 6: 1 + 0 + 1
        a = 1; b = 0; cin = 1;
        #10;

        // Test case 7: 1 + 1 + 0
        a = 1; b = 1; cin = 0;
        #10;

        // Test case 8: 1 + 1 + 1
        a = 1; b = 1; cin = 1;
        #10;

        $finish;
    end

endmodule
