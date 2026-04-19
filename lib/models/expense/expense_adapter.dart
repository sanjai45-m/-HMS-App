import 'expense_list_byid_model.dart' as byid;
import 'expense_list_model.dart' as details;

details.Expense mapExpenseByIdToDetails(byid.Expense e) {
  return details.Expense(
    expenseId: e.expenseId,
    accountId: e.accountId,
    expenseCategoryId: e.expenseCategoryId,
    expenseCategoryName: e.expenseCategoryName,
    date: e.date,
    createdDate: e.createdDate,
    dueDate: e.dueDate,
    paymentMethod: e.paymentMethod,
    amount: e.amount,
    totalPaid: e.totalPaid,
    pendingAmount: e.pendingAmount,
    paymentStatus: e.paymentStatus,
    notes: e.notes,
    documents: e.documents
        .map(
          (d) => details.Document(
        docId: d.docId,
        document: d.document,
      ),
    )
        .toList(),
    payments: e.payments
        .map(
          (p) => details.ExpensePayment(
        paymentId: p.paymentId,
        accountId: p.accountId,
        expenseId: p.expenseId,
        paymentType: p.paymentType,
        notes: p.notes,
        paidAmount: p.paidAmount,
      ),
    )
        .toList(),
  );
}
