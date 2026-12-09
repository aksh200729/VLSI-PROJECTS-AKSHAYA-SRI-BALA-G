module mux_tb;

reg a, b, sel;
wire y;

mux2to1 uut (
    .sel(sel),
    .a(a),
    .b(b),
    .y(y)
);

initial begin

    $dumpfile("mux.vcd");
    $dumpvars(0, mux_tb);

    $monitor("sel=%b a=%b b=%b y=%b", sel, a, b, y);

    sel=0; a=0; b=0; #10;
    sel=0; a=0; b=1; #10;
    sel=0; a=1; b=0; #10;
    sel=0; a=1; b=1; #10;

    sel=1; a=0; b=0; #10;
    sel=1; a=0; b=1; #10;
    sel=1; a=1; b=0; #10;
    sel=1; a=1; b=1; #10;

    $finish;

end

endmodule

