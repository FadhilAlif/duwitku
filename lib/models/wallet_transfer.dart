class WalletTransfer {
  final String id;
  final String userId;
  final String fromWalletId;
  final String toWalletId;
  final double amount;
  final String? note;
  final DateTime createdAt;

  const WalletTransfer({
    required this.id,
    required this.userId,
    required this.fromWalletId,
    required this.toWalletId,
    required this.amount,
    this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'from_wallet_id': fromWalletId,
      'to_wallet_id': toWalletId,
      'amount': amount,
      'note': note,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }

  factory WalletTransfer.fromJson(Map<String, dynamic> json) {
    return WalletTransfer(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      fromWalletId: json['from_wallet_id'] as String,
      toWalletId: json['to_wallet_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }

  WalletTransfer copyWith({
    String? id,
    String? userId,
    String? fromWalletId,
    String? toWalletId,
    double? amount,
    Object? note = _unset,
    DateTime? createdAt,
  }) {
    return WalletTransfer(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fromWalletId: fromWalletId ?? this.fromWalletId,
      toWalletId: toWalletId ?? this.toWalletId,
      amount: amount ?? this.amount,
      note: note == _unset ? this.note : note as String?,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static const Object _unset = Object();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WalletTransfer &&
        other.id == id &&
        other.userId == userId &&
        other.fromWalletId == fromWalletId &&
        other.toWalletId == toWalletId &&
        other.amount == amount &&
        other.note == note &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      userId,
      fromWalletId,
      toWalletId,
      amount,
      note,
      createdAt,
    );
  }
}
