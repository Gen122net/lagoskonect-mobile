import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/support_ticket.dart';
import 'package:lagoskonnect/services/support_service.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/pages/app/support/ask_question_page.dart';
import 'package:lagoskonnect/pages/app/support/ticket_detail_page.dart';

class SupportHomePage extends StatefulWidget {
  const SupportHomePage({super.key});

  @override
  State<SupportHomePage> createState() => _SupportHomePageState();
}

class _SupportHomePageState extends State<SupportHomePage> {
  List<SupportTicket> _tickets = [];
  bool _loading = true;
  String? _error;
  int? _expandedFaq;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final response = await context.read<SupportService>().fetchMyTickets();
    if (!mounted) return;
    if (response.isSuccess && response.data != null) {
      setState(() {
        _tickets = response.data!;
        _error = null;
      });
    } else {
      setState(() => _error = response.error?.message ?? 'Could not load your cases.');
    }
    setState(() => _loading = false);
  }

  Future<void> _openAskForm({String? category}) async {
    final sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AskQuestionPage(initialCategory: category)),
    );
    if (sent == true) _load();
  }

  Future<void> _openTicket(int id) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TicketDetailPage(ticketId: id)),
    );
    _load(); // statuses/unread may have changed while the thread was open.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Customer Support', style: AppTextStyles.headlineSmall),
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Ask us anything. We answer here and by email.',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppButton(
              text: 'Ask a question',
              leading: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
              onPressed: () => _openAskForm(),
            ),
            const SizedBox(height: 24),

            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                ),
                child: Column(
                  children: [
                    Text(_error!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ],
                ),
              )
            else if (_tickets.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('You have not asked us anything yet.', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(
                      'Payouts, NIN verification, the weekly challenge, or anything that looks wrong — open a case and we will reply.',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              )
            else
              ..._tickets.map(_ticketTile),

            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('POPULAR SUPPORT TOPICS', style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
              ],
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.4,
              children: [
                _topicTile(Icons.account_balance_wallet_outlined, 'Payouts & Wallet', 'Pending transfers', 'Payouts and referrals'),
                _topicTile(Icons.badge_outlined, 'NIN Verification', 'Identity status', 'NIN verification'),
                _topicTile(Icons.emoji_events_outlined, 'Weekly Challenge', 'Rules & rewards', 'The weekly challenge'),
                _topicTile(Icons.report_gmailerrorred_outlined, 'Report an Issue', 'Disputes & bugs', 'Something else'),
              ],
            ),

            const SizedBox(height: 28),
            Text('FREQUENTLY ASKED QUESTIONS', style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
            const SizedBox(height: 12),
            ...List.generate(_faqs.length, (i) => _faqTile(_faqs[i], i)),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _ticketTile(SupportTicket t) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openTicket(t.id),
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.status == 'pending' ? AppColors.primary15 : AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.subject, style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                      '${t.ref} · ${_fmt(t.lastMessageAt)}'
                      '${t.messageCount != null ? ' · ${t.messageCount} message${t.messageCount == 1 ? '' : 's'}' : ''}',
                      style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
                ),
                child: Text(t.statusLabel, style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topicTile(IconData icon, String title, String subtitle, String category) {
    return Material(
      color: AppColors.bg,
      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
      child: InkWell(
        onTap: () => _openAskForm(category: category),
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(color: AppColors.primary15, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title, style: AppTextStyles.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(subtitle, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _faqTile(_Faq faq, int i) {
    final expanded = _expandedFaq == i;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: ValueKey('${faq.question}-$expanded'),
          initiallyExpanded: expanded,
          onExpansionChanged: (open) => setState(() => _expandedFaq = open ? i : null),
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          title: Text(faq.question, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
          children: [
            Text(faq.answer, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, height: 1.5)),
          ],
        ),
      ),
    );
  }

  String _fmt(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '';
    return DateFormat('d MMM').format(dt);
  }
}

class _Faq {
  final String question;
  final String answer;
  const _Faq(this.question, this.answer);
}

const _faqs = [
  _Faq(
    'How do I verify my account?',
    'Go to Settings → Security, or complete identity verification from the Referral Programme page by uploading a valid ID (NIN, voter\'s card, or passport).',
  ),
  _Faq(
    'I forgot my password. What should I do?',
    'On the Login screen, tap Forgot Password, enter your registered phone number or email, verify the OTP, and create a new password.',
  ),
  _Faq(
    'When do I receive referral rewards?',
    'You earn a reward after the person you invited completes account verification. Withdrawals are available once you reach the minimum withdrawal amount.',
  ),
  _Faq(
    'How do I post an item for sale?',
    'Open Marketplace → Add Listing, fill in product details, photos, price, and location, then publish your listing.',
  ),
  _Faq(
    'The app won\'t load news or reels.',
    'Check your internet connection and pull to refresh. If the issue continues, force-close the app or reinstall. You can also open a case above.',
  ),
];
