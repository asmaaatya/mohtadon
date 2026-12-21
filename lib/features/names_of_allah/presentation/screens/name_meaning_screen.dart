import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:share_plus/share_plus.dart';

class NameMeaningScreen extends StatefulWidget {
  const NameMeaningScreen({
    super.key,
    required this.names,
    required this.initialIndex,
  });

  final List<NameOfAllahModel> names;
  final int initialIndex;

  @override
  State<NameMeaningScreen> createState() => _NameMeaningScreenState();
}

class _NameMeaningScreenState extends State<NameMeaningScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final current = widget.names[_currentIndex];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(current.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.share_rounded),
              onPressed: () async {
                await SharePlus.instance.share(
                  ShareParams(text: '${current.name}\n\n${current.meaning}'),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.names.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  final item = widget.names[index];
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(24.w),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            vertical: 36.h,
                            horizontal: 20.w,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [primary, primary.withOpacity(0.8)],
                              begin: AlignmentDirectional.topStart,
                              end: AlignmentDirectional.bottomEnd,
                            ),
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${item.id} / ${widget.names.length}',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 13.sp,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                item.name,
                                style: GoogleFonts.amiri(
                                  fontSize: 48.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 24.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(22.w),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: primary.withOpacity(0.18),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'المعنى والتفسير',
                                style: TextStyle(
                                  color: primary,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                item.meaning,
                                textAlign: TextAlign.justify,
                                style: GoogleFonts.amiri(
                                  fontSize: 22.sp,
                                  height: 1.9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    onPressed: _currentIndex > 0
                        ? () => _pageController.previousPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                          )
                        : null,
                    icon: const Icon(Icons.arrow_back_ios_rounded, size: 16),
                    label: const Text('السابق'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _currentIndex < widget.names.length - 1
                        ? () => _pageController.nextPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                          )
                        : null,
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    label: const Text('التالي'),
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
