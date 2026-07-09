import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'auth_provider.dart';

// Model data untuk Dashboard Owner
class DashboardData {
  final int totalTransaksi;
  final double totalPendapatan;
  final List<dynamic> riwayat;

  DashboardData({
    required this.totalTransaksi,
    required this.totalPendapatan,
    required this.riwayat,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      totalTransaksi: json['total_transaksi'] ?? 0,
      totalPendapatan: double.tryParse(json['total_pendapatan'].toString()) ?? 0.0,
      riwayat: json['riwayat'] ?? [],
    );
  }
}

// FutureProvider untuk menarik data dari Laravel secara asynchronous
final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  final apiService = ref.read(apiProvider);
  
  try {
    final response = await apiService.client.get('/owner/dashboard');
    if (response.statusCode == 200) {
      return DashboardData.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Gagal memuat data dashboard');
  } catch (e) {
    throw Exception('Error Koneksi: $e');
  }
});