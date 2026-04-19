// payroll/travel_agent/travel_agent_request_model.dart
class TravelAgentRequest {
  final TravelAgentFilter? filter;
  final PaginationRequest pagination;

  TravelAgentRequest({this.filter, required this.pagination});

  Map<String, dynamic> toJson() => {
    if (filter != null) 'filter': filter!.toJson(),
    'pagination': pagination.toJson(),
  };
}

class TravelAgentFilter {
  final bool? status;
  final String? agentType;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  TravelAgentFilter({
    this.status,
    this.agentType,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() => {
    if (status != null) 'status': status,
    if (agentType != null) 'agentType': agentType,
    if (searchTerm != null) 'searchTerm': searchTerm,
    if (fromDate != null) 'fromDate': fromDate,
    if (toDate != null) 'toDate': toDate,
    if (orderBy != null) 'orderBy': orderBy,
    if (order != null) 'order': order,
    if (getAll != null) 'getAll': getAll,
  };
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({required this.page, required this.limit});

  Map<String, dynamic> toJson() => {'page': page, 'limit': limit};
}
