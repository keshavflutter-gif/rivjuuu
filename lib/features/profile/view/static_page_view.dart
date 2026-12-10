import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/storage/token_storage_service.dart';
import '../../../data/models/common/static_page_api_model.dart';
import '../../../data/repositories/common/static_page_repository.dart';

class StaticPageView extends StatefulWidget {
  final String pageType;
  final String fallbackTitle;
  final String? pageId;
  final StaticPageRepository? staticPageRepository;

  const StaticPageView({
    super.key,
    required this.pageType,
    required this.fallbackTitle,
    this.pageId,
    this.staticPageRepository,
  });

  @override
  State<StaticPageView> createState() => _StaticPageViewState();
}

class _StaticPageViewState extends State<StaticPageView> {
  late final StaticPageRepository _repository;
  bool _isLoading = true;
  String? _errorMessage;
  StaticPageData? _pageData;

  @override
  void initState() {
    super.initState();
    _repository = widget.staticPageRepository ?? DefaultStaticPageRepository();
    _loadStaticPage();
  }

  Future<void> _loadStaticPage() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final storage = await TokenStorageService.getInstance();
      final token = await storage.getAccessToken();

      String targetId = (widget.pageId ?? '').trim();
      StaticPageData? matchedFromList;

      if (targetId.isEmpty) {
        final listRes = await _repository.getStaticPages(authToken: token);
        final wantedType = widget.pageType.toUpperCase().trim();
        for (final item in listRes.data) {
          if (item.type.toUpperCase().trim() == wantedType) {
            matchedFromList = item;
            targetId = item.id;
            break;
          }
        }
        if (targetId.isEmpty && listRes.data.isNotEmpty) {
          matchedFromList = listRes.data.first;
          targetId = matchedFromList.id;
        }
      }

      if (targetId.isEmpty) {
        if (!mounted) return;
        setState(() {
          _pageData = matchedFromList;
          _isLoading = false;
          if (matchedFromList == null) {
            _errorMessage = 'Content not found.';
          }
        });
        return;
      }

      final detailRes = await _repository.getStaticPageDetail(
        id: targetId,
        authToken: token,
      );
      if (!mounted) return;

      setState(() {
        _pageData = detailRes.data ?? matchedFromList;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  String _resolveImageUrl(String raw) {
    final url = raw.trim();
    if (url.isEmpty) return '';
    if (url.startsWith('/uploads/')) return '${ApiEndpoints.baseUrl}$url';
    if (url.startsWith('uploads/')) return '${ApiEndpoints.baseUrl}/$url';
    return url;
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final title = _pageData?.localizedTitle(locale).trim().isNotEmpty == true
        ? _pageData!.localizedTitle(locale)
        : widget.fallbackTitle;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.line),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.coral),
                    )
                  : _errorMessage != null
                      ? _buildErrorState()
                      : _buildContent(locale),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: AppColors.coral,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadStaticPage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.coral,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Retry',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(String locale) {
    final data = _pageData;
    if (data == null) return const SizedBox.shrink();

    final imageUrl = _resolveImageUrl(data.staticImage);
    final description = data.localizedDescription(locale);
    final hasPhone = data.phone.trim().isNotEmpty;
    final hasEmail = data.email.trim().isNotEmpty;
    final hasLocation = data.location.trim().isNotEmpty;
    final hasMeta =
        data.version.trim().isNotEmpty || data.effectiveDate.trim().isNotEmpty;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://'))
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.network(
                  imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),

          if (hasMeta)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (data.version.trim().isNotEmpty)
                    _buildMetaChip('Version ${data.version.trim()}'),
                  if (data.effectiveDate.trim().isNotEmpty)
                    _buildMetaChip('Effective: ${data.effectiveDate.trim()}'),
                ],
              ),
            ),

          if (description.trim().isNotEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Text(
                description,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  height: 1.65,
                  color: AppColors.navy,
                ),
              ),
            ),

          if (hasPhone || hasEmail || hasLocation) ...[
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  if (hasEmail)
                    _buildContactRow(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: data.email.trim(),
                    ),
                  if (hasEmail && (hasPhone || hasLocation))
                    const Divider(height: 1, color: AppColors.line),
                  if (hasPhone)
                    _buildContactRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone',
                      value: data.phone.trim(),
                    ),
                  if (hasPhone && hasLocation)
                    const Divider(height: 1, color: AppColors.line),
                  if (hasLocation)
                    _buildContactRow(
                      icon: Icons.location_on_outlined,
                      label: 'Location',
                      value: data.location.trim(),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetaChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.text,
        ),
      ),
    );
  }

  Widget _buildContactRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3EC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.coral),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

