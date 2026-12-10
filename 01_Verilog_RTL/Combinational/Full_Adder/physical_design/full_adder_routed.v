// IC Compiler II Version X-2025.06-SP2 Verilog Writer
// Generated on 12/10/2026 at 1:56:58
// Library Name: full_adder_lib
// Block Name: full_adder
// User Label: 
// Write Command: write_verilog /home/stic16/Synopsys/project/Akshaya/3_physical_design/fulladder_report/full_adder_routed.v
module full_adder ( a , b , cin , sum , carry ) ;
input  a ;
input  b ;
input  cin ;
output sum ;
output carry ;

XOR2_X1 U3 ( .A ( cin ) , .B ( n2 ) , .Z ( sum ) ) ;
XOR2_X1 U4 ( .A ( a ) , .B ( b ) , .Z ( n2 ) ) ;
INV_X1 U5 ( .A ( n3 ) , .ZN ( carry ) ) ;
AOI22_X1 U6 ( .A1 ( b ) , .A2 ( a ) , .B1 ( n2 ) , .B2 ( cin ) , .ZN ( n3 ) ) ;
endmodule


