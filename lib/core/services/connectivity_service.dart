import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final _controller = StreamController<bool>.broadcast();
  Stream<bool> get internetStatusStream => _controller.stream;

  ConnectivityService() {
    _initListener();
  }

  void _initListener() {
    _connectivity.onConnectivityChanged.listen((result) {
      _checkInternet(result);
    });
    // Check initial state
    _checkInternet(null);
  }

  Future<void> _checkInternet([List<ConnectivityResult>? result]) async {
    final status = result ?? await _connectivity.checkConnectivity();
    // On Web and Mobile, we treat "Not None" as "Online" for simplicity/safety
    // This avoids dart:io calls that crash Web.
    // While connectivity_plus only checks network interface,
    // it is the safest "Cross Platform" check without external pings.
    final isOnline = !status.contains(ConnectivityResult.none);
    _controller.add(isOnline);
  }

  Future<bool> get isOnline async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }
}

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final isOnlineProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.internetStatusStream;
});
