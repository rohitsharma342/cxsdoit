import 'package:flutter/material.dart';
import '../models/deal.dart';
import '../services/data_service.dart';

class DealsProvider extends ChangeNotifier {
  List<Deal> _deals = [];
  List<Deal> _filteredDeals = [];
  bool _isLoading = false;
  String _stageFilter = 'All';
  String _priorityFilter = 'All';

  List<Deal> get deals => _filteredDeals.isEmpty && _stageFilter == 'All' && _priorityFilter == 'All'
      ? _deals
      : _filteredDeals;
  bool get isLoading => _isLoading;
  String get stageFilter => _stageFilter;
  String get priorityFilter => _priorityFilter;

  int get totalDeals => _deals.length;
  double get totalValue => _deals.fold(0, (sum, deal) => sum + deal.value);
  double get closedWonValue =>
      _deals.where((d) => d.stage == 'Closed Won').fold(0, (sum, deal) => sum + deal.value);
  int get activeDeals => _deals.where((d) => d.stage != 'Closed Won' && d.stage != 'Closed Lost').length;

  List<Deal> getDealsByStage(String stage) => _deals.where((d) => d.stage == stage).toList();

  Future<void> loadDeals() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _deals = DataService.mockDeals;
    _filteredDeals = _deals;
    _isLoading = false;
    notifyListeners();
  }

  void filterByStage(String stage) {
    _stageFilter = stage;
    _applyFilters();
  }

  void filterByPriority(String priority) {
    _priorityFilter = priority;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredDeals = _deals.where((deal) {
      final matchesStage = _stageFilter == 'All' || deal.stage == _stageFilter;
      final matchesPriority = _priorityFilter == 'All' || deal.priority == _priorityFilter;
      return matchesStage && matchesPriority;
    }).toList();
    notifyListeners();
  }

  Future<void> addDeal(Deal deal) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _deals.insert(0, deal);
    _applyFilters();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateDeal(Deal deal) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final index = _deals.indexWhere((d) => d.id == deal.id);
    if (index != -1) {
      _deals[index] = deal;
      _applyFilters();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateDealStage(String dealId, String newStage) async {
    final index = _deals.indexWhere((d) => d.id == dealId);
    if (index != -1) {
      _deals[index] = _deals[index].copyWith(stage: newStage);
      _applyFilters();
      notifyListeners();
    }
  }

  Future<void> deleteDeal(String id) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _deals.removeWhere((d) => d.id == id);
    _applyFilters();
    _isLoading = false;
    notifyListeners();
  }

  void clearFilters() {
    _stageFilter = 'All';
    _priorityFilter = 'All';
    _filteredDeals = _deals;
    notifyListeners();
  }
}
