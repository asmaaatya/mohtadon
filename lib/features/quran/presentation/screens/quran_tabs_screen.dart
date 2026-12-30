import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/services/ayah_notes_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/features/quran/presentation/bloc/quran_bloc.dart';
import 'package:mohtadon/features/quran/presentation/screens/quran_mushaf_screen.dart';
import 'package:mohtadon/features/quran/presentation/screens/quran_search_screen.dart';

class QuranTabsScreen extends StatefulWidget {
  const QuranTabsScreen({super.key});

  @override
  State<QuranTabsScreen> createState() => _QuranTabsScreenState();
}

class _QuranTabsScreenState extends State<QuranTabsScreen> {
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
      create: (_) => QuranBloc()..add(const QuranInitialized()),
      child: Builder(
        builder: (context) {
          return DefaultTabController(
            length: 3,
            child: Directionality(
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
                            hintText: 'ابحث عن سورة...',
                            hintStyle: TextStyle(color: Colors.white70),
                            border: InputBorder.none,
                          ),
                          onChanged: (q) => context.read<QuranBloc>().add(
                            QuranChaptersSearched(q),
                          ),
                        )
                      : const Text('المصحف الشريف'),
                  actions: [
                    IconButton(
                      tooltip: 'تصفية السور',
                      icon: Icon(_showSearch ? Icons.close : Icons.filter_list),
                      onPressed: () {
                        setState(() {
                          _showSearch = !_showSearch;
                          if (!_showSearch) {
                            _searchController.clear();
                            context.read<QuranBloc>().add(
                              const QuranChaptersSearched(''),
                            );
                          }
                        });
                      },
                    ),
                    IconButton(
                      tooltip: 'بحث بالآية',
                      icon: const Icon(Icons.search_rounded),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const QuranSearchScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                  bottom: const TabBar(
                    tabs: [
                      Tab(text: 'السور'),
                      Tab(text: 'المحفوظات'),
                      Tab(text: 'الملاحظات'),
                    ],
                  ),
                ),
                body: BlocBuilder<QuranBloc, QuranState>(
                  builder: (context, state) {
                    if (state.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state.errorMessage != null) {
                      return Center(child: Text(state.errorMessage!));
                    }

                    return TabBarView(
                      children: [
                        // Tab 1: 114 Surahs
                        ListView.separated(
                          padding: EdgeInsets.all(16.w),
                          itemCount: state.filteredChapters.length,
                          separatorBuilder: (_, _) => SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            final chapter = state.filteredChapters[index];
                            return Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                                side: BorderSide(
                                  color: primary.withOpacity(0.14),
                                ),
                              ),
                              child: ListTile(
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 6.h,
                                ),
                                leading: Container(
                                  width: 42.w,
                                  height: 42.w,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: primary.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Text(
                                    '${chapter.id}',
                                    style: TextStyle(
                                      color: primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  'سورة ${chapter.nameArabic}',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${chapter.revelationPlace} • ${chapter.versesCount} آية',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                trailing: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primary.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Text(
                                    'ص ${chapter.startPage}',
                                    style: TextStyle(
                                      color: primary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                ),
                                onTap: () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => QuranMushafScreen(
                                        initialPage: chapter.startPage,
                                      ),
                                    ),
                                  );
                                  if (!context.mounted) return;
                                  context.read<QuranBloc>().add(
                                    const QuranLocalDataRefreshed(),
                                  );
                                },
                              ),
                            );
                          },
                        ),

                        // Tab 2: Saved Pages
                        state.savedPages.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.bookmark_border_rounded,
                                      size: 56.sp,
                                      color: Colors.grey.shade400,
                                    ),
                                    SizedBox(height: 12.h),
                                    Text(
                                      'لا توجد صفحات محفوظة بعد',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    Text(
                                      'اضغط على علامة الحفظ أثناء قراءة المصحف لإضافتها هنا',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.all(16.w),
                                itemCount: state.savedPages.length,
                                separatorBuilder: (_, _) =>
                                    SizedBox(height: 10.h),
                                itemBuilder: (context, index) {
                                  final saved = state.savedPages[index];
                                  return Card(
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14.r),
                                      side: BorderSide(
                                        color: primary.withOpacity(0.14),
                                      ),
                                    ),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: primary.withOpacity(
                                          0.12,
                                        ),
                                        foregroundColor: primary,
                                        child: const Icon(
                                          Icons.bookmark_rounded,
                                        ),
                                      ),
                                      title: Text(
                                        'سورة ${saved.soraName}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15.sp,
                                        ),
                                      ),
                                      subtitle: Text(
                                        'صفحة ${saved.pageNumber} • الجزء ${saved.jozz}',
                                        style: TextStyle(fontSize: 12.sp),
                                      ),
                                      trailing: IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: Colors.redAccent,
                                        ),
                                        onPressed: () =>
                                            context.read<QuranBloc>().add(
                                              QuranSavedPageRemoved(
                                                saved.pageNumber,
                                              ),
                                            ),
                                      ),
                                      onTap: () async {
                                        await Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => QuranMushafScreen(
                                              initialPage: saved.pageNumber,
                                            ),
                                          ),
                                        );
                                        if (!context.mounted) return;
                                        context.read<QuranBloc>().add(
                                          const QuranLocalDataRefreshed(),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),

                        // Tab 3: Personal Tadabbur Notes
                        ValueListenableBuilder<List<AyahNoteModel>>(
                          valueListenable: di<AyahNotesService>().notes,
                          builder: (context, notesList, _) {
                            if (notesList.isEmpty) {
                              return Center(
                                child: Padding(
                                  padding: EdgeInsets.all(24.w),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.edit_note_rounded,
                                        size: 56.sp,
                                        color: Colors.grey.shade400,
                                      ),
                                      SizedBox(height: 12.h),
                                      Text(
                                        'لا توجد ملاحظات أو تدبّرات محفوظة بعد',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      SizedBox(height: 6.h),
                                      Text(
                                        'اضغط على أي آية أثناء قراءة المصحف لإضافة ملاحظة',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            return ListView.separated(
                              padding: EdgeInsets.all(16.w),
                              itemCount: notesList.length,
                              separatorBuilder: (_, _) =>
                                  SizedBox(height: 12.h),
                              itemBuilder: (context, index) {
                                final item = notesList[index];
                                return Card(
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                    side: BorderSide(
                                      color: primary.withOpacity(0.18),
                                    ),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16.r),
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => QuranMushafScreen(
                                            initialPage: item.page,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.all(16.w),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 10.w,
                                                  vertical: 4.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: primary.withOpacity(
                                                    0.12,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        10.r,
                                                      ),
                                                ),
                                                child: Text(
                                                  'سورة ${item.soraNameAr} • الآية ${item.aya} (ص ${item.page})',
                                                  style: TextStyle(
                                                    color: primary,
                                                    fontSize: 12.sp,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              const Spacer(),
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.delete_outline_rounded,
                                                  color: Colors.redAccent,
                                                ),
                                                onPressed: () =>
                                                    di<AyahNotesService>()
                                                        .deleteNote(
                                                          item.sura,
                                                          item.aya,
                                                        ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 8.h),
                                          Text(
                                            '﴿${item.ayaText}﴾',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.amiri(
                                              fontSize: 18.sp,
                                              color: primary,
                                              height: 1.7,
                                            ),
                                          ),
                                          SizedBox(height: 8.h),
                                          Text(
                                            item.note,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              height: 1.6,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
