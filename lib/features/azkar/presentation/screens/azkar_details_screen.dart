import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/features/azkar/data/models/azkar_models.dart';
import 'package:share_plus/share_plus.dart';

class AzkarDetailsScreen extends StatefulWidget {
  const AzkarDetailsScreen({super.key, required this.category});

  final AzkarCategoryModel category;

  @override
  State<AzkarDetailsScreen> createState() => _AzkarDetailsScreenState();
}

class _AzkarDetailsScreenState extends State<AzkarDetailsScreen> {
  late List<int> _remainingCounts;

  @override
  void initState() {
    super.initState();
    _remainingCounts = widget.category.items.map((e) => e.count).toList();
  }

  void _decrement(int index) {
    if (_remainingCounts[index] <= 0) return;
    HapticFeedback.lightImpact();
    setState(() {
      _remainingCounts[index]--;
    });
  }

  void _resetAll() {
    setState(() {
      _remainingCounts = widget.category.items.map((e) => e.count).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final completedCount = _remainingCounts.where((c) => c == 0).length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.category.category),
          actions: [
            IconButton(
              tooltip: 'إعادة العداد',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _resetAll,
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'الإنجاز: $completedCount / ${widget.category.items.length}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: primary,
                        ),
                      ),
                      Text(
                        'اضغط على الذكر للعد',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: LinearProgressIndicator(
                      value: widget.category.items.isEmpty
                          ? 0
                          : completedCount / widget.category.items.length,
                      minHeight: 6.h,
                      backgroundColor: primary.withOpacity(0.14),
                      color: primary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.all(16.w),
                itemCount: widget.category.items.length,
                separatorBuilder: (_, _) => SizedBox(height: 14.h),
                itemBuilder: (context, index) {
                  final item = widget.category.items[index];
                  final remaining = _remainingCounts[index];
                  final isDone = remaining == 0;

                  return InkWell(
                    onTap: () => _decrement(index),
                    borderRadius: BorderRadius.circular(18.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.all(18.w),
                      decoration: BoxDecoration(
                        color: isDone
                            ? Colors.green.withOpacity(0.08)
                            : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(
                          color: isDone
                              ? Colors.green.withOpacity(0.4)
                              : primary.withOpacity(0.18),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            item.text,
                            textAlign: TextAlign.justify,
                            style: GoogleFonts.amiri(
                              fontSize: 21.sp,
                              height: 1.85,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 8.h,
                                ),
                                decoration: BoxDecoration(
                                  color: isDone ? Colors.green : primary,
                                  borderRadius: BorderRadius.circular(24.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isDone
                                          ? Icons.check_rounded
                                          : Icons.touch_app_rounded,
                                      size: 16.sp,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      isDone
                                          ? 'تم بحمد الله'
                                          : 'المتبقي: $remaining / ${item.count}',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'نسخ',
                                icon: Icon(Icons.copy_rounded, size: 20.sp),
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: item.text),
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('تم نسخ الذكر'),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                tooltip: 'مشاركة',
                                icon: Icon(Icons.share_rounded, size: 20.sp),
                                onPressed: () async {
                                  await SharePlus.instance.share(
                                    ShareParams(text: item.text),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
