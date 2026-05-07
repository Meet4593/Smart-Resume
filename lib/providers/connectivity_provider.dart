import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/connectivity_service.dart';

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final connectivityProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.onConnectivityChanged;
});

final isOnlineProvider = Provider<bool>((ref) {
  final asyncValue = ref.watch(connectivityProvider);
  return asyncValue.maybeWhen(
    data: (isOnline) => isOnline,
    orElse: () => ConnectivityService().isOnline,
  );
});
