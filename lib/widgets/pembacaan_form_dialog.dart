import 'package:flutter/material.dart';

import '../models/pembacaan_sensor.dart';

class PembacaanFormResult {
  const PembacaanFormResult({
    required this.jenisSensor,
    required this.nilai,
    required this.lokasiPos,
  });

  final JenisSensor jenisSensor;
  final double nilai;
  final String lokasiPos;
}

class PembacaanFormDialog extends StatefulWidget {
  const PembacaanFormDialog({super.key, this.initial});

  final PembacaanSensor? initial;

  @override
  State<PembacaanFormDialog> createState() => _PembacaanFormDialogState();
}

class _PembacaanFormDialogState extends State<PembacaanFormDialog> {
  late JenisSensor _jenisSensor;
  late final TextEditingController _nilaiController;
  late final TextEditingController _lokasiController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _jenisSensor = widget.initial?.jenisSensor ?? JenisSensor.ketinggianAir;
    _nilaiController = TextEditingController(
      text: widget.initial?.nilai.toString() ?? '',
    );
    _lokasiController = TextEditingController(
      text: widget.initial?.lokasiPos ?? '',
    );
  }

  @override
  void dispose() {
    _nilaiController.dispose();
    _lokasiController.dispose();
    super.dispose();
  }

  void _submit() {
    final value = double.tryParse(_nilaiController.text.replaceAll(',', '.'));
    if (value == null || !value.isFinite || value < 0) {
      setState(() => _error = 'Masukkan nilai sensor yang valid (minimal 0).');
      return;
    }
    if (_lokasiController.text.trim().isEmpty) {
      setState(() => _error = 'Nama lokasi pos wajib diisi.');
      return;
    }
    Navigator.of(context).pop(
      PembacaanFormResult(
        jenisSensor: _jenisSensor,
        nilai: value,
        lokasiPos: _lokasiController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initial != null;
    return AlertDialog(
      title: Text(isEditing ? 'Koreksi pembacaan' : 'Tambah pembacaan'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<JenisSensor>(
              initialValue: _jenisSensor,
              decoration: const InputDecoration(labelText: 'Jenis sensor'),
              items: [
                for (final jenis in JenisSensor.values)
                  DropdownMenuItem(value: jenis, child: Text(jenis.label)),
              ],
              onChanged: isEditing
                  ? null
                  : (value) => setState(() => _jenisSensor = value!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nilaiController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Nilai (${_jenisSensor.unit})',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _lokasiController,
              enabled: !isEditing,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Lokasi pos'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Simpan koreksi' : 'Simpan'),
        ),
      ],
    );
  }
}
