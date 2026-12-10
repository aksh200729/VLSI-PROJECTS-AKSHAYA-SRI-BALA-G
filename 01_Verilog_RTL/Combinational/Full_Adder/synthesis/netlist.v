/////////////////////////////////////////////////////////////
// Created by: Synopsys DC Expert(TM) in wire load mode
// Version   : X-2025.06-SP2
// Date      : Thu Dec 10 01:23:41 2026
/////////////////////////////////////////////////////////////


module full_adder ( a, b, cin, sum, carry );
  input a, b, cin;
  output sum, carry;
  wire   n2, n3;

  XOR2_X1 U3 ( .A(cin), .B(n2), .Z(sum) );
  XOR2_X1 U4 ( .A(a), .B(b), .Z(n2) );
  INV_X1 U5 ( .A(n3), .ZN(carry) );
  AOI22_X1 U6 ( .A1(b), .A2(a), .B1(n2), .B2(cin), .ZN(n3) );
endmodule

