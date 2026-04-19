import 'package:hms_backoffice/models/purchase/purchase_byid_model.dart'
as byid;
import 'package:hms_backoffice/models/purchase/purchase_list_response.dart'
as details;

details.PurchaseItem mapPurchaseByIdToDetails(byid.PurchaseItem p) {
  return details.PurchaseItem(
    purchaseId: p.purchaseId,
    purchaseNumber: p.purchaseNumber,
    purchaseDate: p.purchaseDate,
    vendorId: p.vendorId,
    vendorName: p.vendorName,
    subTotal: p.subTotal,
    totalCost: p.totalCost,
    paidAmount: p.paidAmount,
    balanceAmount: p.balanceAmount,
    discountPercentage: p.discountPercentage,
    paymentStatusId: p.paymentStatusId,
    paymentStatus: p.paymentStatus,
    notes: p.notes,
    dueDate: p.dueDate,
    createdDate: p.createdDate,
    details: p.details
        .map(
          (d) => details.PurchaseDetail(
        purchaseDetailId: d.purchaseDetailId,
        itemId: d.itemId,
        itemName: d.itemName,
        itemImage: d.itemImage,
        quantity: d.quantity,
        unitCost: d.unitCost,
        totalCost: d.totalCost,
        discount: d.discount,
        isDiscountPercentage: d.isDiscountPercentage,
        taxId: d.taxId,
        taxName: d.taxName,
        taxPercentage: d.taxPercentage,
        taxAmount: d.taxAmount,
        measurementId: d.measurementId,
        measurementName: d.measurementName,
        description: d.description,
      ),
    )
        .toList(),
    documents: p.documents
        .map(
          (d) => details.PurchaseDocument(
        docId: d.docId,
        document: d.document,
      ),
    )
        .toList(),
    payments: p.payments
        .map(
          (pay) => details.PurchasePayments(
        paymentId: pay.paymentId,
        referenceId: pay.referenceId,
        referenceType: pay.referenceType,
        paidAmount: pay.paidAmount,
        paymentType: pay.paymentType,
        paymentDate: pay.paymentDate,
      ),
    )
        .toList(),
  );
}
