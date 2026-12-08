import 'package:flutter/material.dart';

class SellerRejectionDialog extends StatefulWidget {
  const SellerRejectionDialog({super.key});

  @override
  State<SellerRejectionDialog> createState() => _SellerRejectionDialogState();
}

class _SellerRejectionDialogState extends State<SellerRejectionDialog> {
  final TextEditingController _reasonController = TextEditingController();

  String? _errorText;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _reasonController.text.trim();

    if (reason.isEmpty) {
      setState(() {
        _errorText = 'Vui lòng nhập lý do từ chối.';
      });
      return;
    }

    Navigator.pop(context, reason);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red),
          SizedBox(width: 10),
          Text('Từ chối hồ sơ'),
        ],
      ),
      content: SizedBox(
        width: 450,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Vui lòng nhập lý do từ chối để người đăng ký '
              'biết và có thể điều chỉnh hồ sơ.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _reasonController,
              autofocus: true,
              maxLines: 4,
              maxLength: 500,
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              decoration: InputDecoration(
                hintText: 'Nhập lý do từ chối...',
                errorText: _errorText,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.close, color: Colors.white),
          label: const Text(
            'Xác nhận từ chối',
            style: TextStyle(color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade600,
          ),
        ),
      ],
    );
  }
}
