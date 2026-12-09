module mux2to1(sel,a,b,y);

input a,b;
input sel;
output wire y;

assign y = (~sel & a) | (sel & b);

endmodule

