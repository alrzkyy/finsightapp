import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finsight/core/repositories/analytics_repository.dart';
import 'package:finsight/core/services/connectivity_service.dart';

class AnalyticsState {
  final AnalyticsData? data;
  final bool isLoading;

  AnalyticsState({this.data, this.isLoading = false});
}

class AnalyticsController extends StateNotifier<AnalyticsState> {
  final AnalyticsRepository _repository;

  AnalyticsController(this._repository) : super(AnalyticsState()) {
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    state = AnalyticsState(isLoading: true, data: state.data);
    try {
      final data = await _repository.getAnalyticsData();
      state = AnalyticsState(data: data, isLoading: false);
    } catch (e) {
      state = AnalyticsState(isLoading: false, data: state.data);
    }
  }
}

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  final connectivity = ref.watch(connectivityServiceProvider);
  return AnalyticsRepository(connectivity);
});

final analyticsProvider =
    StateNotifierProvider<AnalyticsController, AnalyticsState>((ref) {
      final repository = ref.watch(analyticsRepositoryProvider);
      return AnalyticsController(repository);
    });
