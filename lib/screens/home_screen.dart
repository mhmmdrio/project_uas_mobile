import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart'; 
import '../providers/auth_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _alamatController = TextEditingController();
  final _jumlahController = TextEditingController();

  String? _jenisCat;
  String _warnaCat = 'Biru'; 
  bool _isSaving = false;
  int? _totalHarga;

  final Map<String, int> _daftarHarga = {
    'CATYLAC': 100000,
    'Vinilex': 85000,
    'Dulux': 150000,
  };

  Future<void> _hitungDanSimpan() async {
    if (!_formKey.currentState!.validate() || _jenisCat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon lengkapi semua data form!'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final jumlah = int.tryParse(_jumlahController.text) ?? 0;
    final hargaSatuan = _daftarHarga[_jenisCat] ?? 0;
    final total = hargaSatuan * jumlah;

    try {
      // PERBAIKAN: Baca apiService, lalu gunakan client-nya
      final apiService = ref.read(apiProvider);
      
      final Response<dynamic> response = await apiService.client.post('/transaksi', data: {
        'nama_customer': _namaController.text,
        'alamat': _alamatController.text,
        'jenis_cat': _jenisCat,
        'warna_cat': _warnaCat,
        'jumlah_beli': jumlah,
      });

      if (response.statusCode == 201) {
        setState(() {
          _totalHarga = total;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transaksi Berhasil Disimpan!'), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan ke server: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('GUNA BANGUN JAYA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('Panel Transaksi Kasir', style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.indigo.shade100),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_circle, color: Colors.indigo),
                  const SizedBox(width: 10),
                  Text(
                    'Operator: ${authState.userName ?? "Kasir"}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.indigo),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Form(
              key: _formKey,
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Form Entri Transaksi Cat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const Divider(height: 24),
                      
                      TextFormField(
                        controller: _namaController,
                        decoration: const InputDecoration(labelText: 'Nama Customer', border: OutlineInputBorder()),
                        validator: (v) => v!.isEmpty ? 'Nama tidak boleh kosong' : null,
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _alamatController,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Alamat', border: OutlineInputBorder()),
                        validator: (v) => v!.isEmpty ? 'Alamat tidak boleh kosong' : null,
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        value: _jenisCat,
                        decoration: const InputDecoration(labelText: 'Jenis Cat', border: OutlineInputBorder()),
                        items: _daftarHarga.keys.map((String key) {
                          return DropdownMenuItem<String>(
                            value: key,
                            child: Text('$key (Rp ${_daftarHarga[key]})'),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _jenisCat = val),
                        validator: (v) => v == null ? 'Pilih jenis cat dulu' : null,
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _jumlahController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Jumlah Beli (Tabung)', border: OutlineInputBorder()),
                        validator: (v) => v!.isEmpty ? 'Tentukan jumlah beli' : null,
                      ),
                      const SizedBox(height: 16),

                      const Text('Warna Cat:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Row(
                        children: ['Merah', 'Biru', 'Kuning'].map((warna) {
                          return Row(
                            children: [
                              Radio<String>(
                                value: warna,
                                groupValue: _warnaCat,
                                onChanged: (val) => setState(() => _warnaCat = val!),
                              ),
                              Text(warna),
                              const SizedBox(width: 8),
                            ],
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: _isSaving ? null : _hitungDanSimpan,
                          icon: _isSaving 
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.calculate),
                          label: Text(_isSaving ? 'MEMPROSES...' : 'HITUNG & SIMPAN', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (_totalHarga != null) ...[
              const SizedBox(height: 20),
              Card(
                color: Colors.green.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.green.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green.shade700),
                          const SizedBox(width: 8),
                          Text('RINCIAN PEMBAYARAN', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade900)),
                        ],
                      ),
                      const Divider(color: Colors.green, thickness: 0.5),
                      // Hapus const pada Text jika ada, biarkan variabel membaca data
                      Text('Pelanggan: ${_namaController.text}', style: const TextStyle(fontSize: 13)),
                      
                      // PERBAIKAN 1: Tambahkan ?? '-' agar aman dari Null Safety
                      Text('Item: ${_jenisCat ?? "-"} ($_warnaCat)', style: const TextStyle(fontSize: 13)),
                      
                      Text('Kuantitas: ${_jumlahController.text} Tabung', style: const TextStyle(fontSize: 13)),
                      
                      const SizedBox(height: 10),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [ // <-- Buka list children
                          const Text('TOTAL BAYAR:', style: TextStyle(fontWeight: FontWeight.bold)),
                          
                          // PERBAIKAN 2: Tambahkan ?? 0 pada total harga
                          Text('Rp ${_totalHarga ?? 0}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.indigo)),
                        ], 
                      ) // <-- BARU TUTUP ROW
                    ],
                  ),
                ),
              )
            ]
          ],
        ),
      ),
    );
  }
}