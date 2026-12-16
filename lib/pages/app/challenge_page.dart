import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/challenge.dart';
import 'package:lagoskonnect/services/challenge_service.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/widgets/common/image_source_sheet.dart';
import 'package:lagoskonnect/pages/app/settings/edit_profile_page.dart';

/// Live poster art served by the web app — used as-is so the mobile banner
/// never drifts from the real one (same designed asset, updated centrally).
const _posterImageUrl = 'https://lagoskonect.com/assets/lagos/challenge-plate.jpg';

class ChallengePage extends StatefulWidget {
  const ChallengePage({super.key});

  @override
  State<ChallengePage> createState() => _ChallengePageState();
}

class _Phase {
  final String key; // upcoming | open | judging | announced | closed
  final String badge;
  final String label;
  final DateTime? target;
  final DateTime? at;
  const _Phase({required this.key, required this.badge, required this.label, this.target, this.at});
}

class _ChallengePageState extends State<ChallengePage> {
  Challenge? _challenge;
  List<ChallengeEntry> _pastEntries = [];
  List<ChallengeWinner> _winners = [];
  bool _loading = true;
  String? _loadError;

  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _declared = false;
  bool _submitting = false;
  String? _formError;
  bool _prefilled = false;
  List<ChallengeMedia> _media = [];
  bool _uploadingMedia = false;

  Timer? _tick;
  Duration? _remaining;

  @override
  void initState() {
    super.initState();
    _load();
    _loadWinners();
  }

  @override
  void dispose() {
    _tick?.cancel();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final response = await context.read<ChallengeService>().fetchCurrent();
    if (!mounted) return;

    if (response.isSuccess) {
      setState(() {
        _challenge = response.data;
        _loadError = null;
        if (!_prefilled) {
          final entry = _challenge?.myEntry;
          _titleController.text = entry?.title ?? '';
          _bodyController.text = entry?.body ?? '';
          _declared = entry != null;
          _media = entry?.media ?? [];
          _prefilled = true;
        }
      });
      _startCountdown();
      _loadMine();
    } else {
      setState(() => _loadError = response.error?.message ?? 'Could not load this week\'s challenge.');
    }
    setState(() => _loading = false);
  }

  Future<void> _loadMine() async {
    final response = await context.read<ChallengeService>().fetchMine();
    if (!mounted || !response.isSuccess || response.data == null) return;
    final myEntryId = _challenge?.myEntry?.id;
    setState(() {
      _pastEntries = response.data!
          .where((e) => _challenge == null || e.id != myEntryId || e.challengeStatus == 'announced')
          .toList();
    });
  }

  Future<void> _loadWinners() async {
    final response = await context.read<ChallengeService>().fetchWinners();
    if (!mounted || !response.isSuccess || response.data == null) return;
    setState(() => _winners = response.data!);
  }

  DateTime? _parseLagos(String? s) {
    if (s == null || s.isEmpty) return null;
    try {
      return DateTime.parse('${s.replaceFirst(' ', 'T')}+01:00');
    } catch (_) {
      return null;
    }
  }

  _Phase _phase(Challenge c) {
    final now = DateTime.now();
    final opens = _parseLagos(c.opensAt);
    final closes = _parseLagos(c.closesAt);

    if (c.status == 'announced') {
      return _Phase(key: 'announced', badge: 'Winner announced', label: 'Winner announced', at: _parseLagos(c.announcedAt));
    }
    if (c.status == 'cancelled') {
      return const _Phase(key: 'closed', badge: 'Cancelled', label: 'Cancelled');
    }
    if (opens != null && now.isBefore(opens)) {
      return _Phase(key: 'upcoming', badge: 'Opens soon', label: 'Entries open in', target: opens, at: opens);
    }
    if (c.isOpen && closes != null) {
      return _Phase(key: 'open', badge: 'Open for entries', label: 'Entries close in', target: closes, at: closes);
    }
    if (closes != null && !now.isBefore(closes)) {
      return _Phase(key: 'judging', badge: 'Judging', label: 'Judging under way', at: closes);
    }
    return _Phase(key: 'closed', badge: 'Entries closed', label: 'Entries closed', at: closes);
  }

  bool _canEnter(Challenge c) => _phase(c).key == 'open';

  void _startCountdown() {
    _tick?.cancel();
    final c = _challenge;
    if (c == null) return;
    final phase = _phase(c);
    if (phase.target == null) {
      setState(() => _remaining = null);
      return;
    }
    void paint() {
      final ms = phase.target!.difference(DateTime.now());
      if (ms.isNegative) {
        _tick?.cancel();
        _load();
        return;
      }
      if (mounted) setState(() => _remaining = ms);
    }

    paint();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => paint());
  }

  int _wordCount(String text) {
    final t = text.trim();
    if (t.isEmpty) return 0;
    return t.split(RegExp(r'\s+')).length;
  }

  Future<void> _addMedia(Challenge c) async {
    final limit = c.format == 'video' ? 1 : (c.photoLimit > 0 ? c.photoLimit : 3);
    if (_media.length >= limit) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('You can attach at most $limit file${limit == 1 ? '' : 's'}.'),
      ));
      return;
    }

    final file = c.format == 'video'
        ? await pickVideoFromGallery(
            context,
            maxDuration: c.videoSeconds > 0 ? Duration(seconds: c.videoSeconds) : null,
          )
        : await pickImageFromSheet(context);
    if (file == null || !mounted) return;

    setState(() => _uploadingMedia = true);
    final response = await context.read<ChallengeService>().uploadMedia(file);
    if (!mounted) return;
    setState(() => _uploadingMedia = false);

    if (response.isSuccess && response.data != null) {
      setState(() => _media = [..._media, response.data!]);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.error?.message ?? 'Upload failed.'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  void _removeMedia(int index) {
    setState(() => _media = [..._media]..removeAt(index));
  }

  Future<void> _submit() async {
    final c = _challenge;
    if (c == null || _submitting) return;

    if (!_canEnter(c)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_phase(c).key == 'upcoming'
            ? 'Entries are not open yet.'
            : 'Entries have closed for this week.'),
      ));
      _load();
      return;
    }
    if (!_declared) {
      setState(() => _formError = 'Please confirm the entry is your own original work.');
      return;
    }
    if (c.format == 'photo' && _media.isEmpty) {
      setState(() => _formError = 'Add your photograph before submitting.');
      return;
    }
    if (c.format == 'video' && _media.isEmpty) {
      setState(() => _formError = 'Add your video before submitting.');
      return;
    }

    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (c.wantsText) {
      final words = _wordCount(body);
      if (c.wordMin > 0 && words < c.wordMin) {
        setState(() => _formError = 'That is $words word${words == 1 ? '' : 's'}. '
            'You need ${c.wordMin - words} more to reach the ${c.wordMin} minimum.');
        return;
      }
      if (c.wordLimit > 0 && words > c.wordLimit) {
        setState(() => _formError = 'That is $words words, ${words - c.wordLimit} over the ${c.wordLimit} maximum.');
        return;
      }
    }

    setState(() {
      _submitting = true;
      _formError = null;
    });

    final response = await context.read<ChallengeService>().submitEntry(
          challengeId: c.id,
          title: title,
          body: body,
          media: _media,
        );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (response.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Your entry is in. Good luck!'),
        backgroundColor: AppColors.success,
      ));
      await _load();
    } else {
      setState(() => _formError = response.error?.message ?? 'Could not submit your entry.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('₦50K Weekly Challenge', style: AppTextStyles.headlineSmall),
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_loadError!, textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                        const SizedBox(height: 12),
                        TextButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  color: AppColors.primary,
                  child: ListView(
                    padding: const EdgeInsets.all(AppDimensions.paddingL),
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
                        child: Image.network(
                          _posterImageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => AspectRatio(
                            aspectRatio: 1800 / 693,
                            child: Container(
                              color: AppColors.primary15,
                              alignment: Alignment.center,
                              child: const Text('₦50K Weekly Skill Challenge',
                                  style: AppTextStyles.titleMedium, textAlign: TextAlign.center),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_challenge == null)
                        _emptyHero()
                      else ...[
                        _liveHero(_challenge!),
                        const SizedBox(height: 20),
                        _entrySection(_challenge!),
                        const SizedBox(height: 24),
                        _criteriaCard(_challenge!),
                        const SizedBox(height: 16),
                        _glanceCard(_challenge!),
                      ],
                      if (_pastEntries.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        _pastEntriesCard(),
                      ],
                      if (_winners.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        _winnersCard(),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  Widget _emptyHero() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('The ₦50K Weekly Challenge is coming', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Every week we set a challenge about Lagos. The best entry wins ₦50,000 — judged on merit, never a raffle. The first brief lands here soon.',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: _showRules, child: const Text('Read the rules')),
      ],
    );
  }

  Widget _liveHero(Challenge c) {
    final phase = _phase(c);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _pill(c.weekCode, AppColors.surface, AppColors.textSecondary),
            _pill(phase.badge, _phaseBg(phase.key), _phaseFg(phase.key)),
          ],
        ),
        const SizedBox(height: 10),
        Text(c.title, style: AppTextStyles.headlineMedium.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(c.question, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.5)),
        const SizedBox(height: 14),
        _countdownStrip(phase),
        const SizedBox(height: 14),
        OutlinedButton(onPressed: _showRules, child: const Text('Rules & judging criteria')),
      ],
    );
  }

  Widget _countdownStrip(_Phase phase) {
    if (phase.target == null || _remaining == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        ),
        child: Row(
          children: [
            Text(phase.label, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textMuted)),
            const Spacer(),
            Text(
              phase.at != null
                  ? DateFormat('d MMM, h:mm a').format(phase.at!)
                  : 'Winner announced soon',
              style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    }
    final d = _remaining!.inDays;
    final h = _remaining!.inHours % 24;
    final m = _remaining!.inMinutes % 60;
    final s = _remaining!.inSeconds % 60;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary15,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
      ),
      child: Row(
        children: [
          Text(phase.label, style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
          const Spacer(),
          Text(
            '${d > 0 ? '${d}d ' : ''}${h}h ${m}m ${s.toString().padLeft(2, '0')}s',
            style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _entrySection(Challenge c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your entry', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          if (c.brief != null && c.brief!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(c.brief!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, height: 1.5)),
          ],
          const SizedBox(height: 14),
          _buildEntryBody(c),
        ],
      ),
    );
  }

  Widget _buildEntryBody(Challenge c) {
    if (!_canEnter(c)) {
      if (c.myEntry == null) {
        final phase = _phase(c);
        String msg;
        if (phase.key == 'upcoming') {
          msg = 'Entries open ${phase.at != null ? DateFormat('EEEE d MMMM, h:mm a').format(phase.at!) : 'soon'}. '
              'Come back then — the brief above is this week\'s, so you can start thinking now.';
        } else if (phase.key == 'judging') {
          msg = 'Entries have closed and judging is under way. The winner is announced once every entry has been read.';
        } else {
          msg = c.status == 'announced'
              ? 'This week is finished. The next challenge opens on Monday.'
              : 'Entries are closed for this week.';
        }
        return Text(msg, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary));
      }
      return _lockedEntryPreview(c.myEntry!);
    }

    if (c.blockReason != null) {
      return _blockReasonCard(c.blockReason!);
    }

    return _entryForm(c);
  }

  Widget _lockedEntryPreview(ChallengeEntry e) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            children: [
              const TextSpan(text: 'Entries are closed. Here is what you submitted — reference '),
              TextSpan(text: e.refCode, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const TextSpan(text: '.'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (e.title != null && e.title!.isNotEmpty)
          Text(e.title!, style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
        if (e.body != null && e.body!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(e.body!, style: AppTextStyles.bodyMedium.copyWith(height: 1.5)),
        ],
        if (e.status == 'winner') ...[
          const SizedBox(height: 10),
          Text('🏆 Your entry won this week. Check your email for the payout steps.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.success, fontWeight: FontWeight.w600)),
        ],
        if (e.note != null && e.note!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(e.note!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.warning)),
        ],
      ],
    );
  }

  Widget _blockReasonCard(String reason) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.warning),
              const SizedBox(width: 8),
              Expanded(
                child: Text(reason, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EditProfilePage()),
            ),
            child: const Text('Go to Profile'),
          ),
        ],
      ),
    );
  }

  Widget _entryForm(Challenge c) {
    final words = _wordCount(_bodyController.text);
    final short = c.wordMin > 0 && words < c.wordMin;
    final over = c.wordLimit > 0 && words > c.wordLimit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (c.myEntry != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text.rich(
              TextSpan(
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                children: [
                  const TextSpan(text: 'Entry received — reference '),
                  TextSpan(text: c.myEntry!.refCode, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const TextSpan(text: '. You can keep editing it until entries close.'),
                ],
              ),
            ),
          ),
        Text('Give your entry a title (optional)', style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        TextField(
          controller: _titleController,
          maxLength: 200,
          decoration: const InputDecoration(
            hintText: 'e.g. Turning our abandoned corner into a community garden',
            counterText: '',
          ),
        ),
        const SizedBox(height: 12),
        if (c.wantsText) ...[
          Text(
            'Your answer${c.wordMin > 0 ? ' (minimum ${c.wordMin} words)' : ''}',
            style: AppTextStyles.labelMedium,
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _bodyController,
            maxLines: 10,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: c.wordMin > 0
                  ? 'Answer this week\'s question in your own words — at least ${c.wordMin} words, so there is room to say which street, what it would cost, and what has been tried.'
                  : 'Answer this week\'s question in your own words.',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            short
                ? '$words words — ${c.wordMin - words} more to reach the ${c.wordMin} minimum'
                : over
                    ? '$words words — over the ${c.wordLimit} maximum, trim it before submitting'
                    : '$words words',
            style: AppTextStyles.caption.copyWith(
              color: short || over ? AppColors.error : AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (c.wantsMedia) ...[
          Text(
            c.format == 'video' ? 'Your video' : 'Your photograph${c.photoLimit > 1 ? 's' : ''}',
            style: AppTextStyles.labelMedium,
          ),
          const SizedBox(height: 8),
          _mediaPicker(c),
          const SizedBox(height: 4),
          Text(
            c.format == 'video'
                ? 'A video from your gallery, up to ${c.videoSeconds > 0 ? '${c.videoSeconds}s' : 'a few minutes'}.'
                : 'JPG, PNG or WEBP. A phone photo can score full marks.',
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
        ],
        CheckboxListTile(
          value: _declared,
          onChanged: (v) => setState(() => _declared = v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(
            'I confirm this entry is my own original work and I accept the competition rules.',
            style: AppTextStyles.bodySmall,
          ),
        ),
        if (_formError != null) ...[
          const SizedBox(height: 4),
          Text(_formError!, style: AppTextStyles.caption.copyWith(color: AppColors.error)),
        ],
        const SizedBox(height: 12),
        AppButton(
          text: c.myEntry != null ? 'Update my entry' : 'Submit my entry',
          isLoading: _submitting,
          onPressed: _submit,
        ),
      ],
    );
  }

  Widget _mediaPicker(Challenge c) {
    final limit = c.format == 'video' ? 1 : (c.photoLimit > 0 ? c.photoLimit : 3);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (int i = 0; i < _media.length; i++) _mediaThumb(_media[i], i),
        if (_media.length < limit)
          GestureDetector(
            onTap: _uploadingMedia ? null : () => _addMedia(c),
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                color: AppColors.surface,
              ),
              alignment: Alignment.center,
              child: _uploadingMedia
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      c.format == 'video' ? Icons.videocam_outlined : Icons.add_photo_alternate_outlined,
                      color: AppColors.textMuted,
                    ),
            ),
          ),
      ],
    );
  }

  Widget _mediaThumb(ChallengeMedia m, int index) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          child: m.type == 'video'
              ? Container(
                  width: 84, height: 84,
                  color: AppColors.darkSurface,
                  alignment: Alignment.center,
                  child: const Icon(Icons.play_circle_fill, color: Colors.white70, size: 28),
                )
              : Image.network(
                  m.url,
                  width: 84, height: 84,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 84, height: 84,
                    color: AppColors.surfaceHover,
                    child: const Icon(Icons.broken_image_outlined, color: AppColors.textMuted),
                  ),
                ),
        ),
        Positioned(
          right: -6,
          top: -6,
          child: GestureDetector(
            onTap: () => _removeMedia(index),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
              child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _criteriaCard(Challenge c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How it is judged', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            'Every eligible entry is scored out of ${c.criteriaTotal} by our judging panel. The highest average wins.',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          ...c.criteria.map((k) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: Text(k.label, style: AppTextStyles.bodySmall)),
                    Text('${k.max}', style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              )),
          const SizedBox(height: 4),
          Text(
            'Likes, comments, followers and referrals count for nothing here — judges do not even see them.',
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _glanceCard(Challenge c) {
    final facts = <MapEntry<String, String>>[
      MapEntry('Format', c.formatLabel),
      if (c.wordMin > 0) MapEntry('Minimum length', '${c.wordMin} words'),
      if (c.wordLimit > 0) MapEntry('Maximum length', '${c.wordLimit} words'),
      if (c.wantsMedia && c.photoLimit > 0) MapEntry('Attachments', 'up to ${c.photoLimit}'),
      if (c.format == 'video' && c.videoSeconds > 0) MapEntry('Video length', '${c.videoSeconds}s max'),
      if (_parseLagos(c.closesAt) != null)
        MapEntry('Entries close', DateFormat('EEE d MMM, h:mm a').format(_parseLagos(c.closesAt)!)),
      MapEntry('Entries so far', '${c.entryCount}'),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('This week at a glance', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...facts.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Text(f.key, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted)),
                    const Spacer(),
                    Text(f.value, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _pastEntriesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your past entries', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ..._pastEntries.map((e) {
            final judged = e.challengeStatus == 'announced';
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.challengeTitle ?? '', style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(
                          '${e.weekCode ?? ''} · ${e.refCode}',
                          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  if (e.won == true)
                    _pill('Winner', AppColors.successBg, AppColors.success)
                  else
                    _pill(judged ? 'Judged' : 'In progress', AppColors.surfaceHover, AppColors.textSecondary),
                  if (e.score != null) ...[
                    const SizedBox(width: 8),
                    Text('${e.score!.toStringAsFixed(1)}/100', style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _winnersCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent winners', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ..._winners.map((w) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (w.media.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(w.media.first.url, width: 56, height: 56, fit: BoxFit.cover),
                      )
                    else
                      Container(
                        width: 56, height: 56,
                        decoration: BoxDecoration(color: AppColors.primary15, borderRadius: BorderRadius.circular(8)),
                        alignment: Alignment.center,
                        child: const Text('🏆', style: TextStyle(fontSize: 24)),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${w.weekCode} · ₦${NumberFormat('#,##0').format(w.prizeAmount)}',
                            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                          ),
                          Text(w.entryTitle ?? w.title, style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                          Row(
                            children: [
                              AvatarWidget(size: 16, fallbackText: w.winnerUsername ?? '?'),
                              const SizedBox(width: 6),
                              Text('@${w.winnerUsername ?? ''}', style: AppTextStyles.caption),
                              if (w.winnerLgaName != null) ...[
                                Text(' · ${w.winnerLgaName}', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _pill(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull)),
      child: Text(text, style: AppTextStyles.labelSmall.copyWith(color: fg)),
    );
  }

  Color _phaseBg(String key) {
    switch (key) {
      case 'open':
        return AppColors.successBg;
      case 'judging':
        return AppColors.warningBg;
      case 'announced':
        return AppColors.primary15;
      default:
        return AppColors.surfaceHover;
    }
  }

  Color _phaseFg(String key) {
    switch (key) {
      case 'open':
        return AppColors.success;
      case 'judging':
        return AppColors.warning;
      case 'announced':
        return AppColors.primary;
      default:
        return AppColors.textSecondary;
    }
  }

  void _showRules() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.borderRadiusLG)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(
              color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              child: Row(
                children: [
                  Expanded(
                    child: Text('₦50K Weekly Skill Challenge — rules',
                        style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(AppDimensions.paddingL, 0, AppDimensions.paddingL, 24),
                children: const [
                  _RulesSection(
                    title: null,
                    body: 'Every week Lagos Konect sets a challenge about Lagos — its people, places, '
                        'businesses, culture or future. You submit an original entry, our judging panel '
                        'scores it against published criteria, and the highest-scoring entry wins ₦50,000.\n\n'
                        'No random draw · No raffle · No public vote · No purchase necessary · No payment to '
                        'enter · No referral requirement.',
                  ),
                  _RulesSection(
                    title: '1. Who can enter',
                    body: '• You must be 18 or over.\n'
                        '• Your account must be verified before you submit.\n'
                        '• You need a genuine account with a phone number on your profile.\n'
                        '• The entry must be your own original work, submitted before the deadline.\n\n'
                        'Lagos Konect staff who run the competition, judges, and their immediate families may not enter.',
                  ),
                  _RulesSection(
                    title: '2. Free to enter',
                    body: 'Entering is free. You never have to buy anything, pay a fee, or refer anyone to take part.',
                  ),
                  _RulesSection(
                    title: '3. The weekly timetable',
                    body: '• Monday, 8:00am — the new challenge is published.\n'
                        '• Monday to Friday — entries are accepted; edit as often as you like.\n'
                        '• Friday, 9:00pm — entries close.\n'
                        '• Saturday — checks and judging.\n'
                        '• Sunday evening — the winner is announced.',
                  ),
                  _RulesSection(
                    title: '4. One entry per person',
                    body: 'One person, one account, one entry per week. Extra accounts created to enter more than once are prohibited.',
                  ),
                  _RulesSection(
                    title: '5. Length',
                    body: 'Unless the brief says otherwise, a written entry must be between 300 and 500 words. '
                        'Length by itself earns nothing — padding makes an entry weaker, not longer.',
                  ),
                  _RulesSection(
                    title: '6. How entries are scored',
                    body: 'Every eligible entry is marked out of 100 against the criteria shown on this page. '
                        'A phone photo or video can score full marks — professional equipment is not required.',
                  ),
                  _RulesSection(
                    title: '7. What has no effect on the result',
                    body: 'Likes, comments, shares, follower counts, referrals and previous wins count for nothing. '
                        'Judges never see them.',
                  ),
                  _RulesSection(
                    title: '8. Ties',
                    body: 'Tied entries are compared on Lagos insight, then originality, then relevance, then quality. '
                        'If still level, both get a short extra challenge. There is no coin toss.',
                  ),
                  _RulesSection(
                    title: '9–10. Verification and payment',
                    body: 'Before a prize is paid we may verify identity, age, account ownership and that the work is '
                        'yours. Winners are contacted through their account, phone and email, and the prize is normally '
                        'paid by bank transfer within 7 business days after verification. We will never ask you to pay '
                        'anything to receive a prize.',
                  ),
                  _RulesSection(
                    title: '11. Honesty rules',
                    body: 'Multiple accounts, false identity, bots, plagiarism, impersonation and attempts to influence '
                        'a judge will disqualify an entry. Entries must be your own work; AI-generated photos, video or '
                        'substantially AI-written entries are not accepted.',
                  ),
                  _RulesSection(
                    title: '12–13. Your content',
                    body: 'You keep ownership of your work. By entering you allow Lagos Konect to show it on the '
                        'platform and feature winning entries in our own marketing, with credit.',
                  ),
                  _RulesSection(
                    title: '15. Complaints',
                    body: 'You can raise a concern about eligibility, plagiarism, fraud or an administrative error '
                        'through Customer Support — tell us the week, the entry, and the reason.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RulesSection extends StatelessWidget {
  final String? title;
  final String body;
  const _RulesSection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(title!, style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
          ],
          Text(body, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, height: 1.6)),
        ],
      ),
    );
  }
}
