import 'package:flutter/material.dart';
import '../services/database_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String fontSize = 'large';
  String theme = 'light';
  bool enableNotifications = true;
  double textSizeValue = 1.0;
  final dbService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        backgroundColor: const Color(0xFF1F3A5F),
        elevation: 0,
      ),
      body: ListView(
        children: [
          // Display Settings
          _buildSectionHeader('إعدادات العرض'),
          _buildSettingsTile(
            title: 'حجم النص',
            subtitle: 'اضبط حجم النص القرآني',
            child: Slider(
              value: textSizeValue,
              min: 0.8,
              max: 1.5,
              divisions: 7,
              label: textSizeValue.toStringAsFixed(1),
              onChanged: (value) {
                setState(() {
                  textSizeValue = value;
                });
              },
            ),
          ),
          const Divider(),
          // Theme Settings
          _buildSectionHeader('المظهر'),
          _buildRadioTile(
            title: 'المظهر الفاتح',
            subtitle: 'الوضع الفاتح الافتراضي',
            value: 'light',
            groupValue: theme,
            onChanged: (value) {
              setState(() {
                theme = value!;
              });
            },
          ),
          _buildRadioTile(
            title: 'المظهر الداكن',
            subtitle: 'الوضع الداكن للقراءة الليلية',
            value: 'dark',
            groupValue: theme,
            onChanged: (value) {
              setState(() {
                theme = value!;
              });
            },
          ),
          const Divider(),
          // Notifications
          _buildSectionHeader('التنبيهات'),
          _buildSwitchTile(
            title: 'تذكيرات يومية',
            subtitle: 'احصل على تذكيرات يومية للحفظ',
            value: enableNotifications,
            onChanged: (value) {
              setState(() {
                enableNotifications = value;
              });
            },
          ),
          const Divider(),
          // About
          _buildSectionHeader('حول التطبيق'),
          const ListTile(title: Text('إصدار التطبيق'), subtitle: Text('1.0.0')),
          const ListTile(title: Text('رقم الإصدار'), subtitle: Text('1')),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              onPressed: () {
                _showResetDialog(context);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة تعيين التقدم'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        textDirection: TextDirection.rtl,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1F3A5F),
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                title,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return SwitchListTile(
      title: Text(title, textDirection: TextDirection.rtl),
      subtitle: Text(subtitle, textDirection: TextDirection.rtl),
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF1F3A5F),
    );
  }

  Widget _buildRadioTile({
    required String title,
    required String subtitle,
    required String value,
    required String groupValue,
    required Function(String?) onChanged,
  }) {
    return RadioListTile(
      title: Text(title, textDirection: TextDirection.rtl),
      subtitle: Text(subtitle, textDirection: TextDirection.rtl),
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      activeColor: const Color(0xFF1F3A5F),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'إعادة تعيين التقدم؟',
          textDirection: TextDirection.rtl,
        ),
        content: const Text(
          'هل أنت متأكد من رغبتك في إعادة تعيين كل تقدمك في الحفظ؟ لا يمكن التراجع عن هذا الإجراء.',
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              await dbService.deleteAll();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم إعادة تعيين التقدم بنجاح')),
              );
            },
            child: const Text(
              'إعادة تعيين',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
