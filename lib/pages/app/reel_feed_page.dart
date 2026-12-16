import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/reel_service.dart';
import 'package:lagoskonnect/models/reel.dart';
import 'package:lagoskonnect/widgets/reel_widget.dart';
import 'package:lagoskonnect/widgets/common/app_drawer.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class ReelFeedPage extends StatefulWidget {
  /// False while this page is alive but off-screen — MainPage keeps every
  /// tab mounted in an IndexedStack so switching tabs doesn't lose scroll
  /// position, but that means a reel left playing here carried on in the
  /// background, audio and all, until the user came back to this tab.
  final bool active;

  const ReelFeedPage({super.key, this.active = true});

  @override
  State<ReelFeedPage> createState() => _ReelFeedPageState();
}

class _ReelFeedPageState extends State<ReelFeedPage> with WidgetsBindingObserver {
  List<Reel> _reels = [];
  bool _isLoading = true;
  bool _hasMore = true;
  int _currentPage = 1;
  String? _errorMessage;
  final PageController _pageController = PageController();
  int _visibleIndex = 0;
  bool _appInForeground = true;

  /// Only the one reel actually on screen — this tab, this page, app in the
  /// foreground — is ever allowed to play.
  bool _activeAt(int index) => widget.active && _appInForeground && index == _visibleIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fetchReels();
  }

  @override
  void didUpdateWidget(covariant ReelFeedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Tab switched away/back — rebuild so the visible reel's play state
    // follows `active` (handled by ReelWidget's own didUpdateWidget).
    if (oldWidget.active != widget.active) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final inForeground = state == AppLifecycleState.resumed;
    if (inForeground != _appInForeground) {
      setState(() => _appInForeground = inForeground);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetchReels() async {
    if (!_hasMore || _isLoading && _reels.isNotEmpty) return;

    setState(() => _isLoading = true);

    final reelService = Provider.of<ReelService>(context, listen: false);
    final response = await reelService.fetchReels(page: _currentPage);

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      final result = response.data!;
      setState(() {
        _reels.addAll(result.data);
        _hasMore = result.hasMore;
        _currentPage++;
        _errorMessage = null;
      });
    } else {
      setState(() => _errorMessage = response.error?.message ?? 'Failed to load reels');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    // Immersive dark status bar for reels
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBodyBehindAppBar: true,
        // Reached both as a pushed detail view (back pops it) and as the
        // "Reels" tab root (nothing to pop to) — the top-left button below
        // switches behaviour based on which context it's in, and the drawer
        // is always here as a second way out of the tab.
        drawer: const AppDrawer(currentRoute: '/reels'),
        body: Stack(
          children: [
            if (_isLoading && _reels.isEmpty)
              const Center(child: CircularProgressIndicator(color: Colors.white))
            else if (_errorMessage != null && _reels.isEmpty)
              _buildError()
            else if (_reels.isEmpty)
              _buildEmpty()
            else
              PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: _reels.length,
                onPageChanged: (index) {
                  setState(() => _visibleIndex = index);
                  if (index >= _reels.length - 2 && _hasMore) {
                    _fetchReels();
                  }
                },
                itemBuilder: (context, index) => ReelWidget(
                  key: ValueKey(_reels[index].reelId),
                  reel: _reels[index],
                  active: _activeAt(index),
                ),
              ),

            // Top bar (Back + Reels title + Search + More)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    // Pushed as a detail view → pop. Shown as the tab root
                    // (nothing to pop to) → open the drawer instead of a
                    // dead-end back arrow.
                    Builder(
                      builder: (ctx) {
                        final canPop = Navigator.of(ctx).canPop();
                        return _circleIconButton(
                          icon: canPop
                              ? Icons.arrow_back_ios_new_rounded
                              : Icons.menu_rounded,
                          onTap: () => canPop
                              ? Navigator.of(ctx).maybePop()
                              : Scaffold.of(ctx).openDrawer(),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Reels',
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    _circleIconButton(icon: Icons.search_rounded, onTap: () {}),
                    const SizedBox(width: 8),
                    _circleIconButton(icon: Icons.more_vert_rounded, onTap: () {}),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleIconButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.black.withValues(alpha: 0.3),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.white54, size: 48),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'Something went wrong',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              setState(() {
                _reels = [];
                _currentPage = 1;
                _hasMore = true;
                _errorMessage = null;
              });
              _fetchReels();
            },
            child: const Text('Retry', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.movie_outlined, color: Colors.white38, size: 64),
          const SizedBox(height: 12),
          Text(
            'No reels yet',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}