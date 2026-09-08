import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/reel_service.dart';
import 'package:lagoskonnect/models/reel.dart';
import 'package:lagoskonnect/widgets/reel_widget.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';

class ReelFeedPage extends StatefulWidget {
  const ReelFeedPage({super.key});

  @override
  State<ReelFeedPage> createState() => _ReelFeedPageState();
}

class _ReelFeedPageState extends State<ReelFeedPage> {
  List<Reel> _reels = [];
  bool _isLoading = true;
  bool _hasMore = true;
  int _currentPage = 1;
  String? _errorMessage;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _fetchReels();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetchReels() async {
    if (!_hasMore || _isLoading) return;

    setState(() => _isLoading = true);

    final reelService = Provider.of<ReelService>(context, listen: false);
    final response = await reelService.fetchReels(page: _currentPage);

    if (response.isSuccess && response.data != null) {
      final result = response.data!;
      setState(() {
        _reels.addAll(result.data);
        _hasMore = result.hasMore;
        _currentPage++;
      });
    } else {
      setState(() => _errorMessage = response.error?.message ?? 'Failed to load reels');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _reels.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.darkBg,
        body: Center(child: CircularProgressIndicator(color: AppColors.white)),
      );
    }

    if (_errorMessage != null && _reels.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.darkBg,
        body: Center(
          child: Text(
            _errorMessage!,
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: _reels.length,
        onPageChanged: (index) {
          if (index >= _reels.length - 2 && _hasMore) {
            _fetchReels();
          }
        },
        itemBuilder: (context, index) {
          final reel = _reels[index];
          return ReelWidget(reel: reel);
        },
      ),
    );
  }
}
