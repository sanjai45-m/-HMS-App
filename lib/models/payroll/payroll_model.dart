class PayrollSummaryResponse {
  final List<EmployeePayroll> employees;
  final double totalCurrentMonthPayable;
  final double totalPendingAmount;

  PayrollSummaryResponse({
    required this.employees,
    required this.totalCurrentMonthPayable,
    required this.totalPendingAmount,
  });

  factory PayrollSummaryResponse.fromJson(Map<String, dynamic> json) {
    return PayrollSummaryResponse(
      employees: (json['employees'] as List)
          .map((e) => EmployeePayroll.fromJson(e))
          .toList(),
      totalCurrentMonthPayable: (json['totalCurrentMonthPayable'] as num)
          .toDouble(),
      totalPendingAmount: (json['totalPendingAmount'] as num).toDouble(),
    );
  }
}

class EmployeePayroll {
  final int employeeId;
  final String employeeName;
  final String department;
  final double monthlySalary;
  final double currentMonthPayable;
  final double pendingAmount;

  EmployeePayroll({
    required this.employeeId,
    required this.employeeName,
    required this.department,
    required this.monthlySalary,
    required this.currentMonthPayable,
    required this.pendingAmount,
  });

  factory EmployeePayroll.fromJson(Map<String, dynamic> json) {
    return EmployeePayroll(
      employeeId: json['employeeId'],
      employeeName: json['employeeName'],
      department: json['department'],
      monthlySalary: (json['monthlySalary'] as num).toDouble(),
      currentMonthPayable: (json['currentMonthPayable'] as num).toDouble(),
      pendingAmount: (json['pendingAmount'] as num).toDouble(),
    );
  }
}
