import 'package:connectivity_plus/connectivity_plus.dart';

enum NetworkType { none, mobile, wifi }

abstract interface class NetworkStatus {
  Future<NetworkType> current();
  Stream<NetworkType> get changes;
}

class ConnectivityNetworkStatus implements NetworkStatus {
  ConnectivityNetworkStatus([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  static NetworkType _map(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet)) {
      return NetworkType.wifi;
    }
    if (results.contains(ConnectivityResult.mobile)) return NetworkType.mobile;
    return NetworkType.none;
  }

  @override
  Future<NetworkType> current() async =>
      _map(await _connectivity.checkConnectivity());

  @override
  Stream<NetworkType> get changes =>
      _connectivity.onConnectivityChanged.map(_map);
}
