import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/referral.dart';
import 'package:lagoskonnect/services/api_client.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/referral_service.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/image_source_sheet.dart';

const _idTypes = ['NIN', "Voter's Card", "Driver's Licence", 'International Passport'];

class ReferralPage extends StatefulWidget {
  const ReferralPage({super.key});

  @override
  State<ReferralPage> createState() => _ReferralPageState();
}

class _ReferralPageState extends State<ReferralPage> {
  ReferralSummary? _summary;
  PayoutSummary? _payout;
  List<WithdrawalRequest> _withdrawals = [];
  bool _loading = true;
  String? _error;

  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  bool _editingAccount = false;
  bool _savingAccount = false;
  bool _requestingWithdrawal = false;
  bool _uploadingDoc = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountNameController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final service = context.read<ReferralService>();

    final results = await Future.wait([
      service.fetchSummary(),
      service.fetchPayoutSummary(),
      service.fetchWithdrawalHistory(),
    ]);
    if (!mounted) return;

    final summaryRes = results[0] as ApiResponse<ReferralSummary>;
    final payoutRes = results[1] as ApiResponse<PayoutSummary>;
    final withdrawalsRes = results[2] as ApiResponse<List<WithdrawalRequest>>;

    if (!summaryRes.isSuccess) {
      setState(() {
        _error = summaryRes.error?.message ?? 'Failed to load referral data';
        _loading = false;
      });
      return;
    }

    setState(() {
      _summary = summaryRes.data;
      if (payoutRes.isSuccess) _payout = payoutRes.data;
      if (withdrawalsRes.isSuccess) _withdrawals = withdrawalsRes.data ?? [];
      _error = null;
      _loading = false;
    });
  }

  void _copy(String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$label copied')));
  }

  void _shareVia(String platform) {
    final summary = _summary;
    if (summary == null) return;
    final message =
        "Join me on LagosKonect — Lagos's civic platform for your LGA. Sign up with my link: ${summary.link}";
    Clipboard.setData(ClipboardData(text: message));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Message copied — paste it into $platform'),
    ));
  }

  Future<void> _saveAccount() async {
    final bankName = _bankNameController.text.trim();
    final accountNumber = _accountNumberController.text.trim();
    final accountName = _accountNameController.text.trim();

    if (bankName.isEmpty || accountNumber.isEmpty || accountName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fill in all account fields')),
      );
      return;
    }
    if (!RegExp(r'^\d{10}$').hasMatch(accountNumber)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account number must be exactly 10 digits')),
      );
      return;
    }

    setState(() => _savingAccount = true);
    final response = await context.read<ReferralService>().savePayoutAccount(
          bankName: bankName,
          accountNumber: accountNumber,
          accountName: accountName,
        );
    if (!mounted) return;
    setState(() => _savingAccount = false);

    if (response.isSuccess) {
      setState(() => _editingAccount = false);
      await _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.error?.message ?? 'Could not save account'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  Future<void> _requestWithdrawal() async {
    setState(() => _requestingWithdrawal = true);
    final response = await context.read<ReferralService>().requestWithdrawal();
    if (!mounted) return;
    setState(() => _requestingWithdrawal = false);

    if (response.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Withdrawal requested')),
      );
      await _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.error?.message ?? 'Could not request withdrawal'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  Future<void> _saveIdType(String idType) async {
    final response = await context.read<AuthService>().updateProfile({'idType': idType});
    if (!mounted) return;
    if (response.isSuccess) {
      await _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.error?.message ?? 'Could not save ID type'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Referral Programme', style: AppTextStyles.headlineSmall),
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              TextButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final summary = _summary!;
    final payout = _payout;

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        children: [
          Text(
            'Invite neighbors and friends to join LagosKonect. Every successful referral earns you ₦${summary.rewardRate}.',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),

          // Stat cards
          Row(
            children: [
              Expanded(child: _StatCard(value: '${summary.referred}', label: 'REFERRED')),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  value: '₦${_formatMoney(summary.rewardAmount)}',
                  label: 'EARNED',
                  highlighted: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: _StatCard(value: '${summary.confirmed}', label: 'CONFIRMED')),
            ],
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary15,
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '₦${summary.rewardRate} per successful referral — referrals count after the person you invited completes account verification.',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Referral link
          Text('Your Referral Link', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('Share this link with your friends to track rewards',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(summary.link, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(fontFamily: 'monospace')),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => _copy('Link', summary.link),
                  icon: const Icon(Icons.copy_rounded, size: 14),
                  label: const Text('Copy'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('Code: ', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
              Text(summary.code, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              GestureDetector(
                onTap: () => _copy('Code', summary.code),
                child: Text('Copy code', style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _ShareButton(label: 'WhatsApp', icon: Icons.chat, color: const Color(0xFF25D366), onTap: () => _shareVia('WhatsApp'))),
              const SizedBox(width: 8),
              Expanded(child: _ShareButton(label: 'Twitter / X', icon: Icons.alternate_email, color: Colors.black, onTap: () => _shareVia('Twitter / X'))),
              const SizedBox(width: 8),
              Expanded(child: _ShareButton(label: 'Email', icon: Icons.email_outlined, color: AppColors.primary, onTap: () => _shareVia('Email'))),
            ],
          ),
          const SizedBox(height: 28),

          if (payout != null) ..._buildPayoutSection(payout),

          const SizedBox(height: 28),
          Text('Identity Verification', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          _buildIdentitySection(payout),

          const SizedBox(height: 28),
          Text('Withdrawal History', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (_withdrawals.isEmpty)
            Text('No withdrawals yet.', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted))
          else
            ..._withdrawals.map(_buildWithdrawalTile),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  List<Widget> _buildPayoutSection(PayoutSummary payout) {
    return [
      Text('Referral Earnings', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(
        '${_summary!.referred} referrals at ₦${_summary!.rewardRate}.00 each',
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(child: _MoneyStat(label: 'EARNED', amount: payout.totalEarned)),
          Expanded(child: _MoneyStat(label: 'PAID OUT', amount: payout.totalPaid)),
          Expanded(child: _MoneyStat(label: 'AWAITING', amount: payout.pendingAmount)),
        ],
      ),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Available: ₦${_formatMoney(payout.availableAmount)}',
                style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
            ),
            if (payout.openRequest != null)
              Text('Pending request', style: AppTextStyles.caption.copyWith(color: AppColors.warning))
            else
              SizedBox(
                width: 140,
                child: AppButton(
                  text: 'Withdraw',
                  isLoading: _requestingWithdrawal,
                  isExpanded: false,
                  onPressed: (payout.availableAmount < payout.minWithdrawal ||
                          payout.payoutAccount == null)
                      ? null
                      : _requestWithdrawal,
                ),
              ),
          ],
        ),
      ),
      if (payout.availableAmount < payout.minWithdrawal) ...[
        const SizedBox(height: 6),
        Text(
          'The minimum withdrawal is ₦${_formatMoney(payout.minWithdrawal)}. Keep referring to reach it.',
          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
        ),
      ],
      const SizedBox(height: 16),
      Text('Payout Account', style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      _buildPayoutAccountBox(payout),
    ];
  }

  Widget _buildPayoutAccountBox(PayoutSummary payout) {
    if (_editingAccount) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            TextField(
              controller: _bankNameController,
              decoration: const InputDecoration(labelText: 'Bank name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _accountNumberController,
              keyboardType: TextInputType.number,
              maxLength: 10,
              decoration: const InputDecoration(labelText: 'Account number', counterText: ''),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _accountNameController,
              decoration: const InputDecoration(labelText: 'Account name'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: _savingAccount ? null : () => setState(() => _editingAccount = false),
                    child: const Text('Cancel'),
                  ),
                ),
                Expanded(
                  child: AppButton(text: 'Save', isLoading: _savingAccount, onPressed: _saveAccount),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final account = payout.payoutAccount;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: account == null
                ? Text('No payout account on file', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(account.bankName, style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w600)),
                      Text('${account.accountNumber} · ${account.accountName}',
                          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
          ),
          TextButton(
            onPressed: () {
              if (account != null) {
                _bankNameController.text = account.bankName;
                _accountNumberController.text = account.accountNumber;
                _accountNameController.text = account.accountName;
              }
              setState(() => _editingAccount = true);
            },
            child: Text(account == null ? 'Add' : 'Change'),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadIdDocument() async {
    final file = await pickImageFromSheet(context);
    if (file == null || !mounted) return;

    setState(() => _uploadingDoc = true);
    final response = await context.read<AuthService>().uploadIdDocument(file);
    if (!mounted) return;
    setState(() => _uploadingDoc = false);

    if (response.isSuccess) {
      await _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.error?.message ?? 'Could not upload your document'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  Widget _buildIdentitySection(PayoutSummary? payout) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ID type', style: AppTextStyles.labelMedium),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _idTypes.map((type) {
              final selected = payout?.idType == type;
              return ChoiceChip(
                label: Text(type),
                selected: selected,
                onSelected: (_) => _saveIdType(type),
                selectedColor: AppColors.primary,
                labelStyle: AppTextStyles.labelSmall.copyWith(
                  color: selected ? AppColors.white : AppColors.textPrimary,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                payout?.idDocumentUrl != null ? Icons.check_circle : Icons.info_outline_rounded,
                size: 16,
                color: payout?.idDocumentUrl != null ? AppColors.success : AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  payout?.idDocumentUrl != null
                      ? 'Document on file'
                      : 'A clear photo of your ID (NIN, voter\'s card, driver\'s licence or passport).',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _uploadingDoc ? null : _uploadIdDocument,
            icon: _uploadingDoc
                ? const SizedBox(
                    width: 14, height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file_rounded, size: 16),
            label: Text(payout?.idDocumentUrl != null ? 'Replace document' : 'Upload document'),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawalTile(WithdrawalRequest w) {
    Color statusColor;
    switch (w.status) {
      case 'paid':
        statusColor = AppColors.success;
        break;
      case 'rejected':
        statusColor = AppColors.error;
        break;
      default:
        statusColor = AppColors.warning;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('₦${_formatMoney(w.amount)}', style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                Text(_formatDate(w.requestedAt), style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
            child: Text(w.status[0].toUpperCase() + w.status.substring(1),
                style: AppTextStyles.labelSmall.copyWith(color: statusColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  String _formatMoney(double amount) {
    return NumberFormat('#,##0').format(amount);
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    return DateFormat('d MMM y').format(dt.toLocal());
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final bool highlighted;

  const _StatCard({required this.value, required this.label, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        border: Border.all(color: highlighted ? AppColors.primary : AppColors.border),
      ),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.titleLarge.copyWith(
              fontWeight: FontWeight.w700, color: highlighted ? AppColors.white : AppColors.textPrimary)),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption.copyWith(
              color: highlighted ? AppColors.white70 : AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _MoneyStat extends StatelessWidget {
  final String label;
  final double amount;

  const _MoneyStat({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('₦${NumberFormat('#,##0').format(amount)}',
            style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
        Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
      ],
    );
  }
}

class _ShareButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ShareButton({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: color),
      label: Text(label, style: AppTextStyles.labelSmall, overflow: TextOverflow.ellipsis),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: color.withValues(alpha: 0.4)),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      ),
    );
  }
}
