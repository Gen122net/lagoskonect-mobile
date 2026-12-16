import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/support_service.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/app_text_field.dart';

/// Mirrors the web app's CATEGORIES list in pages/web/app/Support.js exactly,
/// so a case opened from mobile files under the same categories an admin
/// sees in the queue.
const _categories = [
  'Payouts and referrals',
  'NIN verification',
  'The weekly challenge',
  'My account',
  'Something else',
];

class AskQuestionPage extends StatefulWidget {
  final String? initialCategory;
  const AskQuestionPage({super.key, this.initialCategory});

  @override
  State<AskQuestionPage> createState() => _AskQuestionPageState();
}

class _AskQuestionPageState extends State<AskQuestionPage> {
  late String _category = widget.initialCategory ?? _categories.first;
  final _subject = TextEditingController();
  final _message = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final subject = _subject.text.trim();
    final message = _message.text.trim();

    if (subject.length < 2) {
      setState(() => _error = 'Please give it a subject.');
      return;
    }
    if (message.length < 5) {
      setState(() => _error = 'Please tell us a little more.');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    final response = await context.read<SupportService>().createTicket(
          subject: subject,
          message: message,
          category: _category,
        );

    if (!mounted) return;
    setState(() => _sending = false);

    if (response.isSuccess) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.data ?? 'Sent.'),
        backgroundColor: AppColors.success,
      ));
    } else {
      setState(() => _error = response.error?.message ?? 'That did not send.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthService>().currentUser?.email;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Ask a question', style: AppTextStyles.headlineSmall),
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        children: [
          Text('What is it about?', style: AppTextStyles.labelMedium),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _category,
                isExpanded: true,
                items: [
                  for (final c in _categories) DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
            ),
          ),
          const SizedBox(height: 18),
          AppTextField(
            label: 'Subject',
            hint: 'A few words, so we know what it is',
            controller: _subject,
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 18),
          AppTextField(
            label: 'Tell us what happened',
            hint: 'Dates, amounts and what you expected all help us answer faster.',
            controller: _message,
            maxLines: 6,
            onChanged: (_) => setState(() => _error = null),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: AppTextStyles.caption.copyWith(color: AppColors.error)),
          ],
          const SizedBox(height: 22),
          AppButton(text: 'Send', isLoading: _sending, onPressed: _send),
          const SizedBox(height: 10),
          Text(
            'We reply here, and to ${email?.isNotEmpty == true ? email : 'your email'}.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
