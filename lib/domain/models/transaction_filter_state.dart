import 'package:flutter/material.dart';
import 'package:duwitku/domain/models/transaction.dart';

const Object _unset = Object();

class TransactionFilterState {
  final DateTimeRange dateRange;
  final List<int> selectedCategoryIds;
  final RangeValues? amountRange;
  final List<TransactionType> selectedTypes;
  final String searchQuery;

  const TransactionFilterState({
    required this.dateRange,
    this.selectedCategoryIds = const [],
    this.amountRange,
    this.selectedTypes = const [],
    this.searchQuery = '',
  });

  /// Berikan `amountRange: null` secara eksplisit untuk mereset rentang nominal.
  TransactionFilterState copyWith({
    DateTimeRange? dateRange,
    List<int>? selectedCategoryIds,
    Object? amountRange = _unset,
    List<TransactionType>? selectedTypes,
    String? searchQuery,
  }) {
    return TransactionFilterState(
      dateRange: dateRange ?? this.dateRange,
      selectedCategoryIds: selectedCategoryIds ?? this.selectedCategoryIds,
      amountRange: identical(amountRange, _unset)
          ? this.amountRange
          : amountRange as RangeValues?,
      selectedTypes: selectedTypes ?? this.selectedTypes,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
