import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/helpers/image_url_helper.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:path_provider/path_provider.dart';

bool isPdfSizeGuideUrl(String url) {
  final path = Uri.tryParse(url)?.path.toLowerCase() ?? url.toLowerCase();
  return path.endsWith('.pdf');
}

class SizeGuideButton extends StatelessWidget {
  const SizeGuideButton({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final isPdf = isPdfSizeGuideUrl(url);
    return OutlinedButton.icon(
      onPressed: () => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => _SizeGuideViewer(url: url, isPdf: isPdf),
        ),
      ),
      icon: Icon(
        isPdf ? Icons.picture_as_pdf_outlined : Icons.straighten_outlined,
        color: AppColors.mainDarkBlueColor,
      ),
      label: Text(
        LocaleKeys.product_sizeGuide.tr(),
        style: TextStyles.cairo15DarkBlueRegular,
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: Size(double.infinity, 44.h),
        side: BorderSide(color: AppColors.mainDarkBlueColor),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }
}

class _SizeGuideViewer extends StatefulWidget {
  const _SizeGuideViewer({required this.url, required this.isPdf});

  final String url;
  final bool isPdf;

  @override
  State<_SizeGuideViewer> createState() => _SizeGuideViewerState();
}

class _SizeGuideViewerState extends State<_SizeGuideViewer> {
  String? _pdfPath;
  Object? _error;

  String get _fullUrl => ImageHelper.getFullImageUrl(widget.url);

  @override
  void initState() {
    super.initState();
    if (widget.isPdf) _downloadPdf();
  }

  Future<void> _downloadPdf() async {
    try {
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}/labees-size-guide-${DateTime.now().microsecondsSinceEpoch}.pdf',
      );
      await Dio().download(_fullUrl, file.path);
      if (!mounted) {
        await file.delete().catchError((_) => file);
        return;
      }
      setState(() => _pdfPath = file.path);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  void dispose() {
    final path = _pdfPath;
    if (path != null) File(path).delete().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isPdf ? const Color(0xFFF1F3F6) : Colors.black,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        foregroundColor: AppColors.mainDarkBlueColor,
        elevation: 0,
        title: Text(
          LocaleKeys.product_sizeGuide.tr(),
          style: TextStyles.cairo15DarkBlueRegular.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(child: widget.isPdf ? _buildPdf() : _buildImage()),
    );
  }

  Widget _buildPdf() {
    if (_error != null) return _errorState();
    final path = _pdfPath;
    if (path == null) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.mainDarkBlueColor),
      );
    }

    return PDFView(
      filePath: path,
      enableSwipe: true,
      swipeHorizontal: false,
      autoSpacing: true,
      pageFling: true,
      onError: (error) {
        if (mounted) setState(() => _error = error);
      },
      onPageError: (_, error) {
        if (mounted) setState(() => _error = error);
      },
    );
  }

  Widget _buildImage() {
    return InteractiveViewer(
      minScale: 0.8,
      maxScale: 5,
      child: Center(
        child: CachedNetworkImage(
          imageUrl: _fullUrl,
          fit: BoxFit.contain,
          placeholder: (_, _) =>
              const CircularProgressIndicator(color: Colors.white),
          errorWidget: (_, _, error) => _errorState(color: Colors.white),
        ),
      ),
    );
  }

  Widget _errorState({Color? color}) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.broken_image_outlined,
              color: color ?? AppColors.mainDarkBlueColor,
              size: 48.sp,
            ),
            SizedBox(height: 12.h),
            Text(
              LocaleKeys.product_sizeGuideOpenError.tr(),
              textAlign: TextAlign.center,
              style: TextStyles.cairo15DarkBlueRegular.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
