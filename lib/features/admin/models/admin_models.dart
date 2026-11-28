class AdminMemberRecord {
  final String id;
  final String name;
  final String plan; // 'Monthly', 'Quarterly', 'Annual'
  final String expiryDate; // e.g. '30 Nov 2026' or ISO/readable
  final String status; // 'Active', 'Expiring soon', 'Expired'
  final String assignedTrainer;
  final String phone;
  final String gymBranch;
  final int daysSinceLastVisit;
  final String lastVisitDate;
  final bool churnReviewed;

  const AdminMemberRecord({
    required this.id,
    required this.name,
    required this.plan,
    required this.expiryDate,
    required this.status,
    required this.assignedTrainer,
    this.phone = '+91 98765 43210',
    this.gymBranch = 'Unit45 Fitness Academy',
    this.daysSinceLastVisit = 2,
    this.lastVisitDate = '26 Nov 2026',
    this.churnReviewed = false,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AdminMemberRecord copyWith({
    String? plan,
    String? expiryDate,
    String? status,
    String? assignedTrainer,
    String? gymBranch,
    int? daysSinceLastVisit,
    String? lastVisitDate,
    bool? churnReviewed,
  }) {
    return AdminMemberRecord(
      id: id,
      name: name,
      plan: plan ?? this.plan,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
      assignedTrainer: assignedTrainer ?? this.assignedTrainer,
      phone: phone,
      gymBranch: gymBranch ?? this.gymBranch,
      daysSinceLastVisit: daysSinceLastVisit ?? this.daysSinceLastVisit,
      lastVisitDate: lastVisitDate ?? this.lastVisitDate,
      churnReviewed: churnReviewed ?? this.churnReviewed,
    );
  }

  factory AdminMemberRecord.fromJson(Map<String, dynamic> json) {
    return AdminMemberRecord(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      plan: json['plan']?.toString() ?? 'Monthly',
      expiryDate: json['expiryDate']?.toString() ?? '30 Dec 2026',
      status: json['status']?.toString() ?? 'Active',
      assignedTrainer: json['assignedTrainer']?.toString() ?? 'Georgia Miller',
      phone: json['phone']?.toString() ?? '+91 98765 43210',
      gymBranch: json['gymBranch']?.toString() ?? 'Unit45 Fitness Academy',
      daysSinceLastVisit: (json['daysSinceLastVisit'] as num?)?.toInt() ?? 2,
      lastVisitDate: json['lastVisitDate']?.toString() ?? '26 Nov 2026',
      churnReviewed: json['churnReviewed'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'plan': plan,
        'expiryDate': expiryDate,
        'status': status,
        'assignedTrainer': assignedTrainer,
        'phone': phone,
        'gymBranch': gymBranch,
        'daysSinceLastVisit': daysSinceLastVisit,
        'lastVisitDate': lastVisitDate,
        'churnReviewed': churnReviewed,
      };
}

class AdminStaffMember {
  final String id;
  final String name;
  final String role; // 'Trainer', 'Front desk', 'Manager'
  final int sessionsDelivered;
  final int assignedMembers;
  final bool isPresentToday;
  final List<String> permissions;
  final String gymBranch;

  const AdminStaffMember({
    required this.id,
    required this.name,
    required this.role,
    required this.sessionsDelivered,
    required this.assignedMembers,
    this.isPresentToday = true,
    this.permissions = const ['Member directory', 'Schedule'],
    this.gymBranch = 'Unit 45 • Vyttila, Kochi',
  });

  AdminStaffMember copyWith({
    String? name,
    String? role,
    int? sessionsDelivered,
    int? assignedMembers,
    bool? isPresentToday,
    List<String>? permissions,
    String? gymBranch,
  }) {
    return AdminStaffMember(
      id: id,
      name: name ?? this.name,
      role: role ?? this.role,
      sessionsDelivered: sessionsDelivered ?? this.sessionsDelivered,
      assignedMembers: assignedMembers ?? this.assignedMembers,
      isPresentToday: isPresentToday ?? this.isPresentToday,
      permissions: permissions ?? this.permissions,
      gymBranch: gymBranch ?? this.gymBranch,
    );
  }

  factory AdminStaffMember.fromJson(Map<String, dynamic> json) {
    return AdminStaffMember(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      role: json['role']?.toString() ?? 'Trainer',
      sessionsDelivered: (json['sessionsDelivered'] as num?)?.toInt() ?? 0,
      assignedMembers: (json['assignedMembers'] as num?)?.toInt() ?? 0,
      isPresentToday: json['isPresentToday'] != false,
      permissions: (json['permissions'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['Member directory', 'Schedule'],
      gymBranch: json['gymBranch']?.toString() ?? 'Unit 45 • Vyttila, Kochi',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'sessionsDelivered': sessionsDelivered,
        'assignedMembers': assignedMembers,
        'isPresentToday': isPresentToday,
        'permissions': permissions,
        'gymBranch': gymBranch,
      };
}

class AdminTransaction {
  final String id;
  final String invoiceNumber;
  final String memberName;
  final String source; // 'Membership', 'PT', 'Classes', 'Store'
  final String description;
  final String date;
  final String status; // 'Received', 'Pending', 'Refunded'
  final int amount;
  final bool isToday;
  final String? timestamp;

  const AdminTransaction({
    required this.id,
    required this.invoiceNumber,
    required this.memberName,
    required this.source,
    required this.description,
    required this.date,
    required this.status,
    required this.amount,
    this.isToday = false,
    this.timestamp,
  });

  String get displayTimestamp => (timestamp != null && timestamp!.isNotEmpty) ? timestamp! : date;

  AdminTransaction copyWith({
    String? status,
    String? timestamp,
  }) {
    return AdminTransaction(
      id: id,
      invoiceNumber: invoiceNumber,
      memberName: memberName,
      source: source,
      description: description,
      date: date,
      status: status ?? this.status,
      amount: amount,
      isToday: isToday,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  factory AdminTransaction.fromJson(Map<String, dynamic> json) {
    return AdminTransaction(
      id: json['id']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber']?.toString() ?? 'U45-00001',
      memberName: json['memberName']?.toString() ?? '',
      source: json['source']?.toString() ?? 'Membership',
      description: json['description']?.toString() ?? 'Membership payment',
      date: json['date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Received',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      isToday: json['isToday'] == true,
      timestamp: json['timestamp']?.toString() ?? json['date']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'invoiceNumber': invoiceNumber,
        'memberName': memberName,
        'source': source,
        'description': description,
        'date': date,
        'status': status,
        'amount': amount,
        'isToday': isToday,
        'timestamp': timestamp ?? date,
      };
}

class AdminWorkItem {
  final String id;
  final String title;
  final String type; // 'Maintenance', 'Member feedback', 'Facility issue'
  final String location; // 'Strength floor', 'Cardio zone', 'Studio'
  final String dueDate;
  final bool isCompleted;

  const AdminWorkItem({
    required this.id,
    required this.title,
    required this.type,
    required this.location,
    required this.dueDate,
    this.isCompleted = false,
  });

  AdminWorkItem copyWith({bool? isCompleted}) {
    return AdminWorkItem(
      id: id,
      title: title,
      type: type,
      location: location,
      dueDate: dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  factory AdminWorkItem.fromJson(Map<String, dynamic> json) {
    return AdminWorkItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      type: json['type']?.toString() ?? 'Maintenance',
      location: json['location']?.toString() ?? 'Strength floor',
      dueDate: json['dueDate']?.toString() ?? '',
      isCompleted: json['isCompleted'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type,
        'location': location,
        'dueDate': dueDate,
        'isCompleted': isCompleted,
      };
}

class AdminInventoryProduct {
  final String id;
  final String name;
  final int stock;
  final int lowStockThreshold;
  final int unitPrice;
  final String supplierName;

  const AdminInventoryProduct({
    required this.id,
    required this.name,
    required this.stock,
    this.lowStockThreshold = 5,
    required this.unitPrice,
    required this.supplierName,
  });

  bool get isLowStock => stock <= lowStockThreshold;

  AdminInventoryProduct copyWith({int? stock}) {
    return AdminInventoryProduct(
      id: id,
      name: name,
      stock: stock ?? this.stock,
      lowStockThreshold: lowStockThreshold,
      unitPrice: unitPrice,
      supplierName: supplierName,
    );
  }

  factory AdminInventoryProduct.fromJson(Map<String, dynamic> json) {
    return AdminInventoryProduct(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      lowStockThreshold: (json['lowStockThreshold'] as num?)?.toInt() ?? 5,
      unitPrice: (json['unitPrice'] as num?)?.toInt() ?? 0,
      supplierName: json['supplierName']?.toString() ?? 'Kochi Fitness Supply',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'stock': stock,
        'lowStockThreshold': lowStockThreshold,
        'unitPrice': unitPrice,
        'supplierName': supplierName,
      };
}

class AdminSupplier {
  final String id;
  final String name;
  final String contact;
  final String category;

  const AdminSupplier({
    required this.id,
    required this.name,
    this.contact = '+91 98450 99887',
    this.category = 'Gear & Supplements',
  });

  factory AdminSupplier.fromJson(Map<String, dynamic> json) {
    return AdminSupplier(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      contact: json['contact']?.toString() ?? '+91 98450 99887',
      category: json['category']?.toString() ?? 'Gear & Supplements',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'contact': contact,
        'category': category,
      };
}

class AdminCampaignDraft {
  final String id;
  final String title;
  final String channel; // 'Push notification', 'Email', 'SMS', 'Social media'
  final String audience;
  final String offerCode;
  final String message;
  final bool isSent;
  final String createdAt;

  const AdminCampaignDraft({
    required this.id,
    required this.title,
    required this.channel,
    required this.audience,
    required this.offerCode,
    required this.message,
    this.isSent = false,
    required this.createdAt,
  });

  AdminCampaignDraft copyWith({bool? isSent}) {
    return AdminCampaignDraft(
      id: id,
      title: title,
      channel: channel,
      audience: audience,
      offerCode: offerCode,
      message: message,
      isSent: isSent ?? this.isSent,
      createdAt: createdAt,
    );
  }

  factory AdminCampaignDraft.fromJson(Map<String, dynamic> json) {
    return AdminCampaignDraft(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      channel: json['channel']?.toString() ?? 'Push notification',
      audience: json['audience']?.toString() ?? 'All members',
      offerCode: json['offerCode']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      isSent: json['isSent'] == true,
      createdAt: json['createdAt']?.toString() ?? 'Today',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'channel': channel,
        'audience': audience,
        'offerCode': offerCode,
        'message': message,
        'isSent': isSent,
        'createdAt': createdAt,
      };
}

class AdminPromoOffer {
  final String id;
  final String code;
  final int discountPercent;
  final String validThrough;

  const AdminPromoOffer({
    required this.id,
    required this.code,
    required this.discountPercent,
    required this.validThrough,
  });

  factory AdminPromoOffer.fromJson(Map<String, dynamic> json) {
    return AdminPromoOffer(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      discountPercent: (json['discountPercent'] as num?)?.toInt() ?? 10,
      validThrough: json['validThrough']?.toString() ?? '31 Dec 2026',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'discountPercent': discountPercent,
        'validThrough': validThrough,
      };
}

class AdminCheckInRecord {
  final String id;
  final String memberName;
  final String zone; // 'Strength floor', 'Cardio zone', 'Studio'
  final String time; // 'HH:mm'

  const AdminCheckInRecord({
    required this.id,
    required this.memberName,
    required this.zone,
    required this.time,
  });

  factory AdminCheckInRecord.fromJson(Map<String, dynamic> json) {
    return AdminCheckInRecord(
      id: json['id']?.toString() ?? '',
      memberName: json['memberName']?.toString() ?? '',
      zone: json['zone']?.toString() ?? 'Strength floor',
      time: json['time']?.toString() ?? '08:00',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'memberName': memberName,
        'zone': zone,
        'time': time,
      };
}
