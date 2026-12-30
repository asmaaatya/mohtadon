import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/features/hadith/presentation/bloc/hadith_bloc.dart';
import 'package:mohtadon/features/hadith/presentation/screens/hadith_list_screen.dart';

class HadithChaptersScreen extends StatefulWidget {
  const HadithChaptersScreen({super.key, required this.book});

  final HadithBookInfo book;

  @override
  State<HadithChaptersScreen> createState() => _HadithChaptersScreenState();
}

class _HadithChaptersScreenState extends State<HadithChaptersScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return BlocProvider(
      create: (_) =>
          HadithBloc()..add(HadithChaptersRequested(widget.book.slug)),
      child: Builder(
        builder: (context) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              appBar: AppBar(
                title: _showSearch
                    ? TextField(
                        controller: _searchController,
                        autofocus: true,
                        style: const TextStyle(color: Colors.white),
                        cursorColor: Colors.white,
                        decoration: const InputDecoration(
                          hintText: 'ابحث في الأبواب...',
                          hintStyle: TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                        onChanged: (q) => context.read<HadithBloc>().add(
                          HadithChaptersSearched(q),
                        ),
                      )
                    : Text(widget.book.arabicName),
                actions: [
                  IconButton(
                    icon: Icon(_showSearch ? Icons.close : Icons.search),
                    onPressed: () {
                      setState(() {
                        _showSearch = !_showSearch;
                        if (!_showSearch) {
                          _searchController.clear();
                          context.read<HadithBloc>().add(
                            const HadithChaptersSearched(''),
                          );
                        }
                      });
                    },
                  ),
                ],
              ),
              body: BlocBuilder<HadithBloc, HadithState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.errorMessage != null) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              state.errorMessage!,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 14.h),
                            ElevatedButton(
                              onPressed: () => context.read<HadithBloc>().add(
                                HadithChaptersRequested(widget.book.slug),
                              ),
                              child: const Text('إعادة المحاولة'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (state.filteredChapters.isEmpty) {
                    return const Center(child: Text('لا توجد أبواب مطابقة'));
                  }

                  return ListView.separated(
                    padding: EdgeInsets.all(16.w),
                    itemCount: state.filteredChapters.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      final chapter = state.filteredChapters[index];
                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          side: BorderSide(color: primary.withOpacity(0.14)),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: primary.withOpacity(0.12),
                            foregroundColor: primary,
                            child: Text(
                              '${chapter.chapterNumber}',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            chapter.chapterArabic,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16.sp,
                            color: primary,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => HadithListScreen(
                                  book: widget.book,
                                  chapter: chapter,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
