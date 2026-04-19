class EmployeeSalaryDetailResponse {
  final int employeeId;
  final String employeeName;
  final String department;
  final int presentDays;
  final int absentDays;
  final int paidLeaveDays;
  final int halfDays;
  final int holidayDays;
  final double monthlySalary;
  final double payableForMonth;
  final double pendingTillMonth;
  final List<AttendanceDay> attendanceDays;
  final List<Payment> payments;

  EmployeeSalaryDetailResponse({
    required this.employeeId,
    required this.employeeName,
    required this.department,
    required this.presentDays,
    required this.absentDays,
    required this.paidLeaveDays,
    required this.halfDays,
    required this.holidayDays,
    required this.monthlySalary,
    required this.payableForMonth,
    required this.pendingTillMonth,
    required this.attendanceDays,
    required this.payments,
  });

  factory EmployeeSalaryDetailResponse.fromJson(Map<String, dynamic> json) {
    return EmployeeSalaryDetailResponse(
      employeeId: json['employeeId'],
      employeeName: json['employeeName'],
      department: json['department'],
      presentDays: json['presentDays'] ?? 0,
      absentDays: json['absentDays'] ?? 0,
      paidLeaveDays: json['paidLeaveDays'] ?? 0,
      halfDays: json['halfDays'] ?? 0,
      holidayDays: json['holidayDays'] ?? 0,
      monthlySalary: (json['monthlySalary'] as num).toDouble(),
      payableForMonth: (json['payableForMonth'] as num).toDouble(),
      pendingTillMonth: (json['pendingTillMonth'] as num).toDouble(),
      attendanceDays: (json['attendanceDays'] as List)
          .map((e) => AttendanceDay.fromJson(e))
          .toList(),
      payments: (json['payments'] as List)
          .map((e) => Payment.fromJson(e))
          .toList(),
    );
  }
}

class AttendanceDay {
  final String date;
  final String status;

  AttendanceDay({required this.date, required this.status});

  factory AttendanceDay.fromJson(Map<String, dynamic> json) {
    return AttendanceDay(date: json['date'], status: json['status']);
  }
}

class Payment {
  final int salaryTransactionId;
  final String transactionDate;
  final double amount;
  final String paymentMode;
  final String paymentType;
  final String? remarks;

  Payment({
    required this.salaryTransactionId,
    required this.transactionDate,
    required this.amount,
    required this.paymentMode,
    required this.paymentType,
    required this.remarks,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      salaryTransactionId: json['salaryTransactionId'],
      transactionDate: json['transactionDate'],
      amount: (json['amount'] as num).toDouble(),
      paymentMode: json['paymentMode'],
      paymentType: json['paymentType'],
      remarks: json['remarks'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'salaryTransactionId': salaryTransactionId,
      'transactionDate': transactionDate,
      'amount': amount,
      'paymentMode': paymentMode,
      'paymentType': paymentType,
      'remarks': remarks,
    };
  }
}
