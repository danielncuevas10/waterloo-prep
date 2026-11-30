module adder8 (
  input  logic [7:0] a,
  input  logic [7:0] b,
  input  logic       cin,
  output logic [7:0] sum,
  output logic       cout
);
  logic [8:0] c;

  assign c[0] = cin;
  assign cout = c[8];

  full_adder f0 (.a(a[0]), .b(b[0]), .cin(c[0]), .s(sum[0]), .cout(c[1]));
  full_adder f1 (.a(a[1]), .b(b[1]), .cin(c[1]), .s(sum[1]), .cout(c[2]));
  full_adder f2 (.a(a[2]), .b(b[2]), .cin(c[2]), .s(sum[2]), .cout(c[3]));
  full_adder f3 (.a(a[3]), .b(b[3]), .cin(c[3]), .s(sum[3]), .cout(c[4]));
  full_adder f4 (.a(a[4]), .b(b[4]), .cin(c[4]), .s(sum[4]), .cout(c[5]));
  full_adder f5 (.a(a[5]), .b(b[5]), .cin(c[5]), .s(sum[5]), .cout(c[6]));
  full_adder f6 (.a(a[6]), .b(b[6]), .cin(c[6]), .s(sum[6]), .cout(c[7]));
  full_adder f7 (.a(a[7]), .b(b[7]), .cin(c[7]), .s(sum[7]), .cout(c[8]));
endmodule